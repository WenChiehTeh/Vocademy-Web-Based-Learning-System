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
                    WHERE IsApproved = 1
                    ORDER BY Lessons.CreatedAt DESC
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