using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Pages.Home
{
    public partial class Educator : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        public string username { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Educator")
            {
                throw new HttpException(403, "Forbidden");
            }

            if (!IsPostBack)
            {
                //int userId = Convert.ToInt32(Session["UserId"]);
                int userId = 1;
                Session["Username"] = username;
                loadAttemptTrend(userId);
                loadKpis(userId);
                loadContentDistribution(userId);
                loadTopQuizzes(userId);
                loadTopLessons(userId);
            }
        }
        private void loadAttemptTrend(int userId)
        {
            var dates = new List<string>();
            var counts = new List<int>();

            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT
                        CAST(UserQuizAttempts.CompletedAt AS DATE) AS AttemptDate,
                        COUNT(*) AS Attempts
                    FROM UserQuizAttempts
                    INNER JOIN Quizzes
                    ON UserQuizAttempts.QuizId = Quizzes.QuizId
                    WHERE
                        Quizzes.CreatedBy = @UserId AND
                        UserQuizAttempts.CompletedAt IS NOT NULL
                    GROUP BY CAST(UserQuizAttempts.CompletedAt AS DATE)
                    ORDER BY AttemptDate",
                connection))
                {
                    command.Parameters.AddWithValue("@UserId", userId);

                    using (var reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            dates.Add(
                                Convert.ToDateTime(reader["AttemptDate"])
                                    .ToString("dd MMM")
                            );

                            counts.Add(
                                Convert.ToInt32(reader["Attempts"])
                            );
                        }
                    }
                }
            }

            hfAttemptDates.Value = string.Join(",", dates);
            hfAttemptCounts.Value = string.Join(",", counts);
        }

        private void loadContentDistribution(int userId)
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                        SELECT
                        (
                            SELECT COUNT(*)
                            FROM Quizzes
                            WHERE CreatedBy = @UserId
                        ) AS QuizCount,

                        (
                            SELECT COUNT(*)
                            FROM Lessons
                            WHERE CreatedBy = @UserId
                        ) AS LessonCount",
                connection))
                {
                    command.Parameters.AddWithValue("@UserId", userId);

                    using (var reader = command.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            hfQuizCount.Value =
                                reader["QuizCount"].ToString();

                            hfLessonCount.Value =
                                reader["LessonCount"].ToString();
                        }
                    }
                }
            }
        }

        private void loadKpis(int userId)
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT
                    (
                        SELECT COUNT(*)
                        FROM Quizzes
                        WHERE CreatedBy = @UserId
                    ) AS TotalQuizzes,

                    (
                        SELECT COUNT(*)
                        FROM Lessons
                        WHERE CreatedBy = @UserId
                    ) AS TotalLessons,

                    (
                        SELECT COUNT(*)
                        FROM UserQuizAttempts
                        INNER JOIN Quizzes
                            ON UserQuizAttempts.QuizId = Quizzes.QuizId
                        WHERE Quizzes.CreatedBy = @UserId
                    ) AS TotalAttempts,

                    (
                        SELECT
                            ISNULL(
                                ROUND(
                                    AVG(CAST(QuizRatings.Rating AS DECIMAL(4,2))),
                                    1
                                ),
                                0
                            )
                        FROM QuizRatings
                        INNER JOIN Quizzes
                            ON QuizRatings.QuizId = Quizzes.QuizId
                        WHERE Quizzes.CreatedBy = @UserId
                    ) AS AverageRating
                ", connection))
                {
                    command.Parameters.AddWithValue("@UserId", userId);

                    using (var reader = command.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            totalQuizzes.Text = reader["TotalQuizzes"].ToString();
                            totalLessons.Text = reader["TotalLessons"].ToString();
                            totalAttempts.Text = reader["TotalAttempts"].ToString();
                            averageRating.Text = Convert.ToDecimal(reader["AverageRating"]).ToString("0.0");
                        }
                    }
                }
            }
        }

        private void loadTopQuizzes(int userId)
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT TOP 5
                        Quizzes.Title,
                        COUNT(UserQuizAttempts.AttemptId) AS Attempts,
                        ISNULL(
                            ROUND(
                                AVG(CAST(UserQuizAttempts.Score AS FLOAT)),
                                1
                            ),
                            0
                        ) AS AverageScore,
                        ISNULL(
                            ROUND(
                                AVG(CAST(QuizRatings.Rating AS DECIMAL(4,2))),
                                1
                            ),
                            0
                        ) AS AverageRating
                    FROM Quizzes
                    LEFT JOIN UserQuizAttempts ON Quizzes.QuizId = UserQuizAttempts.QuizId
                    LEFT JOIN QuizRatings ON Quizzes.QuizId = QuizRatings.QuizId
                    WHERE Quizzes.CreatedBy = @UserId
                    GROUP BY Quizzes.Title
                    ORDER BY Attempts DESC",
                connection))
                {
                    command.Parameters.AddWithValue("@UserId", userId);

                    using (var reader = command.ExecuteReader())
                    {
                        rptTopQuizzes.DataSource = reader;
                        rptTopQuizzes.DataBind();
                    }
                }
            }
        }

        private void loadTopLessons(int userId)
        {
            using (var connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (var command = new SqlCommand(@"
                    SELECT TOP 5
                        Lessons.Title,
                        ISNULL(
                            ROUND(
                                AVG(CAST(LessonRatings.Rating AS DECIMAL(4,2))),
                                1
                            ),
                            0
                        ) AS AverageRating
                    FROM Lessons
                    LEFT JOIN LessonRatings ON Lessons.LessonId = LessonRatings.LessonId
                    WHERE Lessons.CreatedBy = @UserId
                    GROUP BY Lessons.Title
                    ORDER BY AverageRating DESC",
                connection))
                {
                    command.Parameters.AddWithValue("@UserId", userId);

                    using (var reader = command.ExecuteReader())
                    {
                        rptTopLessons.DataSource = reader;
                        rptTopLessons.DataBind();
                    }
                }
            }
        }
    }
}