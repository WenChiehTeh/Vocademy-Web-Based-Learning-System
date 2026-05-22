using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Controls.Layout
{
    public partial class Sidebar : System.Web.UI.UserControl
    {

        public string Username { get; set; }
        public string Role { get; set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                Username = Session["Username"]?.ToString() ?? "PWNED?";
                Role = Session["Role"]?.ToString() ?? "HOW?";
            }
        }
    }
}