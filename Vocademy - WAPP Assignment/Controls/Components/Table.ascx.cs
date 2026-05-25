using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Controls.Components
{
    public partial class Table : System.Web.UI.UserControl
    {
        public DataTable DataSource
        {
            get => ViewState["Data"] as DataTable;
            set => ViewState["Data"] = value;
        }

        public List<TableAction> Actions
        {
            get => ViewState["Actions"] as List<TableAction>;
            set => ViewState["Actions"] = value;
        }

        private string SortDirection
        {
            get => ViewState["SortDirection"] as string ?? "ASC";
            set => ViewState["SortDirection"] = value;
        }

        private string SortExpression
        {
            get => ViewState["SortExpression"] as string;
            set => ViewState["SortExpression"] = value;
        }

        public string EntityName { get; set; } = "user";
        public string BaseUrl { get; set; } = "users";
        public string ModalTitle { get; set; }
        public string ModalBody { get; set; }
        public string ModalButtonText { get; set; } = "Delete";
        public bool ShowCreateButton { get; set; } = true;
        public event EventHandler<int> OnDelete;
        public event EventHandler<TableActionEventArgs> OnAction;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(ModalTitle))
            {
                ModalTitle = $"Delete this {EntityName}?";
            }

            if (string.IsNullOrEmpty(ModalBody))
            {
                ModalBody = $"Are you sure you want to delete this {EntityName}? This action cannot be undone.";
            }

            DataTableModalConfirmBtn.Text = ModalButtonText;
            DataTableModalTitleSpan.InnerText = ModalTitle;
            DataTableModalBodySpan.InnerText = ModalBody;
            CreateBtn.Visible = ShowCreateButton;

            BindGrid();
        }

        public void BindGrid()
        {
            if (DataSource == null) return;

            Grid.Columns.Clear();
            Grid.RowDeleting += (s, e) => { };

            Grid.Columns.Clear(); // VERY IMPORTANT

            Dictionary<string, int> columnWidths = new Dictionary<string, int>
            {
                { "ID", 80 },
                { "Name", 200 },
                { "Email", 250 },
                { "Price", 120 },
                { "CreatedAt", 200 }
            };

            // Generate data columns FIRST
            foreach (DataColumn col in DataSource.Columns)
            {
                int width = columnWidths.ContainsKey(col.ColumnName)
                    ? columnWidths[col.ColumnName]
                    : 150;

                Grid.Columns.Add(new BoundField
                {
                    HeaderText = SplitPascalCase(col.ColumnName),
                    DataField = col.ColumnName,
                    SortExpression = col.ColumnName,
                    ItemStyle = { Width = Unit.Pixel(width) },
                    HeaderStyle = { Width = Unit.Pixel(width) }
                });
            }

            // THEN add Actions column LAST
            Grid.Columns.Add(new TemplateField
            {
                HeaderText = "Actions",
                ItemTemplate = new ActionTemplate(EntityName, Actions)
            });

            var dv = DataSource.DefaultView;

            if (!string.IsNullOrEmpty(SortExpression))
                dv.Sort = $"{SortExpression} {SortDirection}";

            if (!string.IsNullOrEmpty(SearchBox.Text))
            {
                var keyword = SearchBox.Text.Replace("'", "''");

                var filter = string.Join(" OR ",
                    DataSource.Columns.Cast<DataColumn>()
                    .Select(c => $"CONVERT([{c.ColumnName}], 'System.String') LIKE '%{keyword}%'"));

                dv.RowFilter = filter;
            }

            Grid.DataSource = dv;
            Grid.DataBind();

            PrevButton.Enabled = Grid.PageIndex > 0;
            NextButton.Enabled = Grid.PageIndex < Grid.PageCount - 1;

            UpdatePageInfo(dv.Count);
        }

        protected void PrevPage(object sender, EventArgs e)
        {
            if (Grid.PageIndex > 0)
            {
                Grid.PageIndex--;
                BindGrid();
            }
        }

        protected void NextPage(object sender, EventArgs e)
        {
            if (Grid.PageIndex < Grid.PageCount - 1)
            {
                Grid.PageIndex++;
                BindGrid();
            }
        }

        protected void CreateClick(object sender, EventArgs e)
        {
            string path = $"~/Pages/{BaseUrl}/Create.aspx";
            Response.Redirect(ResolveUrl(path));

        }

        protected void GridRowCommand(object sender, GridViewCommandEventArgs e)
        {
            var id = e.CommandArgument;

            switch (e.CommandName)
            {
                case "View":
                    Response.Redirect(ResolveUrl($"~/Pages/{BaseUrl}/View.aspx?id={id}"));
                    break;

                case "Edit":
                    Response.Redirect(ResolveUrl($"~/Pages/{BaseUrl}/Update.aspx?id={id}"));
                    break;
            }
        }

        protected void DataTableConfirmClick(object sender, EventArgs e)
        {
            int id = Convert.ToInt32(DataTableModalId.Value);
            string action = DataTableModalAction.Value;

            if (action == "Delete")
            {
                OnDelete?.Invoke(this, id);
            }
            else
            {
                OnAction?.Invoke(this,
                    new TableActionEventArgs
                    {
                        Id = id,
                        Action = action
                    });
            }

            ScriptManager.RegisterStartupScript(
                this,
                GetType(),
                "closeModal",
                "closeDataTableModal();",
                true
            );

            BindGrid();
        }

        protected void SearchChanged(object sender, EventArgs e)
        {
            BindGrid();
        }

        protected void GridSorting(object sender, GridViewSortEventArgs e)
        {
            if (SortExpression == e.SortExpression)
                SortDirection = SortDirection == "ASC" ? "DESC" : "ASC";
            else
            {
                SortExpression = e.SortExpression;
                SortDirection = "ASC";
            }

            BindGrid();
        }

        protected void UpdatePageInfo(int totalRecords)
        {
            if (totalRecords == 0)
            {
                PageInfoLabel.Text = $"No {EntityName}s found";
                return;
            }

            int start = Grid.PageIndex * Grid.PageSize + 1;
            int end = Math.Min(start + Grid.PageSize - 1, totalRecords);

            PageInfoLabel.Text = $"Showing {start}-{end} of {totalRecords} {EntityName}s";
        }

        private string SplitPascalCase(string input)
        {
            return System.Text.RegularExpressions.Regex.Replace(
                input,
                @"(?<=[a-z])([A-Z])|(?<=[A-Z])([A-Z][a-z])",
                " $1$2"
            );
        }
    }

    public class ActionTemplate : ITemplate
    {
        private readonly string _entityName;
        private readonly List<TableAction> _actions;
        public ActionTemplate(string entityName, List<TableAction> actions)
        {
            _entityName = entityName;
            _actions = actions;
        }
        public void InstantiateIn(Control container)
        {
            var panel = new Panel
            {
                CssClass = "flex justify-end gap-2"
            };

            foreach (var action in _actions)
            {
                panel.Controls.Add(CreateButton(action));
            }

            container.Controls.Add(panel);
        }

        private LinkButton CreateButton(TableAction action)
        {
            var btn = new System.Web.UI.WebControls.LinkButton
            {
                CommandName = action.UseModal ? "" : action.Name,
                CssClass = @"
                    flex items-center justify-center
                    w-8 h-8
                    rounded-[var(--square)]
                    bg-[var(--bg-light)] hover:bg-[var(--bg)]
                    text-white
                    transition cursor-pointer
                "
            };

            // 👇 Add icon inside button
            btn.Controls.Add(new LiteralControl(GetIcon(action)));

            // pass ID (same as before)
            btn.DataBinding += (sender, e) =>
            {
                var button = (LinkButton)sender;
                var container = (IDataItemContainer)button.NamingContainer;

                var id = DataBinder.Eval(container.DataItem, "ID");

                button.CommandArgument = id.ToString();

                if (action.UseModal)
                {
                    button.CommandName = action.Name;
                    button.CausesValidation = false;
                    button.Attributes["data-id"] = id.ToString();
                    button.Attributes["data-entity"] = _entityName;
                    button.Attributes["data-action"] = action.Name;
                    button.Attributes["data-title"] = action.ModalTitle;
                    button.Attributes["data-body"] = action.ModalBody;
                    button.Attributes["data-button-text"] = action.ModalButtonText;
                    button.Attributes["data-button-css"] = action.ModalButtonCssClass;
                    button.OnClientClick = "openDataTableModal(this); return false;";
                }
            };
            return btn;
        }

        private string GetIcon(TableAction action)
        {
            return $@"
                <i 
                    data-lucide='{action.Icon}' 
                    class='{action.ColorClass}' 
                    width='22' 
                    height='22'>
                </i>
                                 ";
        }
    }

    [Serializable]
    public class TableAction
    {
        public string Name { get; set; }
        public string Icon { get; set; }
        public string ColorClass { get; set; }
        public bool UseModal { get; set; } = false;
        
        public string ModalTitle { get; set; }
        public string ModalBody { get; set; }
        public string ModalButtonText { get; set; }
        public string ModalButtonCssClass { get; set; }
    }

    public class TableActionEventArgs : EventArgs
    {
        public int Id { get; set; }
        public string Action { get; set; }
    }
}