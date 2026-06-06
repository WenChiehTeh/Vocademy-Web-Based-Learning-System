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

        public string Variant
        {
            get => ViewState["Variant"]?.ToString()
                ?? "primary";

            set => ViewState["Variant"] = value;
        }

        protected override void OnPreRender(
            EventArgs e)
        {
            base.OnPreRender(e);

            string classes =
                "px-2 py-1 text-sm rounded-[var(--square)]";

            switch (Variant)
            {
                case "success":

                    classes +=
                        " bg-[var(--success)] text-[var(--bg-dark)]";

                    break;

                case "info":

                    classes +=
                        " bg-[var(--info)] text-[var(--bg-dark)]";

                    break;

                case "warning":

                    classes +=
                        " bg-[var(--warning)] text-[var(--bg-dark)]";

                    break;

                case "danger":

                    classes +=
                        " bg-[var(--danger)] text-[var(--bg-dark)]";

                    break;

                default:

                    classes +=
                        " bg-[var(--primary)] text-[var(--bg-dark)]";

                    break;
            }

            BadgeEl.Attributes["class"] =
                classes;
        }
    }
}