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

namespace Vocademy___WAPP_Assignment.Pages.Quizzes
{
    public partial class ViewAll : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                loadQuizzes();
            }
        }

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            QuizCardTable.DeleteRequested += deleteQuiz;
        }

        private void loadQuizzes()
        {
            int currentUserId = Session["UserId"] != null
                ? Convert.ToInt32(Session["UserId"])
                : 1;

            DataTable cardTable = new DataTable();

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    SELECT
                        QuizId,
                        Title,
                        Description,
                        Difficulty,
                        Quizzes.CreatedAt,
                        IsApproved,
                        Name AS LanguageName
                    FROM Quizzes
                    INNER JOIN Languages
                    ON Quizzes.LanguageId = Languages.LanguageId
                    WHERE Quizzes.CreatedBy = @userId
                    ORDER BY Quizzes.CreatedAt DESC
                ";

                using (SqlDataAdapter adapter = new SqlDataAdapter(query, connection))
                {
                    adapter.SelectCommand.Parameters.AddWithValue("@userId", currentUserId);
                    adapter.Fill(cardTable);
                }
            }

            QuizCardTable.DataSource = cardTable;

            QuizCardTable.EntityName = "Quizze";
            QuizCardTable.EntityNameSingular = "Quiz";
            QuizCardTable.EntityUrl = "Quizzes";
            QuizCardTable.KeyField = "QuizId";

            QuizCardTable.BindCards();
        }

        protected void deleteQuiz(object sender, DeleteEventArgs e)
        {
            int id = e.Id;

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                string query = "DELETE FROM Quizzes WHERE QuizId = @Id";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@Id", id);
                    command.ExecuteNonQuery();
                }
            }

            loadQuizzes();
        }
    }
}