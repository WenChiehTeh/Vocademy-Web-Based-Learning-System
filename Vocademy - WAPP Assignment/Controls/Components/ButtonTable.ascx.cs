using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Drawing.Printing;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Controls.Components
{
    public partial class ButtonTable : System.Web.UI.UserControl
    {
        public DataTable DataSource
        {
            get => ViewState["Data"] as DataTable;
            set => ViewState["Data"] = value;
        }

        [PersistenceMode(PersistenceMode.InnerProperty)]
        [TemplateContainer(typeof(RepeaterItem))]
        public ITemplate ItemTemplate { get; set; }


        public string EntityName { get; set; } = "item";
        public string EntityNameSingular { get; set; } = "item";
        public string NavigateUrl { get; set; } = "/test.aspx";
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
            BindCards();
        }

        public string GetNavigateUrl(object dataItem)
        {
            string key =
                DataBinder.Eval(dataItem, KeyField).ToString();

            return string.Format(NavigateUrl, key);
        }

        public void BindCards()
        {
            if (DataSource == null) 
            {
                return;
            };

            LoadLanguages();

            var defaultView = DataSource.DefaultView;

            if (!string.IsNullOrWhiteSpace(SearchBox.Text))
            {
                var keyword = SearchBox.Text.Replace("'", "''");
                var filter = string.Join(" OR ", DataSource.Columns .Cast<DataColumn>().Select(c =>
                    $"CONVERT([{c.ColumnName}], 'System.String') LIKE '%{keyword}%'")
                );
                defaultView.RowFilter = filter;
            }

            if (!string.IsNullOrWhiteSpace(LanguageSelect.SelectedValue))
            {
                var languageId =
                    Convert.ToInt32(LanguageSelect.SelectedValue);

                var languageFilter =
                    $"LanguageId = {languageId}";

                if (!string.IsNullOrWhiteSpace(defaultView.RowFilter))
                {
                    defaultView.RowFilter =
                        $"({defaultView.RowFilter}) AND ({languageFilter})";
                }
                else
                {
                    defaultView.RowFilter = languageFilter;
                }
            }

            int totalRecords = defaultView.Count;
            var rows = defaultView.ToTable()
                .AsEnumerable()
                .Skip(CurrentPage * PageSize)
                .Take(PageSize)
                .ToList();

            DataTable pagedTable = DataSource.Clone();

            foreach (var row in rows)
            {
                pagedTable.ImportRow(row);
            }

            CardRepeater.DataSource = pagedTable;
            CardRepeater.DataBind();

            PrevButton.Enabled = CurrentPage > 0;
            NextButton.Enabled = (CurrentPage + 1) * PageSize < totalRecords;
            UpdatePageInfo(totalRecords);
        }

        private void LoadLanguages()
        {
            LanguageSelect.Items.Clear();

            LanguageSelect.Items.Add(
                new SelectOption("All Languages", "")
            );

            string sql = @"
        SELECT
            LanguageId,
            Name
        FROM Languages
        WHERE IsActive = 1
        ORDER BY Name
    ";

            using (SqlConnection connection =
                new SqlConnection(
                    ConfigurationManager
                        .ConnectionStrings["DefaultConnection"]
                        .ConnectionString
                ))
            {
                using (SqlCommand command =
                    new SqlCommand(sql, connection))
                {
                    connection.Open();

                    using (SqlDataReader reader =
                        command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            LanguageSelect.Items.Add(
                                new SelectOption(
                                    reader["Name"].ToString(),
                                    reader["LanguageId"].ToString()
                                )
                            );
                        }
                    }
                }
            }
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
}