using System;
using System.Collections.Generic;
using System.Data;
using System.Drawing.Printing;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.ComponentModel;

namespace Vocademy___WAPP_Assignment.Controls.Components
{
    public partial class CardTable : System.Web.UI.UserControl
    {

        public DataTable DataSource
        {
            get => ViewState["Data"] as DataTable;
            set => ViewState["Data"] = value;
        }
        public event EventHandler<DeleteEventArgs> DeleteRequested;

        [PersistenceMode(PersistenceMode.InnerProperty)]
        [TemplateContainer(typeof(RepeaterItem))]
        public ITemplate ItemTemplate { get; set; }

        public bool ShowCreateButton { get; set; } = false;

        public string EntityName { get; set; } = "item";
        public string EntityNameSingular { get; set; } = "item";
        public string EntityUrl
        {
            get => ViewState["EntityUrl"]?.ToString();

            set => ViewState["EntityUrl"] = value;
        }
        public string KeyField
        {
            get => ViewState["KeyField"]?.ToString()
                ?? "ID";

            set => ViewState["KeyField"] = value;
        }

        private int CurrentPage
        {
            get => ViewState["CurrentPage"] != null
                ? (int)ViewState["CurrentPage"]
                : 0;

            set => ViewState["CurrentPage"] = value;
        }

        public int PageSize { get; set; } = 6;

        protected void Page_Load(object sender, EventArgs e)
        {
            CreateBtn.Visible = ShowCreateButton;

            System.Diagnostics.Debug.WriteLine(
                DeleteRequested == null
                    ? "EVENT NOT ATTACHED"
                    : "EVENT ATTACHED"
            );

            BindCards();
        }

        public void BindCards()
        {
            if (DataSource == null) return;

            var dv = DataSource.DefaultView;

            // SEARCH
            if (!string.IsNullOrWhiteSpace(SearchBox.Text))
            {
                var keyword = SearchBox.Text
                    .Replace("'", "''");

                var filter = string.Join(
                    " OR ",
                    DataSource.Columns
                        .Cast<DataColumn>()
                        .Select(c =>
                            $"CONVERT([{c.ColumnName}], 'System.String') LIKE '%{keyword}%'")
                );

                dv.RowFilter = filter;
            }

            // PAGINATION
            int totalRecords = dv.Count;

            var rows = dv.ToTable()
                .AsEnumerable()
                .Skip(CurrentPage * PageSize)
                .Take(PageSize)
                .ToList();

            DataTable pagedTable =
                DataSource.Clone();

            foreach (var row in rows)
            {
                pagedTable.ImportRow(row);
            }

            CardRepeater.DataSource = pagedTable;
            CardRepeater.DataBind();

            // BUTTON STATES
            PrevButton.Enabled = CurrentPage > 0;

            NextButton.Enabled =
                (CurrentPage + 1) * PageSize < totalRecords;

            UpdatePageInfo(totalRecords);
        }

        protected void CardRepeater_ItemDataBound(
            object sender,
            RepeaterItemEventArgs e)
        {
            if (
                e.Item.ItemType == ListItemType.Item ||
                e.Item.ItemType == ListItemType.AlternatingItem
            )
            {
                var placeholder =
                    (PlaceHolder)e.Item.FindControl(
                        "CardContentPlaceHolder"
                    );

                if (
                    placeholder != null &&
                    ItemTemplate != null
                )
                {
                    ItemTemplate.InstantiateIn(
                        placeholder
                    );

                    placeholder.BindingContainer.DataBind();
                }
            }
        }

        protected void CardCommand(
    object source,
    RepeaterCommandEventArgs e)
        {
            int id = Convert.ToInt32(
                e.CommandArgument
            );

            switch (e.CommandName)
            {
                case "View":

                    Response.Redirect(
                        $"~/Pages/{EntityUrl}/View.aspx?id={id}"
                    );

                    break;

                case "Edit":

                    Response.Redirect(
                        $"~/Pages/{EntityUrl}/Update.aspx?id={id}"
                    );

                    break;
            }
        }

        protected void DeleteConfirmClick(object sender, EventArgs e)
        {
            int id = Convert.ToInt32(DeleteIdHidden.Value);

            DeleteRequested?.Invoke(this, new DeleteEventArgs { Id = id });

            BindCards();
        }

        protected void SearchChanged(object sender, EventArgs e)
        {
            CurrentPage = 0;
            BindCards();
        }

        protected void PrevPage(object sender, EventArgs e)
        {
            if (CurrentPage > 0)
            {
                CurrentPage--;
                BindCards();
            }
        }

        protected void NextPage(object sender, EventArgs e)
        {
            CurrentPage++;
            BindCards();
        }

        private void UpdatePageInfo(int totalRecords)
        {
            if (totalRecords == 0)
            {
                PageInfoLabel.Text = $"No {EntityName}s found";
                return;
            }

            int start = CurrentPage * PageSize + 1;

            int end = Math.Min(
                start + PageSize - 1,
                totalRecords
            );

            PageInfoLabel.Text =
                $"Showing {start}-{end} of {totalRecords} {EntityName}s";
        }
    }

    public class DeleteEventArgs : EventArgs
    {
        public int Id { get; set; }
    }
}