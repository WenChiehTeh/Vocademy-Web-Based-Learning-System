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
            int currentUserId = Session["UserId"] != null
                ? Convert.ToInt32(Session["UserId"])
                : 1;

            DataTable cardTable = new DataTable();

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    SELECT
                        LessonId,
                        Title,
                        Description,
                        Difficulty,
                        Lessons.CreatedAt,
                        IsApproved,
                        Languages.Name AS LanguageName
                    FROM Lessons
                    INNER JOIN Languages
                    ON Lessons.LanguageId = Languages.LanguageId
                    WHERE Lessons.CreatedBy = @userId
                    ORDER BY Lessons.CreatedAt DESC
                ";

                using (SqlDataAdapter adapter = new SqlDataAdapter(query, connection))
                {
                    adapter.SelectCommand.Parameters.AddWithValue("@userId", currentUserId);
                    adapter.Fill(cardTable);
                }
            }

            QuizCardTable.DataSource = cardTable;

            QuizCardTable.EntityName = "Lessons";
            QuizCardTable.EntityNameSingular = "Lesson";
            QuizCardTable.EntityUrl = "Lessons";
            QuizCardTable.KeyField = "LessonId";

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