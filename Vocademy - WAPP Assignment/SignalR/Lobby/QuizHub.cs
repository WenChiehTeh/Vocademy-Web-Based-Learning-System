using Microsoft.AspNet.SignalR;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Runtime.Remoting.Contexts;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Web;
using System.Web.Script.Serialization;

namespace Vocademy___WAPP_Assignment.SignalR.Lobby
{
    public class QuizHub : Hub
    {
        private static readonly string DATABASE_KEY =
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        // Suffix used to namespace the host's dashboard group so broadcasts
        // to the dashboard never reach the player group, and vice versa.
        private static string DashboardGroup(string roomCode) => roomCode + "_dashboard";

        // ── Connection ────────────────────────────────────────────────────

        public async Task JoinRoom(string roomCode)
        {
            await Groups.Add(Context.ConnectionId, roomCode);
        }

        public async Task JoinDashboard(string roomCode)
        {
            await Groups.Add(Context.ConnectionId, DashboardGroup(roomCode));
        }

        // ── Lobby events ──────────────────────────────────────────────────

        public void ParticipantJoined(string roomCode, string username)
        {
            Clients.Group(roomCode).participantJoined(username);
        }

        public void QuizStarted(string roomCode)
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();
                var cmd = new SqlCommand(@"
                    UPDATE QuizRooms
                    SET Status = 'ACTIVE',
                        CurrentQuestionIndex = 0
                    WHERE RoomCode = @RoomCode
                ", connection);
                cmd.Parameters.AddWithValue("@RoomCode", roomCode);
                cmd.ExecuteNonQuery();
            }

            Clients.Group(roomCode).quizStarted();
        }

        // ── Live quiz: answer submission ────────────────────────────────

        /// <summary>
        /// Called by each participant when they pick a choice.
        /// Awards points if correct, updates the host dashboard's live tally,
        /// and checks if everyone has answered (auto-reveal).
        /// </summary>
        public void SubmitAnswer(string roomCode, int choiceId, int userId)
        {
            if (userId == 0) return;

            System.Diagnostics.Debug.WriteLine($"[{DateTime.Now:HH:mm:ss.fff}] [SubmitAnswer] roomCode={roomCode} userId={userId} choiceId={choiceId}");

            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                int currentIndex = GetCurrentIndex(connection, roomCode);
                int questionId = GetQuestionIdAtIndex(connection, roomCode, currentIndex);
                System.Diagnostics.Debug.WriteLine($"[SubmitAnswer] roomCode={roomCode} userId={userId} currentIndex={currentIndex} questionId={questionId} choiceId={choiceId}");
                if (questionId == 0) return;

                bool isCorrect = IsChoiceCorrect(connection, choiceId, questionId);

                var upsertCmd = new SqlCommand(@"
                    IF NOT EXISTS (
                        SELECT 1 FROM RoomParticipantAnswers
                        WHERE RoomCode = @RoomCode
                          AND UserId = @UserId
                          AND QuestionId = @QuestionId
                    )
                    BEGIN
                        INSERT INTO RoomParticipantAnswers
                            (RoomCode, UserId, QuestionId, ChoiceId, IsCorrect, AnsweredAt)
                        VALUES
                            (@RoomCode, @UserId, @QuestionId, @ChoiceId, @IsCorrect, GETDATE())
 
                        IF @IsCorrect = 1
                        BEGIN
                            UPDATE rp
                            SET rp.Score = rp.Score + (
                                SELECT PointsPerQuestion FROM QuizRooms WHERE RoomCode = @RoomCode
                            )
                            FROM RoomParticipants rp
                            INNER JOIN QuizRooms qr ON qr.RoomId = rp.RoomId
                            WHERE qr.RoomCode = @RoomCode AND rp.UserId = @UserId
                        END
                    END
                ", connection);

                upsertCmd.Parameters.AddWithValue("@RoomCode", roomCode);
                upsertCmd.Parameters.AddWithValue("@UserId", userId);
                upsertCmd.Parameters.AddWithValue("@QuestionId", questionId);
                upsertCmd.Parameters.AddWithValue("@ChoiceId", choiceId);
                upsertCmd.Parameters.AddWithValue("@IsCorrect", isCorrect ? 1 : 0);
                upsertCmd.ExecuteNonQuery();

                // Push live tally update to the dashboard only
                BroadcastAnswerBreakdown(connection, roomCode, questionId, toDashboardOnly: true);

                int correctChoiceId = GetCorrectChoiceId(connection, questionId);

                bool allAnswered = HaveAllParticipantsAnswered(connection, roomCode, questionId);
                if (allAnswered)
                {
                    BroadcastReveal(connection, roomCode, questionId, correctChoiceId);
                }
            }
        }

