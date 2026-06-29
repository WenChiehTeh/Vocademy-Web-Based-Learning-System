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
                        QuizId,
                        Title,
                        Description,
                        Difficulty,
                        Quizzes.CreatedAt,
                        Quizzes.LanguageId,
                        IsApproved,
                        Name AS LanguageName
                    FROM Quizzes
                    INNER JOIN Languages
                    ON Quizzes.LanguageId = Languages.LanguageId
                    WHERE IsApproved = 1
                    ORDER BY Quizzes.CreatedAt DESC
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