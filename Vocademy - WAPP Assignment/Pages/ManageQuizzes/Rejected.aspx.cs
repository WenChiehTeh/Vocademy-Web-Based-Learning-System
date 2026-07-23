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
    public partial class Rejected : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Admin")
            {
                throw new HttpException(403, "Forbidden");
            }

            quizTable.ShowCreateButton = false;
            quizTable.BaseUrl = "ManageQuizzes";
            quizTable.EntityName = "Quizzes";
            quizTable.OnAction += handleQuizAction;

            quizTable.Actions = new List<TableAction>
            {
                new TableAction
                {
                    Name = "View",
                    Icon = "eye",
                    ColorClass = "text-[var(--info)]"
                },

                new TableAction
                {
                    Name = "Approve",
                    Icon = "check",
                    ColorClass = "text-[var(--success)]",
                    UseModal = true,
                    ModalTitle = "Approve this quiz?",
                    ModalBody = "Are you sure you want to approve this quiz? Users will be able to publicly take this quiz.",
                    ModalButtonText = "Approve",
                    ModalButtonCssClass = @"
                        px-4 py-1.5
                        text-[var(--bg-dark)] font-semibold 
                        bg-[var(--success)] hover:bg-[var(--success-hover)]
                        transition
                        rounded-[var(--square)] button-shadow transition cursor-pointer
                    ",
                },

            };

            if (!IsPostBack)
            {
                getQuizzes();
            }
        }

        private void getQuizzes()
        {
            var quizData = new DataTable();

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    SELECT
                        Quizzes.QuizId AS ID,
                        Quizzes.Title,
                        Users.Username AS CreatedBy,
                        Quizzes.CreatedAt,
                        Languages.Name AS Language,
                        Quizzes.Difficulty
                    FROM Quizzes
                    JOIN Languages
                    ON Quizzes.LanguageId = Languages.LanguageId
                    JOIN Users
                    ON Quizzes.CreatedBy = Users.UserId
                    WHERE Quizzes.IsApproved = 0
                    ORDER BY Quizzes.CreatedAt DESC
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                    {
                        adapter.Fill(quizData);
                    }
                }
            }

            quizTable.DataSource = quizData;
            quizTable.BaseUrl = "ManageQuizzes";
            quizTable.EntityName = "Quizze";
            quizTable.BindGrid();
        }

        private void handleQuizAction(object sender, TableActionEventArgs tableEvent)
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    UPDATE Quizzes
                    SET
                        IsApproved = 1,
                        UpdatedAt = GETDATE()
                    WHERE QuizId = @QuizId
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@QuizId", tableEvent.Id);
                    connection.Open();
                    command.ExecuteNonQuery();
                }
            }

            getQuizzes();
        }
    }
}