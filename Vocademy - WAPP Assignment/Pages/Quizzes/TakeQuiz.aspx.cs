using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.Script.Serialization;
using System.Web.UI;
using Vocademy___WAPP_Assignment.DTOs;

namespace Vocademy___WAPP_Assignment.Pages.Quizzes
{
    public partial class TakeQuiz : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        private int CurrentUserId => Session["UserId"] != null ? Convert.ToInt32(Session["UserId"]) : 1;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (CurrentUserId == 0)
                {
                    Response.Redirect("~/Pages/Auth/Login.aspx");
                    return;
                }

                if (!int.TryParse(Request.QueryString["quizId"], out int quizId))
                {
                    Response.Redirect("~/Pages/Quizzes/Index.aspx");
                    return;
                }

                var quiz = LoadQuiz(quizId);

                if (quiz == null)
                {
                    Response.Redirect("~/Pages/Quizzes/Index.aspx");
                    return;
                }

                var serializer = new JavaScriptSerializer();
                QuizJson.Value = serializer.Serialize(quiz);
            }
        }

        protected void BtnSubmit_Click(object sender, EventArgs e)
        {
            if (CurrentUserId == 0) return;

            var answersRaw = AnswersJson.Value;
            if (string.IsNullOrEmpty(answersRaw)) return;

            if (!int.TryParse(Request.QueryString["quizId"], out int quizId)) return;

            var deserializer = new JavaScriptSerializer();
            var answers = deserializer.Deserialize<List<QuizAnswerDto>>(answersRaw);

            int correctCount = 0;
            foreach (var a in answers)
                if (a.isCorrect) correctCount++;

            int attemptId = SaveAttempt(CurrentUserId, quizId, correctCount, answers.Count, answers);
                AttemptIdField.Value = attemptId.ToString();
        }

        protected void BtnRating_Click(object sender, EventArgs e)
{
    if (CurrentUserId == 0) return;

    if (!int.TryParse(AttemptIdField.Value,          out int attemptId)) return;
    if (!int.TryParse(Request.QueryString["quizId"], out int quizId))    return;
    if (!int.TryParse(RatingField.Value,             out int rating))    return;

    if (rating < 1 || rating > 5) return;

    using (var connection = new SqlConnection(DATABASE_KEY))
    {
        connection.Open();

        using (var command = new SqlCommand(@"
            IF EXISTS (
                SELECT 1 FROM QuizRatings
                WHERE UserId = @UserId AND QuizId = @QuizId
            )
                UPDATE QuizRatings
                SET    Rating = @Rating, AttemptId = @AttemptId, RatedAt = GETDATE()
                WHERE  UserId = @UserId AND QuizId = @QuizId
            ELSE
                INSERT INTO QuizRatings (UserId, QuizId, AttemptId, Rating, RatedAt)
                VALUES (@UserId, @QuizId, @AttemptId, @Rating, GETDATE())", connection))
        {
            command.Parameters.AddWithValue("@UserId",    CurrentUserId);
            command.Parameters.AddWithValue("@QuizId",    quizId);
            command.Parameters.AddWithValue("@AttemptId", attemptId);
            command.Parameters.AddWithValue("@Rating",    rating);
            command.ExecuteNonQuery();
        }
    }

    RatingDoneField.Value = "1";
}

        // ─────────────────────────────────────────────────────────────
        // Data: Load quiz + questions + choices
        // ─────────────────────────────────────────────────────────────

        private QuizDoDto LoadQuiz(int quizId)
        {
            QuizDoDto quiz = null;

            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                // ── quiz header ──
                using (var command = new SqlCommand(@"
                    SELECT  q.QuizId, q.Title, q.Difficulty, q.Description,
                            l.Name AS LanguageName
                    FROM    Quizzes   q
                    JOIN    Languages l ON l.LanguageId = q.LanguageId
                    WHERE   q.QuizId    = @QuizId
                      AND   q.IsApproved = 1", connection))
                {
                    command.Parameters.AddWithValue("@QuizId", quizId);

                    using (var reader = command.ExecuteReader())
                    {
                        if (!reader.Read()) return null;

                        quiz = new QuizDoDto
                        {
                            quizId = reader.GetInt32(reader.GetOrdinal("QuizId")),
                            title = reader.GetString(reader.GetOrdinal("Title")),
                            difficulty = reader.GetString(reader.GetOrdinal("Difficulty")),
                            description = reader.IsDBNull(reader.GetOrdinal("Description")) ? null : reader.GetString(reader.GetOrdinal("Description")),
                            languageName = reader.GetString(reader.GetOrdinal("LanguageName")),
                            questions = new List<QuizDoQuestionDto>()
                        };
                    }
                }

                // ── questions ──
                using (var command = new SqlCommand(@"
                    SELECT  QuestionId, QuestionType, QuestionText,
                            Caption,    FilePath,      OrderIndex
                    FROM    Questions
                    WHERE   QuizId = @QuizId
                    ORDER BY OrderIndex", connection))
                {
                    command.Parameters.AddWithValue("@QuizId", quizId);

                    using (var reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            quiz.questions.Add(new QuizDoQuestionDto
                            {
                                questionId = reader.GetInt32(reader.GetOrdinal("QuestionId")),
                                type = reader.GetString(reader.GetOrdinal("QuestionType")),
                                questionText = reader.IsDBNull(reader.GetOrdinal("QuestionText")) ? null : reader.GetString(reader.GetOrdinal("QuestionText")),
                                caption = reader.IsDBNull(reader.GetOrdinal("Caption")) ? null : reader.GetString(reader.GetOrdinal("Caption")),
                                filePath = reader.IsDBNull(reader.GetOrdinal("FilePath")) ? null : reader.GetString(reader.GetOrdinal("FilePath")),
                                orderIndex = reader.GetInt32(reader.GetOrdinal("OrderIndex")),
                                choices = new List<QuizDoChoiceDto>()
                            });
                        }
                    }
                }

                // ── choices (single round-trip for all questions) ──
                if (quiz.questions.Count > 0)
                {
                    // build a lookup by questionId for O(1) assignment
                    var questionMap = new Dictionary<int, QuizDoQuestionDto>();
                    foreach (var q in quiz.questions)
                        questionMap[q.questionId] = q;

                    using (var command = new SqlCommand(@"
                        SELECT  c.ChoiceId, c.QuestionId, c.ChoiceText,
                                c.IsCorrect, c.OrderIndex
                        FROM    Choices   c
                        JOIN    Questions q ON q.QuestionId = c.QuestionId
                        WHERE   q.QuizId = @QuizId
                        ORDER BY c.QuestionId, c.OrderIndex", connection))
                    {
                        command.Parameters.AddWithValue("@QuizId", quizId);

                        using (var reader = command.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                int qId = reader.GetInt32(reader.GetOrdinal("QuestionId"));

                                if (!questionMap.TryGetValue(qId, out var question)) continue;

                                question.choices.Add(new QuizDoChoiceDto
                                {
                                    choiceId = reader.GetInt32(reader.GetOrdinal("ChoiceId")),
                                    text = reader.GetString(reader.GetOrdinal("ChoiceText")),
                                    isCorrect = reader.GetBoolean(reader.GetOrdinal("IsCorrect")),
                                    orderIndex = reader.GetInt32(reader.GetOrdinal("OrderIndex"))
                                });
                            }
                        }
                    }
                }
            }

            return quiz;
        }

        // ─────────────────────────────────────────────────────────────
        // Data: Save attempt + answers (single transaction)
        // ─────────────────────────────────────────────────────────────

        private int SaveAttempt(int userId, int quizId, int score, int totalQuestions,
                                List<QuizAnswerDto> answers)
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var transaction = connection.BeginTransaction())
                {
                    try
                    {
                        // 1. Insert the attempt row
                        int attemptId;

                        using (var command = new SqlCommand(@"
                            INSERT INTO UserQuizAttempts
                                (UserId, QuizId, StartedAt, CompletedAt, Score, TotalQuestions)
                            VALUES
                                (@UserId, @QuizId, GETDATE(), GETDATE(), @Score, @Total);
                            SELECT SCOPE_IDENTITY();", connection, transaction))
                        {
                            command.Parameters.AddWithValue("@UserId", userId);
                            command.Parameters.AddWithValue("@QuizId", quizId);
                            command.Parameters.AddWithValue("@Score", score);
                            command.Parameters.AddWithValue("@Total", totalQuestions);

                            attemptId = Convert.ToInt32(command.ExecuteScalar());
                        }

                        // 2. Insert each answer
                        foreach (var answer in answers)
                        {
                            using (var command = new SqlCommand(@"
                                INSERT INTO UserQuizAnswers
                                    (AttemptId, QuestionId, ChoiceId, IsCorrect, AnsweredAt)
                                VALUES
                                    (@AttemptId, @QuestionId, @ChoiceId, @IsCorrect, GETDATE())", connection, transaction))
                            {
                                command.Parameters.AddWithValue("@AttemptId", attemptId);
                                command.Parameters.AddWithValue("@QuestionId", answer.questionId);
                                command.Parameters.AddWithValue("@ChoiceId", answer.choiceId);
                                command.Parameters.AddWithValue("@IsCorrect", answer.isCorrect);
                                command.ExecuteNonQuery();
                            }
                        }

                        transaction.Commit();
                        return attemptId;
                    }
                    catch
                    {
                        transaction.Rollback();
                        throw;
                    }
                }
            }
        }
    }
}