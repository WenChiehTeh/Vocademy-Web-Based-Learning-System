using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Vocademy_WAPP_Assignment.Helpers;

namespace Vocademy___WAPP_Assignment.Pages.Educators
{
    public partial class View : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Admin")
            {
                throw new HttpException(403, "Forbidden");
            }

            var id = Request.QueryString["id"];


            if (string.IsNullOrEmpty(id))
            {
                Response.Redirect("~/Pages/Educators/ViewAll.aspx");
                return;
            }

            getUser(id);
        }

        private void getUser(string id)
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    SELECT *
                    FROM Users users
                    JOIN Roles roles ON users.RoleId = roles.RoleId
                    WHERE UserId = @Id
                    AND DeletedAt IS NULL AND RoleName = 'Educator'
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@Id", id);

                    connection.Open();

                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            Response.Redirect("~/Pages/Educators/ViewAll.aspx");
                            return;
                        }

                        bool isActive = Convert.ToBoolean(reader["IsActive"]);

                        breadcrumbUsername.Text = reader["Username"].ToString();

                        usernameLabel.Text = SafeActions.safeValue(reader["Username"]);
                        firstNameLabel.Text = SafeActions.safeValue(reader["FirstName"]);
                        lastNameLabel.Text = SafeActions.safeValue(reader["LastName"]);
                        emailLabel.Text = SafeActions.safeValue(reader["Email"]);
                        phoneLabel.Text = SafeActions.safeValue(reader["PhoneNumber"]);
                        genderLabel.Text = SafeActions.safeValue(reader["Gender"]);
                        countryLabel.Text = SafeActions.safeValue(reader["Country"]);
                        dobLabel.Text = SafeActions.safeDate(reader["DateOfBirth"]);
                        createdAtLabel.Text = SafeActions.safeDateTime(reader["CreatedAt"]);
                        updatedAtLabel.Text = SafeActions.safeDateTime(reader["UpdatedAt"]);
                        roleLabel.Text = SafeActions.safeValue(reader["RoleName"]);

                        statusBadge.Text = isActive ? "Active" : "Inactive";
                        statusBadge.Variant = isActive ? "success" : "danger";
                    }
                }
            }
        }
    }
}