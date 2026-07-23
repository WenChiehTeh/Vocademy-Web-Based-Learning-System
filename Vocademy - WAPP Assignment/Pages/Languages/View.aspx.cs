using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Xml;
using Vocademy_WAPP_Assignment.Helpers;

namespace Vocademy___WAPP_Assignment.Pages.Languages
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
                Response.Redirect("~/Pages/Languages/ViewAll.aspx");
                return;
            }

            getLanguage(id);
        }

        private void getLanguage(string id)
        {
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    SELECT
                        Languages.*,
                        Users.Username AS CreatedBy
                    FROM Languages
                    JOIN Users
                    ON Languages.CreatedBy = Users.UserId
                    WHERE LanguageId = @Id
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue("@Id",id);
                    connection.Open();

                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            Response.Redirect("~/Pages/Languages/ViewAll.aspx");
                            return;
                        }

                        bool isActive = Convert.ToBoolean(reader["IsActive"]);

                        breadcrumbLanguage.Text = reader["Name"].ToString();
                        nameLabel.Text = SafeActions.safeValue(reader["Name"]);
                        nameDisplayLabel.Text = SafeActions.safeValue(reader["Name"]);
                        codeLabel.Text = SafeActions.safeValue(reader["Code"]);
                        codeDisplayLabel.Text = SafeActions.safeValue(reader["Code"]);
                        nativeNameLabel.Text = SafeActions.safeValue(reader["NativeName"]);
                        createdByLabel.Text = SafeActions.safeValue(reader["CreatedBy"]);
                        createdAtLabel.Text = SafeActions.safeDateTime(reader["CreatedAt"]);
                        updatedAtLabel.Text = SafeActions.safeDateTime(reader["UpdatedAt"]);
                        statusBadge.Text = isActive ? "Active" : "Inactive";
                        statusBadge.Variant = isActive ? "success" : "danger";
                    }
                }
            }
        }
    }
}