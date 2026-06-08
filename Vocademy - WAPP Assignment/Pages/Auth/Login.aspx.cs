using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Pages.Auth
{
    public partial class Login : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] != null)
            {
                Response.Redirect("~/Home.aspx");
            }
        }

        protected void login(object sender, EventArgs e)
        {
            var email = EmailBox.Text.Trim().ToLower();
            var password = PasswordBox.Text;
            var rememberMe = RememberMe.Checked;

            if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(password))
            {
                showError("Please enter your email and password.");
                return;
            }

            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT UserId, Username, PasswordHash, RoleName
                    FROM Users
                    JOIN Roles ON Users.RoleId = Roles.RoleId
                    WHERE Users.Email = @email",
                    connection))
                {
                    command.Parameters.AddWithValue("@email", email.ToLower());

                    using (var reader = command.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            showError("Invalid email or password.");
                            return;
                        }

                        var userId = (int)reader["UserId"];
                        var username = reader["Username"].ToString();
                        var passwordHash = reader["PasswordHash"].ToString();
                        var role = reader["RoleName"].ToString();

                        if (!BCrypt.Net.BCrypt.Verify(password, passwordHash))
                        {
                            showError("Invalid email or password.");
                            return;
                        }

                        Session["UserId"] = userId;
                        Session["Username"] = username;
                        Session["Role"] = role;
                    }
                }
            }

            if (rememberMe)
            {
                var ticket = new FormsAuthenticationTicket(
                    version: 1,
                    name: email,
                    issueDate: DateTime.Now,
                    expiration: DateTime.Now.AddDays(30),
                    isPersistent: true,
                    userData: ""
                );
                var encrypted = FormsAuthentication.Encrypt(ticket);
                var cookie = new HttpCookie(FormsAuthentication.FormsCookieName, encrypted)
                {
                    Expires = ticket.Expiration,
                    HttpOnly = true,
                    Secure = Request.IsSecureConnection
                };
                Response.Cookies.Add(cookie);
            }

            var roleName = Session["Role"].ToString();
            switch (roleName)
            {
                case "Admin":
                    Response.Redirect("~/Pages/Admins/ViewAll.aspx");
                    break;
                case "User":
                    Response.Redirect("~/Pages/Quizzes/Browse.aspx");
                    break;
                case "Educator":
                    Response.Redirect("~/Pages/Quizzes/ViewAll.aspx");
                    break;
            }
        }

        protected void register(object sender, EventArgs e)
        {
            Response.Redirect("~/Pages/Auth/Register.aspx");
        }

        private void showError(string message)
        {
            ErrorBanner.Text = "<i data-lucide='alert-circle' width='16' height='16' style='flex-shrink:0'></i> " + HttpUtility.HtmlEncode(message);
            ErrorBanner.Visible = true;
        }
    }
}