using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Pages.Educators
{
    public partial class Update : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        private readonly string PASSWORDL_REGEX = @"^(?=.*\d).{8,}$";
        private readonly string EMAIL_REGEX = @"^[^@\s]+@[^@\s]+\.[^@\s]+$";
        private readonly string PHONE_REGEX = @"^(?:\+?6?01)[0-46-9]-?\d{7,8}$";
        private int userId;
        protected string Username { get; set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Admin")
            {
                throw new HttpException(403, "Forbidden");
            }

            if (!int.TryParse(Request.QueryString["id"], out userId))
            {
                Response.Redirect("~/Pages/Educators/ViewAll.aspx");
                return;
            }

            if (!IsPostBack)
            {
                loadCountries();
                dobInput.Attributes["max"] = DateTime.Now.ToString("yyyy-MM-dd");
                loadUser();
            }
        }

        private void loadUser()
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    SELECT *
                    FROM Users
                    JOIN Roles
                    ON Users.RoleId = Roles.RoleId
                    WHERE UserId = @UserId AND RoleName = 'Educator'
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@UserId", userId);
                    connection.Open();

                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            Response.Redirect("~/Pages/Educators/ViewAll.aspx");
                            return;
                        }

                        Username = reader["Username"].ToString();
                        breadcrumbUsername.Text = reader["Username"].ToString();
                        emailInput.Text = reader["Email"].ToString();
                        usernameInput.Text = reader["Username"].ToString();
                        firstNameInput.Text = reader["FirstName"].ToString();
                        lastNameInput.Text = reader["LastName"].ToString();
                        phoneInput.Text = reader["PhoneNumber"].ToString();
                        genderInput.SelectedValue = reader["Gender"].ToString();
                        countryInput.SelectedValue = reader["Country"].ToString();

                        if (reader["DateOfBirth"] != DBNull.Value)
                        {
                            dobInput.Text = Convert.ToDateTime(reader["DateOfBirth"]).ToString("yyyy-MM-dd");
                        }
                    }
                }
            }
        }

        private void loadCountries()
        {
            countryInput.Items.Add(new ListItem("Select Country", ""));

            var countries = System.Globalization.CultureInfo
                .GetCultures(System.Globalization.CultureTypes.SpecificCultures)
                .Select(c => new System.Globalization.RegionInfo(c.LCID).EnglishName)
                .Distinct()
                .OrderBy(c => c);

            foreach (var country in countries)
            {
                countryInput.Items.Add(new ListItem(country, country));
            }
        }

        protected void updateUser(object sender, EventArgs e)
        {
            resetErrors();

            if (!validateLocal())
            {
                return;
            }

            if (!validateDatabase(emailInput.Text, usernameInput.Text))
            {
                return;
            }

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    UPDATE Users
                    SET
                        Email = @Email,
                        Username = @Username,
                        FirstName = @FirstName,
                        LastName = @LastName,
                        PhoneNumber = @Phone,
                        DateOfBirth = @DOB,
                        Gender = @Gender,
                        Country = @Country
                ";

                if (!string.IsNullOrWhiteSpace(passwordInput.Text))
                {
                    query += ", PasswordHash = @Password";
                }

                query += " WHERE UserId = @UserId";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@UserId", userId);
                    connection.Open();
                    command.Parameters.AddWithValue("@Email", emailInput.Text);
                    command.Parameters.AddWithValue("@Username", usernameInput.Text);
                    command.Parameters.AddWithValue("@FirstName", string.IsNullOrWhiteSpace(firstNameInput.Text) ? (object)DBNull.Value : firstNameInput.Text);
                    command.Parameters.AddWithValue("@LastName", string.IsNullOrWhiteSpace(lastNameInput.Text) ? (object)DBNull.Value : lastNameInput.Text);
                    command.Parameters.AddWithValue("@Phone", string.IsNullOrWhiteSpace(phoneInput.Text) ? (object)DBNull.Value : phoneInput.Text);
                    command.Parameters.AddWithValue("@DOB", string.IsNullOrEmpty(dobInput.Text) ? (object)DBNull.Value : dobInput.Text);
                    command.Parameters.AddWithValue("@Gender", string.IsNullOrWhiteSpace(genderInput.SelectedValue) ? (object)DBNull.Value : genderInput.SelectedValue);
                    command.Parameters.AddWithValue("@Country", countryInput.SelectedValue);

                    if (!string.IsNullOrWhiteSpace(passwordInput.Text))
                    {
                        string hashedPassword = BCrypt.Net.BCrypt.HashPassword(passwordInput.Text);

                        command.Parameters.AddWithValue("@Password", hashedPassword);
                    }

                    command.ExecuteNonQuery();
                }
            }

            Response.Redirect(ResolveUrl("~/Pages/Educators/ViewAll.aspx"));
        }

        private bool validateLocal()
        {
            bool isValid = true;

            if (string.IsNullOrWhiteSpace(emailInput.Text))
            {
                emailError.Text = "Email is required";
                emailError.Visible = true;
                isValid = false;
            }
            else if (!validateRegex(emailInput.Text, EMAIL_REGEX))
            {
                emailError.Text = "Invalid email format";
                emailError.Visible = true;
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(usernameInput.Text))
            {
                usernameError.Text = "Username is required";
                usernameError.Visible = true;
                isValid = false;
            }

            if (!string.IsNullOrWhiteSpace(passwordInput.Text))
            {
                if (passwordInput.Text != retypePasswordInput.Text)
                {
                    passwordError.Text = "Passwords do not match";
                    passwordError.Visible = true;
                    isValid = false;
                }
                else if (!validateRegex(passwordInput.Text, PASSWORDL_REGEX))
                {
                    passwordError.Text = "Password must be at least 8 characters and include a number";
                    passwordError.Visible = true;
                    isValid = false;
                }
            }

            if (string.IsNullOrWhiteSpace(firstNameInput.Text))
            {
                firstNameError.Text = "First name is required";
                firstNameError.Visible = true;
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(lastNameInput.Text))
            {
                lastNameError.Text = "Last name is required";
                lastNameError.Visible = true;
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(phoneInput.Text))
            {
                phoneError.Text = "Phone number is required";
                phoneError.Visible = true;
                isValid = false;
            }
            else if (!validateRegex(phoneInput.Text, PHONE_REGEX))
            {
                phoneError.Text = "Invalid phone number";
                phoneError.Visible = true;
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(dobInput.Text))
            {
                dobError.Text = "Date of birth is required";
                dobError.Visible = true;
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(genderInput.SelectedValue))
            {
                genderError.Text = "Gender is required";
                genderError.Visible = true;
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(countryInput.SelectedValue))
            {
                countryError.Text = "Role is required";
                countryError.Visible = true;
                isValid = false;
            }

            return isValid;
        }

        private bool validateDatabase(string email, string username)
        {
            bool isValid = true;

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                string query = @"
                    SELECT Email, Username
                    FROM Users
                    WHERE (Email = @Email OR Username = @Username)
                    AND UserId != @Id
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@Id", userId);
                    command.Parameters.AddWithValue("@Email", email);
                    command.Parameters.AddWithValue("@Username", username);

                    using (var reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            if (reader["Email"].ToString() == email)
                            {
                                emailError.Text = "Email already exists";
                                emailError.Visible = true;
                                isValid = false;
                            }

                            if (reader["Username"].ToString() == username)
                            {
                                usernameError.Text = "Username already exists";
                                usernameError.Visible = true;
                                isValid = false;
                            }
                        }
                    }
                }
            }

            return isValid;
        }

        private void resetErrors()
        {
            emailError.Visible = false;
            usernameError.Visible = false;
            passwordError.Visible = false;
            firstNameError.Visible = false;
            lastNameError.Visible = false;
            phoneError.Visible = false;
            dobError.Visible = false;
            genderError.Visible = false;
            countryError.Visible = false;
            return;
        }

        private bool validateRegex(string input, string pattern)
        {
            return Regex.IsMatch(input, pattern);
        }
    }
}