        /// <summary>
        /// Triggered when the timer runs out client-side. Any client may call
        /// this (player or dashboard); it's idempotent against DB state.
        /// </summary>
        public void TimeUp(string roomCode, int expectedIndex)
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();
                int currentIndex = GetCurrentIndex(connection, roomCode);

                // A timer from a question the room has already moved past — ignore it.
                if (currentIndex != expectedIndex) return;

                int questionId = GetQuestionIdAtIndex(connection, roomCode, currentIndex);
                if (questionId == 0) return;

                int correctId = GetCorrectChoiceId(connection, questionId);
                BroadcastReveal(connection, roomCode, questionId, correctId);
            }
        }

        /// <summary>
        /// Sends the current leaderboard to both the player group and dashboard group.
        /// isFinal = true means show final standings phase.
        /// </summary>
        public void RequestLeaderboard(string roomCode, bool isFinal)
        {
            System.Diagnostics.Debug.WriteLine($"[{DateTime.Now:HH:mm:ss.fff}] [RequestLeaderboard] roomCode={roomCode} isFinal={isFinal}");
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();
                var participants = GetLeaderboard(connection, roomCode);
                var serializer = new JavaScriptSerializer();
                string json = serializer.Serialize(participants);

                Clients.Group(roomCode).showLeaderboard(json, isFinal);
                Clients.Group(DashboardGroup(roomCode)).showLeaderboard(json, isFinal);
            }
        }

        /// <summary>
        /// Advances to the next question, or ends the quiz if it was the last one.
        /// </summary>
        public void AdvanceQuestion(string roomCode, int expectedCurrentIndex)
        {
            int newIndex = -1;
            int totalQuestions;

            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                var countCmd = new SqlCommand(@"
            SELECT COUNT(*)
            FROM QuizRooms qr
            INNER JOIN Questions qu ON qu.QuizId = qr.QuizId
            WHERE qr.RoomCode = @RoomCode
        ", connection);
                countCmd.Parameters.AddWithValue("@RoomCode", roomCode);
                totalQuestions = Convert.ToInt32(countCmd.ExecuteScalar());

                // Only increment if CurrentQuestionIndex still equals what the caller expects.
                // If another client already advanced it, this UPDATE matches 0 rows and OUTPUT returns nothing.
                var cmd = new SqlCommand(@"
            UPDATE QuizRooms
            SET CurrentQuestionIndex = CurrentQuestionIndex + 1
            OUTPUT INSERTED.CurrentQuestionIndex
            WHERE RoomCode = @RoomCode
              AND CurrentQuestionIndex = @ExpectedIndex
        ", connection);
                cmd.Parameters.AddWithValue("@RoomCode", roomCode);
                cmd.Parameters.AddWithValue("@ExpectedIndex", expectedCurrentIndex);

                var result = cmd.ExecuteScalar();
                if (result == null)
                {
                    // Someone else already advanced this question — do nothing.
                    System.Diagnostics.Debug.WriteLine($"[AdvanceQuestion] SKIPPED (already advanced) roomCode={roomCode} expectedIndex={expectedCurrentIndex}");
                    return;
                }
                newIndex = Convert.ToInt32(result);
            }

            System.Diagnostics.Debug.WriteLine($"[{DateTime.Now:HH:mm:ss.fff}] [AdvanceQuestion] roomCode={roomCode} totalQuestions={totalQuestions} newIndex={newIndex}");

            if (newIndex >= totalQuestions)
            {
                using (var connection = new SqlConnection(DATABASE_KEY))
                {
                    connection.Open();
                    var participants = GetLeaderboard(connection, roomCode);
                    var serializer = new JavaScriptSerializer();
                    string json = serializer.Serialize(participants);

                    Clients.Group(roomCode).showLeaderboard(json, true);
                    Clients.Group(DashboardGroup(roomCode)).showLeaderboard(json, true);
                }
            }
            else
            {
                Clients.Group(roomCode).loadNextQuestion(newIndex);
                Clients.Group(DashboardGroup(roomCode)).loadNextQuestion(newIndex);
            }
        }

        // ── Private helpers ───────────────────────────────────────────────

        private void BroadcastReveal(SqlConnection connection, string roomCode, int questionId, int correctChoiceId)
        {
            System.Diagnostics.Debug.WriteLine($"[{DateTime.Now:HH:mm:ss.fff}] [BroadcastReveal] roomCode={roomCode} questionId={questionId} correctChoiceId={correctChoiceId}");
            // Players just need the correct choice id; each client compares
            // against its own locally-stored chosen answer.
            Clients.Group(roomCode).showReveal(correctChoiceId);

            // Dashboard gets correct choice id + full per-choice tally for the final bars.
            var breakdown = GetAnswerBreakdown(connection, roomCode, questionId);
            var serializer = new JavaScriptSerializer();
            string json = serializer.Serialize(breakdown);

            Clients.Group(DashboardGroup(roomCode)).showReveal(correctChoiceId, json);
        }

        private void BroadcastAnswerBreakdown(SqlConnection connection, string roomCode, int questionId, bool toDashboardOnly)
        {
            var breakdown = GetAnswerBreakdown(connection, roomCode, questionId);
            var serializer = new JavaScriptSerializer();
            string json = serializer.Serialize(breakdown);

            int answeredCount = 0;
            foreach (var b in breakdown) answeredCount += b.count;

            if (toDashboardOnly)
            {
                Clients.Group(DashboardGroup(roomCode)).updateAnswerBreakdown(json, answeredCount);
            }
        }

        private int GetCurrentIndex(SqlConnection connection, string roomCode)
        {
            var cmd = new SqlCommand(
                "SELECT CurrentQuestionIndex FROM QuizRooms WHERE RoomCode = @RoomCode",
                connection);
            cmd.Parameters.AddWithValue("@RoomCode", roomCode);
            return Convert.ToInt32(cmd.ExecuteScalar());
        }

        private int GetQuestionIdAtIndex(SqlConnection connection, string roomCode, int index)
        {
            var cmd = new SqlCommand(@"
                SELECT qu.QuestionId
                FROM QuizRooms qr
                INNER JOIN Questions qu ON qu.QuizId = qr.QuizId
                WHERE qr.RoomCode = @RoomCode
                  AND qu.OrderIndex = @Index + 1
            ", connection);
            cmd.Parameters.AddWithValue("@RoomCode", roomCode);
            cmd.Parameters.AddWithValue("@Index", index);
            var result = cmd.ExecuteScalar();
            return result == null ? 0 : Convert.ToInt32(result);
        }

        private bool IsChoiceCorrect(SqlConnection connection, int choiceId, int questionId)
        {
            var cmd = new SqlCommand(
                "SELECT IsCorrect FROM Choices WHERE ChoiceId = @ChoiceId AND QuestionId = @QuestionId",
                connection);
            cmd.Parameters.AddWithValue("@ChoiceId", choiceId);
            cmd.Parameters.AddWithValue("@QuestionId", questionId);
            var result = cmd.ExecuteScalar();
            return result != null && Convert.ToBoolean(result);
        }

        private int GetCorrectChoiceId(SqlConnection connection, int questionId)
        {
            var cmd = new SqlCommand(
                "SELECT TOP 1 ChoiceId FROM Choices WHERE QuestionId = @QuestionId AND IsCorrect = 1",
                connection);
            cmd.Parameters.AddWithValue("@QuestionId", questionId);
            var result = cmd.ExecuteScalar();
            return result == null ? 0 : Convert.ToInt32(result);
        }

        /// <summary>
        /// Total participants is purely from RoomParticipants (host excluded,
        /// since the host never joins as a participant in this design).
        /// </summary>
        private bool HaveAllParticipantsAnswered(SqlConnection connection, string roomCode, int questionId)
        {
            var cmd = new SqlCommand(@"
                SELECT
                    (SELECT COUNT(*) FROM RoomParticipants rp
                     INNER JOIN QuizRooms qr ON qr.RoomId = rp.RoomId
                     WHERE qr.RoomCode = @RoomCode) AS Total,
                    (SELECT COUNT(*) FROM RoomParticipantAnswers
                     WHERE RoomCode = @RoomCode AND QuestionId = @QuestionId) AS Answered
            ", connection);
            cmd.Parameters.AddWithValue("@RoomCode", roomCode);
            cmd.Parameters.AddWithValue("@QuestionId", questionId);

            var reader = cmd.ExecuteReader();
            reader.Read();
            int total = Convert.ToInt32(reader["Total"]);
            int answered = Convert.ToInt32(reader["Answered"]);
            reader.Close();

            return total > 0 && answered >= total;
        }

        /// <summary>
        /// Per-choice answer counts for a question, including choices with 0 answers.
        /// </summary>
        private List<AnswerBreakdownDto> GetAnswerBreakdown(SqlConnection connection, string roomCode, int questionId)
        {
            var cmd = new SqlCommand(@"
                SELECT
                    c.ChoiceId,
                    c.ChoiceText,
                    c.IsCorrect,
                    (SELECT COUNT(*) FROM RoomParticipantAnswers rpa
                     WHERE rpa.RoomCode = @RoomCode
                       AND rpa.QuestionId = @QuestionId
                       AND rpa.ChoiceId = c.ChoiceId) AS Cnt
                FROM Choices c
                WHERE c.QuestionId = @QuestionId
                ORDER BY c.OrderIndex
            ", connection);

            cmd.Parameters.AddWithValue("@RoomCode", roomCode);
            cmd.Parameters.AddWithValue("@QuestionId", questionId);

            var reader = cmd.ExecuteReader();
            var results = new List<AnswerBreakdownDto>();

            while (reader.Read())
            {
                results.Add(new AnswerBreakdownDto
                {
                    choiceId = Convert.ToInt32(reader["ChoiceId"]),
                    choiceText = reader["ChoiceText"].ToString(),
                    isCorrect = Convert.ToBoolean(reader["IsCorrect"]),
                    count = Convert.ToInt32(reader["Cnt"])
                });
            }

            reader.Close();
            return results;
        }

        private List<LeaderboardEntryDto> GetLeaderboard(SqlConnection connection, string roomCode)
        {
            var cmd = new SqlCommand(@"
                SELECT rp.UserId, u.Username, rp.Score
                FROM RoomParticipants rp
                INNER JOIN Users u ON rp.UserId = u.UserId
                INNER JOIN QuizRooms qr ON qr.RoomId = rp.RoomId
                WHERE qr.RoomCode = @RoomCode
                ORDER BY rp.Score DESC
            ", connection);

            cmd.Parameters.AddWithValue("@RoomCode", roomCode);

            var reader = cmd.ExecuteReader();
            var results = new List<LeaderboardEntryDto>();

            while (reader.Read())
            {
                results.Add(new LeaderboardEntryDto
                {
                    userId = Convert.ToInt32(reader["UserId"]),
                    username = reader["Username"].ToString(),
                    score = Convert.ToInt32(reader["Score"])
                });
            }

            reader.Close();
            return results;
        }

        private int GetUserIdFromContext()
        {
            var httpContext = Context.Request.GetHttpContext();
            if (httpContext?.Session == null) return 0;
            var val = httpContext.Session["UserId"];
            return val == null ? 0 : Convert.ToInt32(val);
        }
    }

    public class LeaderboardEntryDto
    {
        public int userId { get; set; }
        public string username { get; set; }
        public int score { get; set; }
    }

    public class AnswerBreakdownDto
    {
        public int choiceId { get; set; }
        public string choiceText { get; set; }
        public bool isCorrect { get; set; }
        public int count { get; set; }
    }
}