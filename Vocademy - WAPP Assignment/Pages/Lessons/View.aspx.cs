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
    public partial class View : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Educator")
            {
                throw new HttpException(403, "Forbidden");
            }

            loadLesson();
        }

        private void loadLesson()
        {
            if (!int.TryParse(Request.QueryString["id"], out int lessonId))
            {
                Response.Redirect("~/Pages/Errors/404.aspx");
                return;
            }

            LessonDto lesson = null;

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (SqlCommand lessonQuery = new SqlCommand(@"
                    SELECT
                        LessonId,
                        Title,
                        Description,
                        Difficulty,
                        Lessons.CreatedBy,
                        IsApproved,
                        Languages.Name AS Language
                    FROM Lessons
                    INNER JOIN Languages
                    ON Languages.LanguageId = Lessons.LanguageId
                    WHERE Lessons.LessonId = @lessonId
                ", connection))
                {lessonQuery.Parameters.AddWithValue("@lessonId", lessonId);
                    using (SqlDataReader reader = lessonQuery.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            Response.Redirect("~/Pages/Errors/404.aspx");
                            return;
                        }

                        lesson = new LessonDto
                        {
                            lessonId = Convert.ToInt32( reader["LessonId"]),
                            title = reader["Title"].ToString(),
                            description = reader["Description"]?.ToString(),
                            difficulty = reader["Difficulty"].ToString(),
                            languageName = reader["Language"].ToString(),
                            createdBy = Convert.ToInt32(reader["CreatedBy"]),
                            isApproved = reader["IsApproved"] == DBNull.Value
                                ? (bool?)null
                                : Convert.ToBoolean(reader["IsApproved"]),
                            lessonCards = new List<LessonCardDto>()
                        };
                    }
                }

                using (SqlCommand cardQuery = new SqlCommand(@"
                    SELECT
                        LessonCardId,
                        CardType,
                        Content,
                        Answer,
                        Caption,
                        FilePath,
                        OrderIndex
                    FROM LessonCards
                    WHERE LessonId = @lessonId
                    ORDER BY OrderIndex ASC
                ", connection))
                {
                    cardQuery.Parameters.AddWithValue("@lessonId", lessonId);

                    using (SqlDataReader cardReader = cardQuery.ExecuteReader())
                    {
                        while (cardReader.Read())
                        {
                            lesson.lessonCards.Add(new LessonCardDto
                                {
                                    index = Convert.ToInt32(cardReader["OrderIndex"]),
                                    type = cardReader["CardType"].ToString(),
                                    content = cardReader["Content"]?.ToString(),
                                    answer = cardReader["Answer"]?.ToString(),
                                    caption = cardReader["Caption"]?.ToString(),
                                    filePath = cardReader["FilePath"]?.ToString()
                                }
                            );
                        }
                    }
                }
            }

            JavaScriptSerializer serializer = new JavaScriptSerializer();
            LessonJson.Value = serializer.Serialize(lesson);
        }
    }
}