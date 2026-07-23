using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Net.NetworkInformation;
using System.Web;
using System.Xml.Linq;
using Vocademy___WAPP_Assignment.Controls.Components;

namespace Vocademy___WAPP_Assignment.Pages.Languages
{
    public partial class Create : System.Web.UI.Page
    {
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

        protected void createLanguage(object sender, EventArgs e)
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
                    INSERT INTO Languages
                    (CreatedBy, Name, Code, NativeName, IsActive)
                    VALUES
                    (@CreatedBy, @Name, @Code, @NativeName, @IsActive)
                ";

                using (SqlCommand command = new SqlCommand(insertQuery, connection))
                {

                    int currentUserId = Session["UserId"] != null
                    ? Convert.ToInt32(Session["UserId"])
                    : 1;

                    command.Parameters.AddWithValue("@CreatedBy", currentUserId);
                    command.Parameters.AddWithValue("@Name", nameInput.Text.Trim());
                    command.Parameters.AddWithValue("@Code", codeInput.Text.Trim().ToLower());
                    command.Parameters.AddWithValue("@NativeName",
                        string.IsNullOrWhiteSpace(nativeInput.Text.Trim())
                        ? DBNull.Value
                        : (object) nativeInput.Text.Trim());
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
                    WHERE Name = @Name OR Code = @Code
                ";

                using (SqlCommand detectDuplicateCommand = new SqlCommand(detectDuplicate, connection))
                {
                    detectDuplicateCommand.Parameters.AddWithValue("@Name", nameInput.Text.Trim());
                    detectDuplicateCommand.Parameters.AddWithValue("@Code", codeInput.Text.Trim().ToLower());

                    int exists = (int) detectDuplicateCommand.ExecuteScalar();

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