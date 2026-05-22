using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Controls.Components
{
    public partial class Badge : System.Web.UI.UserControl
    {
        public string Text
        {
            get => BadgeEl.InnerText;
            set => BadgeEl.InnerText = value;
        }

        public string Variant { get; set; } = "primary";

        protected void Page_Load(object sender, EventArgs e)
        {
            switch (Variant)
            {
                case "success":
                    BadgeEl.Attributes["class"] += " bg-[var(--success)] text-[var(--bg-dark)]";
                    break;

                case "info":
                    BadgeEl.Attributes["class"] += " bg-[var(--info)] text-[var(--bg-dark)]";
                    break;

                case "warning":
                    BadgeEl.Attributes["class"] += " bg-[var(--warning)] text-[var(--bg-dark)]";
                    break;

                case "danger":
                    BadgeEl.Attributes["class"] += " bg-[var(--danger)] text-[var(--bg-dark)]";
                    break;

                default:
                    BadgeEl.Attributes["class"] += " bg-[var(--primary)] text-[var(--bg-dark)]";
                    break;
            }
        }
    }
}