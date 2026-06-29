using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Controls.Layout
{
    public partial class Header_Educator : System.Web.UI.UserControl
    {
        public string Username { get; private set; }
        protected void Page_Load(object sender, EventArgs e)
        {
            Username = Session["Username"]?.ToString();
        }
    }
}