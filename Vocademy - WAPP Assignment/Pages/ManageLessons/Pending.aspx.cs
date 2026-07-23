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

namespace Vocademy___WAPP_Assignment.Pages.ManageLessons
{
    public partial class Pending : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Admin")
            {
                throw new HttpException(403, "Forbidden");
            }

            lessonTable.ShowCreateButton = false;
            lessonTable.BaseUrl = "ManageLessons";
            lessonTable.EntityName = "Lessons";
            lessonTable.OnAction += handleLessonAction;

            lessonTable.Actions = new List<TableAction>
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

                new TableAction
                {
                    Name = "Reject",
                    Icon = "ban",
                    ColorClass = "text-[var(--danger)]",
                    UseModal = true,
                    ModalTitle = "Reject this quiz?",
                    ModalBody = "Are you sure you want to reject this quiz? The quiz will not be accessible to users.",
                    ModalButtonText = "Reject",
                    ModalButtonCssClass = @"
                        px-4 py-1.5
                        text-[var(--bg-dark)] font-semibold 
                        bg-[var(--danger)] hover:bg-[var(--danger-hover)]
                        transition
                        rounded-[var(--square)] button-shadow transition cursor-pointer
                    ",
                },

            };

            if (!IsPostBack)
            {
                getLessons();
            }
        }

        private void getLessons()
        {
            var lessonData = new DataTable();

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    SELECT
                        Lessons.LessonId AS ID,
                        Lessons.Title,
                        Users.Username AS CreatedBy,
                        Lessons.CreatedAt,
                        Languages.Name AS Language,
                        Lessons.Difficulty
                    FROM Lessons
                    JOIN Languages
                    ON Lessons.LanguageId = Languages.LanguageId
                    JOIN Users
                    ON Lessons.CreatedBy = Users.UserId
                    WHERE Lessons.IsApproved IS NULL
                    ORDER BY Lessons.CreatedAt DESC
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                    {
                        adapter.Fill(lessonData);
                    }
                }
            }

            lessonTable.DataSource = lessonData;
            lessonTable.BaseUrl = "ManageLessons";
            lessonTable.EntityName = "Lessons";
            lessonTable.BindGrid();
        }

        private void approveLesson(int lessonId)
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    UPDATE Lessons
                    SET
                        IsApproved = 1,
                        UpdatedAt = GETDATE()
                    WHERE LessonId = @LessonId
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@LessonId", lessonId);
                    connection.Open();
                    command.ExecuteNonQuery();
                }
            }

            getLessons();
        }

        private void rejectLesson(int lessonId)
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    UPDATE Lessons
                    SET
                        IsApproved = 0,
                        UpdatedAt = GETDATE()
                    WHERE LessonId = @LessonId
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@LessonId", lessonId);
                    connection.Open();
                    command.ExecuteNonQuery();
                }
            }

            getLessons();
        }

        private void handleLessonAction(object sender, TableActionEventArgs tableEvent)
        {
            switch (tableEvent.Action)
            {
                case "Approve":
                    approveLesson(tableEvent.Id);
                    break;

                case "Reject":
                    rejectLesson(tableEvent.Id);
                    break;
            }
        }
    }
}