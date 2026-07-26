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

namespace Vocademy___WAPP_Assignment.Pages.Languages
{
    public partial class ViewAll : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Admin")
            {
                throw new HttpException(403, "Forbidden");
            }

            languageTable.OnAction += handleLanguageAction;
            languageTable.BaseUrl = "Languages";
            languageTable.EntityName = "Language";

            languageTable.Actions = new List<TableAction>
            {
                new TableAction
                {
                    Name = "View",
                    Icon = "eye",
                    ColorClass = "text-[var(--info)]"
                },

                new TableAction
                {
                    Name = "Edit",
                    Icon = "pencil",
                    ColorClass = "text-[var(--warning)]"
                },  

                new TableAction
                {
                    Name = "ToggleStatus",
                    Icon = "toggle-left",
                    ColorClass = "text-[var(--warning)]",
                    UseModal = true,
                    ModalTitle = "Toggle language status?",
                    ModalBody = "This will activate the language if it's inactive, or deactivate it if it's active. Quizzes and lessons for this language will be shown or hidden accordingly.",
                    ModalButtonText = "Confirm",
                },
            };

            if (!IsPostBack)
            {
                getLanguages();
            }
        }

        private void getLanguages()
        {
            var languageData = new DataTable();

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    SELECT
                        LanguageId AS ID,
                        Name,
                        Code AS LanguageCode,
                        ISNULL(NativeName, '-') AS NativeName,
                        CASE
                            WHEN IsActive = 1
                            THEN 'Active'
                            ELSE 'Inactive'
                        END AS Status
                    FROM Languages
                    ORDER BY Name ASC
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                    {
                        adapter.Fill(languageData);
                    }
                }
            }

            languageTable.DataSource = languageData;
            languageTable.BaseUrl = "languages";
            languageTable.EntityName = "language";
            languageTable.BindGrid();
        }

        private void handleLanguageAction(object sender, TableActionEventArgs tableEvent)
        {
            switch (tableEvent.Action)
            {
                case "ToggleStatus":
                    toggleLanguageStatus(tableEvent.Id);
                    break;

                case "Delete":
                    deleteLanguage(tableEvent.Id);
                    break;
            }
        }

        private void toggleLanguageStatus(int languageId)
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
            UPDATE Languages
            SET IsActive = CASE WHEN IsActive = 1 THEN 0 ELSE 1 END,
                UpdatedAt = GETDATE()
            WHERE LanguageId = @LanguageId
        ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@LanguageId", languageId);

                    connection.Open();

                    command.ExecuteNonQuery();
                }
            }

            getLanguages();
        }

        private void activateLanguage(int languageId)
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
            UPDATE Languages
            SET IsActive = 1,
                UpdatedAt = GETDATE()
            WHERE LanguageId = @LanguageId
        ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@LanguageId", languageId);

                    connection.Open();

                    command.ExecuteNonQuery();
                }
            }

            getLanguages();
        }

        private void deleteLanguage(int languageId)
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string deleteQuery = @"
                    DELETE FROM Languages
                    WHERE LanguageId = @LanguageId
                ";

                using (SqlCommand command = new SqlCommand(deleteQuery, connection))
                {
                    command.Parameters.AddWithValue("@LanguageId", languageId);

                    connection.Open();
                    command.ExecuteNonQuery();
                }
            }

            getLanguages();
        }
    }
}