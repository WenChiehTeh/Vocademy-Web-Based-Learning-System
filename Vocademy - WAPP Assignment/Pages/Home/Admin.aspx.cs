using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Pages.Home
{
    public partial class Admin : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        public string Username { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            //if (Session["UserId"] == null)
            //{
            //    Response.Redirect("~/Pages/Auth/Login.aspx");
            //    return;
            //}
            Username = Session["Username"]?.ToString() ?? "Admin";

            if (!IsPostBack)
            {
                loadKpis();
                loadRegistrationTrend();
                loadRoleDistribution();
                loadPendingQuizzes();
                loadPendingLessons();
            }
        }

        private void loadKpis()
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT
                    (
                        SELECT COUNT(*)
                        FROM Users
                        WHERE DeletedAt IS NULL
                    ) AS TotalUsers,

                    (
                        SELECT COUNT(*)
                        FROM Languages
                        WHERE IsActive = 1
                    ) AS TotalLanguages,

                    (
                        SELECT COUNT(*)
                        FROM Quizzes
                        WHERE IsApproved = 0
                    ) AS PendingQuizzes,

                    (
                        SELECT COUNT(*)
                        FROM Lessons
                        WHERE ISNULL(IsApproved,0) = 0
                    ) AS PendingLessons
                ", connection))
                {
                    using (var reader = command.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            totalUsers.Text = reader["TotalUsers"].ToString();
                            totalLanguages.Text = reader["TotalLanguages"].ToString();
                            pendingQuizzes.Text = reader["PendingQuizzes"].ToString();
                            pendingLessons.Text = reader["PendingLessons"].ToString();
                        }
                    }
                }
            }
        }

        private void loadRegistrationTrend()
        {
            var dates = new List<string>();
            var counts = new List<int>();

            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT
                        CAST(CreatedAt AS DATE) AS RegistrationDate,
                        COUNT(*) AS Registrations
                    FROM Users
                    GROUP BY CAST(CreatedAt AS DATE)
                    ORDER BY RegistrationDate
                ", connection))
                {
                    using (var reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            dates.Add(Convert.ToDateTime(reader["RegistrationDate"]).ToString("dd MMM"));
                            counts.Add(Convert.ToInt32(reader["Registrations"]));
                        }
                    }
                }
            }

            hfRegistrationDates.Value = string.Join(",", dates);
            hfRegistrationCounts.Value = string.Join(",", counts);
        }

        private void loadRoleDistribution()
        {
            var labels = new List<string>();
            var counts = new List<int>();

            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT
                        Roles.RoleName,
                        COUNT(*) AS Total
                    FROM Users
                    INNER JOIN Roles
                        ON Users.RoleId = Roles.RoleId
                    GROUP BY Roles.RoleName
                ", connection))
                {
                    using (var reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            labels.Add(reader["RoleName"].ToString());

                            counts.Add(
                                Convert.ToInt32(reader["Total"])
                            );
                        }
                    }
                }
            }

            hfRoleLabels.Value = string.Join(",", labels);
            hfRoleCounts.Value = string.Join(",", counts);
        }

        private void loadPendingQuizzes()
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT TOP 5
                        Quizzes.Title,
                        Users.Username,
                        Languages.Name AS Language,
                        Quizzes.CreatedAt
                    FROM Quizzes
                    INNER JOIN Users
                        ON Quizzes.CreatedBy = Users.UserId
                    INNER JOIN Languages
                        ON Quizzes.LanguageId = Languages.LanguageId
                    WHERE Quizzes.IsApproved = 0
                    ORDER BY Quizzes.CreatedAt DESC
                ", connection))
                {
                    using (var adapter = new SqlDataAdapter(command))
                    {
                        var table = new DataTable();

                        adapter.Fill(table);

                        rptPendingQuizzes.DataSource = table;
                        rptPendingQuizzes.DataBind();
                    }
                }
            }
        }

        private void loadPendingLessons()
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT TOP 5
                        Lessons.Title,
                        Users.Username,
                        Languages.Name AS Language,
                        Lessons.CreatedAt
                    FROM Lessons
                    INNER JOIN Users
                        ON Lessons.CreatedBy = Users.UserId
                    INNER JOIN Languages
                        ON Lessons.LanguageId = Languages.LanguageId
                    WHERE ISNULL(Lessons.IsApproved,0) = 0
                    ORDER BY Lessons.CreatedAt DESC
                ", connection))
                {
                    using (var adapter = new SqlDataAdapter(command))
                    {
                        var table = new DataTable();

                        adapter.Fill(table);

                        rptPendingLessons.DataSource = table;
                        rptPendingLessons.DataBind();
                    }
                }
            }
        }
    }
}