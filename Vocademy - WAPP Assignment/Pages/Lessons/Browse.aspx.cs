using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Pages.Lessons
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
            WHERE L.IsApproved = 1
            ORDER BY L.CreatedAt DESC
        ";

                using (SqlDataAdapter adapter = new SqlDataAdapter(query, connection))
                {
                    adapter.Fill(cardTable);
                }
            }

            LessonCardTable.DataSource = cardTable;
            LessonCardTable.EntityName = "Lesson";
            LessonCardTable.EntityNameSingular = "Lesson";
            LessonCardTable.KeyField = "LessonID";
            LessonCardTable.BindCards();
        }
    }
}