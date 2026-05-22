using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Routing;
using System.Web.Security;
using System.Web.SessionState;
using System.Web.UI;

namespace Vocademy___WAPP_Assignment
{
    public class Global : System.Web.HttpApplication
    {

        protected void Application_Start(object sender, EventArgs e)
        {
            ScriptManager.ScriptResourceMapping.AddDefinition("jquery", new ScriptResourceDefinition
            {
                Path = "~/Scripts/jquery-3.7.0.min.js",
                DebugPath = "~/Scripts/jquery-3.7.0.js",
                CdnPath = "https://code.jquery.com/jquery-3.7.0.min.js",
                CdnDebugPath = "https://code.jquery.com/jquery-3.7.0.js"
            });

            RouteTable.Routes.MapPageRoute(
                "DefaultRoute",
                "",
                "~/Pages/Auth/Login.aspx"
            );
        }

        protected void Session_Start(object sender, EventArgs e)
        {

        }

        protected void Application_BeginRequest(object sender, EventArgs e)
        {

        }

        protected void Application_AuthenticateRequest(object sender, EventArgs e)
        {
            FormsAuthenticationTicket ticket;
            var DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
            var context = HttpContext.Current;
            var authCookie = context.Request.Cookies[FormsAuthentication.FormsCookieName];

            if (authCookie == null)
            {
                return;
            }

            try
            {
                ticket = FormsAuthentication.Decrypt(authCookie.Value);
            }
            catch
            {
                return;
            }

            if (ticket == null || ticket.Expired)
            {
                return;
            }

            if (context.Session["UserId"] != null)
            {
                return;
            }

            var email = ticket.Name;

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (SqlCommand command = new SqlCommand(@"
                    SELECT UserId, Username, RoleName
                    FROM Users
                    JOIN Roles ON Users.RoleId = Roles.RoleId
                    WHERE Users.Email = @email",
                    connection))
                {
                    command.Parameters.AddWithValue("@email", email);

                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (!reader.Read())
                            return;

                        context.Session["UserId"] = (int)reader["UserId"];
                        context.Session["UserName"] = reader["Username"].ToString();
                        context.Session["Role"] = reader["RoleName"].ToString();
                    }
                }
            }
        }

        protected void Application_Error(object sender, EventArgs e)
        {

        }

        protected void Session_End(object sender, EventArgs e)
        {

        }

        protected void Application_End(object sender, EventArgs e)
        {

        }
    }
}