using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Pages.Auth
{
    public partial class Register : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] != null)
            {
                Response.Redirect("~/Home.aspx");
            }
        }

        protected void register(object sender, EventArgs e)
        {
            var email = EmailBox.Text.Trim();
            var username = UsernameBox.Text.Trim();
            var password = PasswordBox.Text;
            var confirmPassword = ConfirmPasswordBox.Text;
            int userId;
            string roleName;

            if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
            {
                showError("All fields are required.");
                return;
            }

            if (password != confirmPassword)
            {
                showError("Passwords do not match.");
                return;
            }

            if (password.Length < 8)
            {
                showError("Password must be at least 8 characters.");
                return;
            }

            var hash = BCrypt.Net.BCrypt.HashPassword(password);

            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var checkEmail = new SqlCommand("SELECT COUNT(1) FROM Users WHERE Email = @email", connection))
                {
                    checkEmail.Parameters.AddWithValue("@email", email);

                    if ((int)checkEmail.ExecuteScalar() > 0)
                    {
                        showError("Email already registered.");
                        return;
                    }
                }

                using (var checkUsername = new SqlCommand("SELECT COUNT(1) FROM Users WHERE Username = @username", connection))
                {
                    checkUsername.Parameters.AddWithValue("@username", username);

                    if ((int)checkUsername.ExecuteScalar() > 0)
                    {
                        showError("Username already taken.");
                        return;
                    }
                }

                int roleId;

                using (var getRole = new SqlCommand("SELECT RoleId FROM Roles WHERE RoleName = 'User'", connection))
                {
                    var result = getRole.ExecuteScalar();

                    if (result == null)
                    {
                        showError("Default role not found.");
                        return;
                    }

                    roleId = (int)result;
                }

                using (var cmd = new SqlCommand(@"
                    INSERT INTO Users (Email, Username, PasswordHash, RoleId, CreatedAt)
                    OUTPUT INSERTED.UserId
                    VALUES (@email, @username, @hash, @roleId, GETDATE())", 
                    connection))
                {
                    cmd.Parameters.AddWithValue("@email", email);
                    cmd.Parameters.AddWithValue("@username", username);
                    cmd.Parameters.AddWithValue("@hash", hash);
                    cmd.Parameters.AddWithValue("@roleId", roleId);

                    userId = (int)cmd.ExecuteScalar();
                }

                using (var getRoleName = new SqlCommand("SELECT RoleName FROM Roles WHERE RoleId = @roleId", connection))
                {
                    getRoleName.Parameters.AddWithValue("@roleId", roleId);
                    roleName = (string)getRoleName.ExecuteScalar();
                }
            }

            Session["UserId"] = userId;
            Session["UserName"] = username;
            Session["Role"] = roleName;

            Response.Redirect("~/Pages/Home/User.aspx");
        }

        private void showError(string message)
        {
            ErrorBanner.Text = "<i data-lucide='alert-circle'></i> " + HttpUtility.HtmlEncode(message);
            ErrorBanner.Visible = true;
            ErrorBanner.EnableViewState = false;
        }
    }
}