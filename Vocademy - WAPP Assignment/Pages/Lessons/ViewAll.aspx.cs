using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Vocademy___WAPP_Assignment.Controls.Components;

namespace Vocademy___WAPP_Assignment.Pages.Lessons
{
    public partial class ViewAll : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Educator")
            {
                throw new HttpException(403, "Forbidden");
            }

            if (!IsPostBack)
            {
                loadLessons();
            }
        }

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            QuizCardTable.DeleteRequested += deleteLesson;
        }

        private void loadLessons()
        {
            int currentUserId = Convert.ToInt32(Session["UserId"]);

            DataTable cardTable = new DataTable();

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
            SELECT
                L.LessonId,
                L.Title,
                L.Description,
                L.Difficulty,
                L.CreatedAt,
                L.IsApproved,
                Lang.Name AS LanguageName,
                ISNULL(R.AverageRating, 0) AS AverageRating,
                ISNULL(R.TotalRatings, 0) AS TotalRatings
            FROM Lessons L
            INNER JOIN Languages Lang ON L.LanguageId = Lang.LanguageId
            LEFT JOIN vw_LessonAverageRatings R ON R.LessonId = L.LessonId
            WHERE L.CreatedBy = @CurrentUserId
            ORDER BY L.CreatedAt DESC
        ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@CurrentUserId", currentUserId);

                    using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                    {
                        adapter.Fill(cardTable);
                    }
                }
            }

            QuizCardTable.DataSource = cardTable;
            QuizCardTable.EntityName = "Lesson";
            QuizCardTable.EntityNameSingular = "Lesson";
            QuizCardTable.EntityUrl = "Lessons";
            QuizCardTable.KeyField = "LessonID";

            QuizCardTable.BindCards();
        }

        protected void deleteLesson(object sender, DeleteEventArgs e)
        {
            int id = e.Id;

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                string query = "DELETE FROM Lessons WHERE LessonId = @Id";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@Id", id);
                    command.ExecuteNonQuery();
                }
            }

            loadLessons();
        }
    }
}