using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI;

namespace Vocademy___WAPP_Assignment.Controls.Components
{
    public partial class Select : UserControl
    {
        public List<SelectOption> Items { get; set; } = new List<SelectOption>();
        public string Placeholder { get; set; } = "Select";

        public string SelectedValue
        {
            get => selectedValue.Value;

            set => selectedValue.Value = value;
        }

        protected override void OnPreRender(EventArgs e)
        {
            base.OnPreRender(e);
            renderOptions();
            syncSelectedValue();
        }

        private void renderOptions()
        {
            string html = "";

            foreach (var item in Items)
            {
                html += $@"
                    <div 
                        class='
                            custom-select-option
                            px-3 py-2
                            text-sm
                            cursor-pointer
                            transition
                            hover:bg-[var(--primary)]
                            hover:text-[var(--bg-dark)]
                        '
                        data-value='{item.Value}'
                    >
                        {item.Text}
                    </div>
                ";
            }

            OptionsLiteral.Text = html;
        }

        private void syncSelectedValue()
        {
            var selectedItem = Items.FirstOrDefault(x => x.Value == SelectedValue);
            if (selectedItem != null)
            {
                selectedText.InnerText = selectedItem.Text;
                selectedText.Attributes["class"] = selectedText.Attributes["class"].Replace("text-[var(--text-muted)]","text-[var(--text)]");
            }
            else
            {
                selectedText.InnerText =Placeholder;
            }
        }
    }

    public class SelectOption
    {
        public SelectOption(string text, string value)
        {
            Text = text;
            Value = value;
        }

        public string Text { get; set; }
        public string Value { get; set; }
    }
}