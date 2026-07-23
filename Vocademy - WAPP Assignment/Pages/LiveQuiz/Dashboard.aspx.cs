using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Pages.LiveQuiz
{
    public partial class Dashboard : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY =
                    ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("~/Pages/Auth/Login.aspx");
                return;
            }

            if (IsPostBack) return;

            string roomCode = Request.QueryString["roomCode"];

            if (string.IsNullOrEmpty(roomCode))
            {
                Response.Redirect("/Pages/Quiz/Browse.aspx");
                return;
            }

            int currentUserId = Convert.ToInt32(Session["UserId"]);

            var room = LoadRoom(roomCode, currentUserId);

            if (room == null)
            {
                // Either room doesn't exist, isn't active, or this user isn't the host
                Response.Redirect("/Pages/Quiz/Browse.aspx");
                return;
            }

            var serializer = new JavaScriptSerializer();
            hfRoomJson.Value = serializer.Serialize(room);
        }

        private DashboardRoomDto LoadRoom(string roomCode, int currentUserId)
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                var command = new SqlCommand(@"
                    SELECT
                        qr.RoomCode,
                        qr.HostUserId,
                        qr.QuestionTimerSeconds,
                        qr.CurrentQuestionIndex,
                        q.Title AS QuizTitle,
                        q.QuizId
                    FROM QuizRooms qr
                    INNER JOIN Quizzes q ON qr.QuizId = q.QuizId
                    WHERE qr.RoomCode = @RoomCode
                      AND qr.Status = 'ACTIVE'
                ", connection);

                command.Parameters.AddWithValue("@RoomCode", roomCode);

                var reader = command.ExecuteReader();

                if (!reader.Read()) return null;

                int hostUserId = Convert.ToInt32(reader["HostUserId"]);

                // Only the host may view the dashboard
                if (hostUserId != currentUserId)
                {
                    reader.Close();
                    return null;
                }

                var room = new DashboardRoomDto
                {
                    roomCode = reader["RoomCode"].ToString(),
                    quizTitle = reader["QuizTitle"].ToString(),
                    questionTimerSeconds = Convert.ToInt32(reader["QuestionTimerSeconds"]),
                    currentQuestionIndex = Convert.ToInt32(reader["CurrentQuestionIndex"]),
                    questions = new List<DashboardQuestionDto>()
                };

                int quizId = Convert.ToInt32(reader["QuizId"]);
                reader.Close();

                // Count participants (joined players only, host excluded since host never joins)
                var countCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM RoomParticipants rp
                    INNER JOIN QuizRooms qr2 ON qr2.RoomId = rp.RoomId
                    WHERE qr2.RoomCode = @RoomCode
                ", connection);
                countCmd.Parameters.AddWithValue("@RoomCode", roomCode);
                room.totalParticipants = Convert.ToInt32(countCmd.ExecuteScalar());

                // Load questions
                var qCmd = new SqlCommand(@"
                    SELECT QuestionId, QuestionText, OrderIndex, QuestionType, FilePath, Caption
                    FROM Questions
                    WHERE QuizId = @QuizId
                    ORDER BY OrderIndex
                ", connection);

                qCmd.Parameters.AddWithValue("@QuizId", quizId);
                var qReader = qCmd.ExecuteReader();

                var questions = new List<DashboardQuestionDto>();
                while (qReader.Read())
                {
                    questions.Add(new DashboardQuestionDto
                    {
                        questionId = Convert.ToInt32(qReader["QuestionId"]),
                        questionText = qReader["QuestionText"].ToString(),
                        orderIndex = Convert.ToInt32(qReader["OrderIndex"]),
                        type = qReader["QuestionType"].ToString(),
                        filePath = qReader["FilePath"] == DBNull.Value ? null : qReader["FilePath"].ToString(),
                        caption = qReader["Caption"] == DBNull.Value ? null : qReader["Caption"].ToString(),
                        choices = new List<DashboardChoiceDto>()
                    });
                }

                qReader.Close();

                foreach (var q in questions)
                {
                    var cCmd = new SqlCommand(@"
                        SELECT ChoiceId, ChoiceText, IsCorrect
                        FROM Choices
                        WHERE QuestionId = @QuestionId
                        ORDER BY OrderIndex
                    ", connection);

                    cCmd.Parameters.AddWithValue("@QuestionId", q.questionId);
                    var cReader = cCmd.ExecuteReader();

                    while (cReader.Read())
                    {
                        q.choices.Add(new DashboardChoiceDto
                        {
                            choiceId = Convert.ToInt32(cReader["ChoiceId"]),
                            choiceText = cReader["ChoiceText"].ToString(),
                            isCorrect = Convert.ToBoolean(cReader["IsCorrect"])
                        });
                    }

                    cReader.Close();
                }

                room.questions = questions;
                return room;
            }
        }
    }

    // ── DTOs ──────────────────────────────────────────────────────────────
    public class DashboardRoomDto
    {
        public string roomCode { get; set; }
        public string quizTitle { get; set; }
        public int questionTimerSeconds { get; set; }
        public int currentQuestionIndex { get; set; }
        public int totalParticipants { get; set; }
        public List<DashboardQuestionDto> questions { get; set; }
    }

    public class DashboardQuestionDto
    {
        public int questionId { get; set; }
        public string questionText { get; set; }
        public int orderIndex { get; set; }
        public string type { get; set; }
        public string filePath { get; set; }
        public string caption { get; set; }
        public List<DashboardChoiceDto> choices { get; set; }
    }

    public class DashboardChoiceDto
    {
        public int choiceId { get; set; }
        public string choiceText { get; set; }
        public bool isCorrect { get; set; }
    }
}