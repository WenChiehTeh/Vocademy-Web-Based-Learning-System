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
            if (Session["Role"]?.ToString() != "Educator")
            {
                throw new HttpException(403, "Forbidden");
            }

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
            int currentUserId = Convert.ToInt32(Session["UserId"]);

            DataTable cardTable = new DataTable();

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
            SELECT
                Q.QuizId,
                Q.Title,
                Q.Description,
                Q.Difficulty,
                Q.CreatedAt,
                Q.LanguageId,
                Q.IsApproved,
                Lang.Name AS LanguageName,
                ISNULL(R.AverageRating, 0) AS AverageRating,
                ISNULL(R.TotalRatings, 0) AS TotalRatings,
                ISNULL(A.AttemptCount, 0) AS AttemptCount
            FROM Quizzes Q
            INNER JOIN Languages Lang ON Q.LanguageId = Lang.LanguageId
            LEFT JOIN vw_QuizAverageRatings R ON R.QuizId = Q.QuizId
            LEFT JOIN (
                SELECT QuizId, COUNT(*) AS AttemptCount
                FROM UserQuizAttempts
                WHERE CompletedAt IS NOT NULL
                GROUP BY QuizId
            ) A ON A.QuizId = Q.QuizId
            WHERE Q.CreatedBy = @CurrentUserId
            ORDER BY Q.CreatedAt DESC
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
            QuizCardTable.EntityName = "Quizze";
            QuizCardTable.EntityNameSingular = "Quiz";
            QuizCardTable.KeyField = "QuizId";
            QuizCardTable.EntityUrl = "Quizzes";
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