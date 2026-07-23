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

namespace Vocademy___WAPP_Assignment.Pages.Educators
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

            UserTable.OnDelete += deleteUser;
            UserTable.BaseUrl = "Educators";
            UserTable.EntityName = "Educator";

            UserTable.Actions = new List<TableAction>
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
                    Name = "Delete",
                    Icon = "trash",
                    ColorClass = "text-[var(--danger)]",
                    UseModal = true
                },
            };

            if (!IsPostBack)
            {
                getUsers();
            }
        }

        private void getUsers()
        {
            var userTable = new DataTable();

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    SELECT
                        UserId AS ID,
                        RoleName AS Role,
                        ISNULL(FirstName, '-') AS FirstName,
                        ISNULL(LastName, '-') AS LastName,
                        ISNULL(Email, '-') AS Email,
                        ISNULL(PhoneNumber, '-') AS PhoneNumber,
                        ISNULL(Gender, '-') AS Gender,
                        ISNULL(CONVERT(VARCHAR, DateOfBirth, 106), '-') AS Birthday,
                        ISNULL(Country, '-') AS Country
                    FROM Users
                    JOIN Roles
                    ON Users.RoleId = Roles.RoleId
                    WHERE DeletedAt IS NULL AND RoleName = 'Educator'
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                    {
                        adapter.Fill(userTable);
                    }
                }
            }

            UserTable.DataSource = userTable;
            UserTable.BaseUrl = "users";
            UserTable.EntityName = "user";
            UserTable.BindGrid();
        }

        private void deleteUser(object sender, int userId)
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    UPDATE Users
                    SET DeletedAt = GETDATE()
                    WHERE UserId = @UserId
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@UserId", userId);

                    connection.Open();
                    command.ExecuteNonQuery();
                }
            }

            getUsers();
        }
    }
}