using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Pages.LiveQuiz
{
    public partial class Browse : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                loadQuizzes();
            }
        }

        private void loadQuizzes()
        {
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
            WHERE Q.IsApproved = 1
            ORDER BY Q.CreatedAt DESC
        ";

                using (SqlDataAdapter adapter = new SqlDataAdapter(query, connection))
                {
                    adapter.Fill(cardTable);
                }
            }

            QuizCardTable.DataSource = cardTable;
            QuizCardTable.EntityName = "Quizze";
            QuizCardTable.EntityNameSingular = "Quiz";
            QuizCardTable.KeyField = "QuizId";
            QuizCardTable.BindCards();
        }
    }
}