using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using Vocademy___WAPP_Assignment.DTOs;

namespace Vocademy___WAPP_Assignment.Pages.ManageQuizzes
{
    public partial class View : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Admin")
            {
                throw new HttpException(403, "Forbidden");
            }

            if (!IsPostBack)
            {
                loadQuiz();
            }
        }

        private void loadQuiz()
        {
            if (!int.TryParse(Request.QueryString["id"], out int quizId))
            {
                Response.Redirect("~/Pages/Errors/404.aspx");
                return;
            }

            QuizDto quiz = null;

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (SqlCommand quizQuery = new SqlCommand(@"
                    SELECT
                        QuizId,
                        Title,
                        Description,
                        Difficulty,
                        Quizzes.CreatedBy,
                        IsApproved,
                        Name AS Language
                    FROM Quizzes
                    INNER JOIN Languages
                    ON Languages.LanguageId = Quizzes.LanguageId
                    WHERE Quizzes.QuizId = @quizId
                ", connection))
                {
                    quizQuery.Parameters.AddWithValue("@quizId", quizId);

                    using (SqlDataReader reader = quizQuery.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            Response.Redirect("~/Pages/Errors/404.aspx");
                            return;
                        }

                        quiz = new QuizDto
                        {
                            quizId = Convert.ToInt32(reader["QuizId"]),
                            title = reader["Title"].ToString(),
                            description = reader["Description"]?.ToString(),
                            difficulty = reader["Difficulty"].ToString(),
                            languageName = reader["Language"].ToString(),
                            createdBy = Convert.ToInt32(reader["CreatedBy"]),
                            isApproved = reader["IsApproved"] == DBNull.Value
                                ? (bool?)null
                                : Convert.ToBoolean(reader["IsApproved"]),
                            questions = new List<QuestionDto>()
                        };
                    }
                }

                using (SqlCommand questionQuery = new SqlCommand(@"
                    SELECT
                        QuestionId,
                        QuestionType,
                        QuestionText,
                        Caption,
                        FilePath,
                        OrderIndex
                    FROM Questions
                    WHERE QuizId = @quizId
                    ORDER BY OrderIndex ASC
                ", connection))
                {
                    questionQuery.Parameters.AddWithValue("@quizId", quizId);

                    using (SqlDataReader questionReader = questionQuery.ExecuteReader())
                    {
                        while (questionReader.Read())
                        {
                            quiz.questions.Add(new QuestionDto
                            {
                                index = Convert.ToInt32(questionReader["QuestionId"]),
                                type = questionReader["QuestionType"].ToString(),
                                question = questionReader["QuestionText"]?.ToString(),
                                caption = questionReader["Caption"]?.ToString(),
                                filePath = questionReader["FilePath"]?.ToString(),
                                choices = new List<ChoiceDto>()
                            });
                        }
                    }
                }

                foreach (var question in quiz.questions)
                {
                    using (SqlCommand choiceQuery = new SqlCommand(@"
                        SELECT
                            ChoiceText,
                            IsCorrect
                        FROM Choices
                        WHERE QuestionId = @questionId
                        ORDER BY OrderIndex ASC
                    ", connection))
                    {
                        choiceQuery.Parameters.AddWithValue("@questionId", question.index);

                        using (SqlDataReader choiceReader = choiceQuery.ExecuteReader())
                        {
                            while (choiceReader.Read())
                            {
                                question.choices.Add(new ChoiceDto
                                {
                                    text = choiceReader["ChoiceText"].ToString(),
                                    correct = Convert.ToBoolean(choiceReader["IsCorrect"])
                                });
                            }
                        }
                    }
                }
            }

            JavaScriptSerializer serializer = new JavaScriptSerializer();
            QuizJson.Value = serializer.Serialize(quiz);
        }
    }
}