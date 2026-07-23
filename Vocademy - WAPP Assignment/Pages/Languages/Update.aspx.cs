using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Vocademy___WAPP_Assignment.Controls.Components;

namespace Vocademy___WAPP_Assignment.Pages.Languages
{
    public partial class Update : System.Web.UI.Page
    {
        private int LanguageId
        {
            get
            {
                return Convert.ToInt32(Request.QueryString["id"]);
            }
        }
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Admin")
            {
                throw new HttpException(403, "Forbidden");
            }

            if (!IsPostBack)
            {
                loadStatusOptions();
                loadLanguage();
            }
        }

        private void loadStatusOptions()
        {
            statusInput.Items.Clear();

            statusInput.Items = new List<SelectOption>
            {
                new SelectOption("Active", "1"),
                new SelectOption("Inactive", "0")
            };
        }

        private void loadLanguage()
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                string query = @"
                    SELECT Name, Code, NativeName, IsActive
                    FROM Languages
                    WHERE LanguageId = @LanguageId
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@LanguageId", LanguageId);

                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            breadcrumbLanguage.Text = reader["Name"].ToString();
                            nameInput.Text = reader["Name"].ToString();
                            codeInput.Text = reader["Code"].ToString();
                            nativeInput.Text = reader["NativeName"].ToString();
                            statusInput.SelectedValue = 
                                Convert.ToBoolean(reader["IsActive"])
                                ? "1"
                                : "0";
                        } else
                        {
                            Response.Redirect("~/Pages/Languages/ViewAll.aspx");
                        }
                    }
                }
            }
        }

        protected void updateLanguage(object sender, EventArgs e)
        {
            resetErrors();

            if (!validateLocal())
            {
                return;
            }

            if (!validateDatabase())
            {
                return;
            }


            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                string insertQuery = @"
                    UPDATE Languages
                    SET
                        UpdatedAt = GETDATE(),
                        Name = @Name,
                        Code = @Code,
                        NativeName = @NativeName,
                        IsActive = @IsActive
                    WHERE LanguageId = @LanguageId
                ";

                using (SqlCommand command = new SqlCommand(insertQuery, connection))
                {
                    command.Parameters.AddWithValue("@LanguageId", LanguageId);
                    command.Parameters.AddWithValue("@Name", nameInput.Text.Trim());
                    command.Parameters.AddWithValue("@Code", codeInput.Text.Trim().ToLower());
                    command.Parameters.AddWithValue("@NativeName",
                        string.IsNullOrWhiteSpace(nativeInput.Text.Trim())
                        ? DBNull.Value
                        : (object)nativeInput.Text.Trim());
                    command.Parameters.AddWithValue("@IsActive", statusInput.SelectedValue == "1");
                    command.ExecuteNonQuery();
                }
            }

            Response.Redirect("~/Pages/Languages/ViewAll.aspx");
        }

        private bool validateLocal()
        {
            bool isValid = true;

            if (string.IsNullOrWhiteSpace(nameInput.Text.Trim()))
            {
                nameError.Text = "Language name is required.";
                nameError.Visible = true;
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(codeInput.Text.Trim()))
            {
                codeError.Text = "Language code is required.";
                codeError.Visible = true;
                isValid = false;
            }

            if (string.IsNullOrWhiteSpace(statusInput.SelectedValue))
            {
                statusError.Text = "Status is required.";
                statusError.Visible = true;
                isValid = false;
            }

            return isValid;
        }

        private bool validateDatabase()
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();
                bool isValid = true;

                string detectDuplicate = @"
                    SELECT COUNT(*)
                    FROM Languages
                    WHERE (Name = @Name OR Code = @Code)
                    AND LanguageId != @LanguageId
                ";

                using (SqlCommand detectDuplicateCommand = new SqlCommand(detectDuplicate, connection))
                {
                    detectDuplicateCommand.Parameters.AddWithValue("@LanguageId", LanguageId);
                    detectDuplicateCommand.Parameters.AddWithValue("@Name", nameInput.Text.Trim());
                    detectDuplicateCommand.Parameters.AddWithValue("@Code", codeInput.Text.Trim().ToLower());

                    int exists = (int)detectDuplicateCommand.ExecuteScalar();

                    if (exists > 0)
                    {
                        codeError.Text = "Language already exists.";
                        codeError.Visible = true;
                        isValid = false;
                    }

                    return isValid;
                }
            }
        }

        private void resetErrors()
        {
            nameError.Visible = false;
            codeError.Visible = false;
            nativeError.Visible = false;
            statusError.Visible = false;
        }
    }
}