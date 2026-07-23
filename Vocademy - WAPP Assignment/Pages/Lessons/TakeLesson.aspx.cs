using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using Vocademy___WAPP_Assignment.DTOs;

namespace Vocademy___WAPP_Assignment.Pages.Lessons
{
    public partial class TakeLesson : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        private int CurrentUserId => Session["UserId"] != null ? Convert.ToInt32(Session["UserId"]) : 1;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("~/Pages/Auth/Login.aspx");
                return;
            }
            if (!IsPostBack)
            {
                if (CurrentUserId == 0)
                {
                    Response.Redirect("~/Pages/Auth/Login.aspx");
                    return;
                }

                if (!int.TryParse(Request.QueryString["lessonId"], out int lessonId))
                {
                    Response.Redirect("~/Pages/Lessons/Index.aspx");
                    return;
                }

                var lesson = LoadLesson(lessonId);

                if (lesson == null)
                {
                    Response.Redirect("~/Pages/Lessons/Index.aspx");
                    return;
                }

                // Check whether this user has already rated this lesson
                RatingDoneField.Value = HasRated(CurrentUserId, lessonId) ? "1" : "0";

                var serializer = new JavaScriptSerializer();
                LessonJson.Value = serializer.Serialize(lesson);
            }
        }

        protected void BtnRating_Click(object sender, EventArgs e)
        {
            if (CurrentUserId == 0) return;

            if (!int.TryParse(Request.QueryString["lessonId"], out int lessonId)) return;
            if (!int.TryParse(RatingField.Value, out int rating)) return;
            if (rating < 1 || rating > 5) return;

            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    IF EXISTS (
                        SELECT 1 FROM LessonRatings
                        WHERE UserId = @UserId AND LessonId = @LessonId
                    )
                        UPDATE LessonRatings
                        SET    Rating = @Rating, RatedAt = GETDATE()
                        WHERE  UserId = @UserId AND LessonId = @LessonId
                    ELSE
                        INSERT INTO LessonRatings (UserId, LessonId, Rating, RatedAt)
                        VALUES (@UserId, @LessonId, @Rating, GETDATE())", connection))
                {
                    command.Parameters.AddWithValue("@UserId", CurrentUserId);
                    command.Parameters.AddWithValue("@LessonId", lessonId);
                    command.Parameters.AddWithValue("@Rating", rating);
                    command.ExecuteNonQuery();
                }
            }

            RatingDoneField.Value = "1";
        }

        // ── Data loading ────────────────────────────────────────────

        private LessonDoDto LoadLesson(int lessonId)
        {
            LessonDoDto lesson = null;

            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                // 1. Load lesson header
                using (var command = new SqlCommand(@"
                    SELECT
                        Lessons.LessonId,
                        Lessons.Title,
                        Lessons.Description,
                        Lessons.Difficulty,
                        Languages.Name AS LanguageName
                    FROM Lessons
                    JOIN Languages
                        ON Languages.LanguageId = Lessons.LanguageId
                    WHERE
                        Lessons.LessonId  = @LessonId AND
                        Lessons.IsApproved = 1
                ", connection))
                {
                    command.Parameters.AddWithValue("@LessonId", lessonId);

                    using (var reader = command.ExecuteReader())
                    {
                        if (!reader.Read()) return null;

                        lesson = new LessonDoDto
                        {
                            lessonId = reader.GetInt32(reader.GetOrdinal("LessonId")),
                            title = reader.GetString(reader.GetOrdinal("Title")),
                            description = reader.IsDBNull(reader.GetOrdinal("Description")) ? null : reader.GetString(reader.GetOrdinal("Description")),
                            difficulty = reader.GetString(reader.GetOrdinal("Difficulty")),
                            languageName = reader.GetString(reader.GetOrdinal("LanguageName")),
                            cards = new List<LessonCardDoDto>()
                        };
                    }
                }

                // 2. Load cards ordered by OrderIndex
                using (var command = new SqlCommand(@"
                    SELECT
                        LessonCardId,
                        CardType,
                        Title,
                        Content,
                        Answer,
                        Caption,
                        FilePath,
                        OrderIndex
                    FROM LessonCards
                    WHERE LessonId = @LessonId
                    ORDER BY OrderIndex
                ", connection))
                {
                    command.Parameters.AddWithValue("@LessonId", lessonId);

                    using (var reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            lesson.cards.Add(new LessonCardDoDto
                            {
                                lessonCardId = reader.GetInt32(reader.GetOrdinal("LessonCardId")),
                                cardType = reader.GetString(reader.GetOrdinal("CardType")),
                                title = reader.IsDBNull(reader.GetOrdinal("Title")) ? null : reader.GetString(reader.GetOrdinal("Title")),
                                content = reader.IsDBNull(reader.GetOrdinal("Content")) ? null : reader.GetString(reader.GetOrdinal("Content")),
                                answer = reader.IsDBNull(reader.GetOrdinal("Answer")) ? null : reader.GetString(reader.GetOrdinal("Answer")),
                                caption = reader.IsDBNull(reader.GetOrdinal("Caption")) ? null : reader.GetString(reader.GetOrdinal("Caption")),
                                filePath = reader.IsDBNull(reader.GetOrdinal("FilePath")) ? null : reader.GetString(reader.GetOrdinal("FilePath")),
                                orderIndex = reader.GetInt32(reader.GetOrdinal("OrderIndex"))
                            });
                        }
                    }
                }
            }

            return lesson;
        }

        private bool HasRated(int userId, int lessonId)
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT COUNT(1) FROM LessonRatings
                    WHERE UserId = @UserId AND LessonId = @LessonId
                ", connection))
                {
                    command.Parameters.AddWithValue("@UserId", userId);
                    command.Parameters.AddWithValue("@LessonId", lessonId);

                    return Convert.ToInt32(command.ExecuteScalar()) > 0;
                }
            }
        }
    }
}