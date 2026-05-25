using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using Vocademy___WAPP_Assignment.Controls.Components;
using Vocademy___WAPP_Assignment.DTOs;

namespace Vocademy___WAPP_Assignment.Pages.Quizzes
{
    public partial class Update : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                loadLanguages();
                loadDifficulties();
                loadQuiz();
            }
        }

        private void loadLanguages()
        {
            LanguageInput.Items.Clear();

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                string query = @"
                    SELECT LanguageId, Name
                    FROM Languages
                    WHERE IsActive = 1
                    ORDER BY Name ASC
                ";

                using (SqlCommand command = new SqlCommand(query, connection))
                {
                    connection.Open();

                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            LanguageInput.Items.Add(new SelectOption(reader["Name"].ToString(), reader["LanguageId"].ToString()));
                        }
                    }
                }
            }
        }

        private void loadDifficulties()
        {
            DifficultyInput.Items.Add(new SelectOption("Beginner", "Beginner"));
            DifficultyInput.Items.Add(new SelectOption("Intermediate", "Intermediate"));
            DifficultyInput.Items.Add(new SelectOption("Hard", "Hard"));
        }

        protected void SubmitBtn_Click(object sender, EventArgs e)
        {
            // process meta
            var title = QuizTitle.Text.Trim();
            var description = QuizDescription.Text.Trim();
            var difficulty = DifficultyInput.SelectedValue;
            int currentUserId = Session["UserId"] != null
                ? Convert.ToInt32(Session["UserId"])
                : 1;

            if (string.IsNullOrEmpty(title))
            {
                ShowPageError("Title is required.");
                return;
            }

            if (string.IsNullOrEmpty(LanguageInput.SelectedValue))
            {
                ShowPageError("Language is required.");
                return;
            }

            if (string.IsNullOrEmpty(difficulty))
            {
                ShowPageError("Difficulty is required.");
                return;
            }

            var languageId = Convert.ToInt32(LanguageInput.SelectedValue);

            var questionData = QuestionsJson.Value;
            if (string.IsNullOrEmpty(questionData))
            {
                ShowPageError("Please add at least one question.");
                return;
            }

            var deserializer = new JavaScriptSerializer();
            var questions = deserializer.Deserialize<List<QuestionDto>>(questionData);

            // ── 3. Save uploaded files & match to questions ─────────────────────
            string basePath = Server.MapPath("~/Uploads");
            string imagePath = Path.Combine(basePath, "Images");
            string audioPath = Path.Combine(basePath, "Audio");

            Directory.CreateDirectory(basePath);
            Directory.CreateDirectory(imagePath);
            Directory.CreateDirectory(audioPath);

            foreach (var q in questions)
            {
                if (q.type == "image" || q.type == "audio")
                {
                    // File inputs are named fileImg_{index} or fileAud_{index}
                    var prefix = q.type == "image" ? "fileImg_" : "fileAud_";

                    ShowPageError(
                        "Looking for file key: "
                        + prefix + q.index
                    );

                    var postedFile = Request.Files[prefix + q.index];

                    if (postedFile == null)
                    {
                        ShowPageError(
                            "postedFile NULL for key: "
                            + prefix + q.index
                        );

                        return;
                    }

                    if (postedFile != null && postedFile.ContentLength > 0)
                    {
                        // Get extension safely
                        var ext = Path.GetExtension(postedFile.FileName).ToLowerInvariant();

                        // Generate unique filename
                        var fileName = $"{Guid.NewGuid()}{ext}";

                        // Decide target folder
                        string targetFolder;
                        string virtualFolder;

                        if (q.type == "image")
                        {
                            targetFolder = imagePath;
                            virtualFolder = "/Uploads/Images/";
                        }
                        else
                        {
                            targetFolder = audioPath;
                            virtualFolder = "/Uploads/Audio/";
                        }

                        // Full physical path
                        var savePath = Path.Combine(targetFolder, fileName);

                        // Save file
                        postedFile.SaveAs(savePath);

                        // Save relative path to DB
                        q.filePath = virtualFolder + fileName;
                    }
                }
            }

            try
            {
                using (var connection = new SqlConnection(DATABASE_KEY))
                {
                    connection.Open();

                    int quizId;

                    System.Diagnostics.Debug.WriteLine(basePath);

                    using (var insertQuizCommand = new SqlCommand(@"
                        INSERT INTO Quizzes
                        (
                            Title,
                            Description,
                            CreatedAt,
                            CreatedBy,
                            LanguageId,
                            Difficulty
                        )
                        VALUES
                        (
                            @title,
                            @desc,
                            GETDATE(),
                            @createdBy,
                            @languageId,
                            @difficulty
                        );

                        SELECT SCOPE_IDENTITY();", connection))
                    {
                        insertQuizCommand.Parameters.AddWithValue("@title", title);
                        insertQuizCommand.Parameters.AddWithValue("@desc", (object)description ?? DBNull.Value);
                        insertQuizCommand.Parameters.AddWithValue("@createdBy", currentUserId);
                        insertQuizCommand.Parameters.AddWithValue("@languageId", languageId);
                        insertQuizCommand.Parameters.AddWithValue("@difficulty", DifficultyInput.SelectedValue);
                        quizId = Convert.ToInt32(insertQuizCommand.ExecuteScalar());
                    }

                    foreach (var question in questions)
                    {
                        int questionId;

                        using (var insertQuestionCommand = new SqlCommand(@"
                            INSERT INTO Questions 
                            (
                                QuizId,
                                QuestionType,
                                QuestionText,
                                Caption,
                                FilePath,
                                OrderIndex
                            )
                            VALUES
                            (
                                @quizId,
                                @type,
                                @text,
                                @caption,
                                @filePath,
                                @orderIndex
                            );
                            SELECT SCOPE_IDENTITY();", connection))
                        {
                            insertQuestionCommand.Parameters.AddWithValue("@quizId", quizId);
                            insertQuestionCommand.Parameters.AddWithValue("@type", question.type);
                            insertQuestionCommand.Parameters.AddWithValue("@text", (object)question.question ?? DBNull.Value);
                            insertQuestionCommand.Parameters.AddWithValue("@caption", (object)question.caption ?? DBNull.Value);
                            insertQuestionCommand.Parameters.AddWithValue("@filePath", (object)question.filePath ?? DBNull.Value);
                            insertQuestionCommand.Parameters.AddWithValue("@orderIndex", question.index);
                            questionId = Convert.ToInt32(insertQuestionCommand.ExecuteScalar());
                        }

                        for (int choiceIndex = 0; choiceIndex < question.choices.Count; choiceIndex++)
                        {
                            var choice = question.choices[choiceIndex];

                            using (var insertChoiceCommand = new SqlCommand(@"
                                INSERT INTO Choices
                                (
                                    QuestionId,
                                    ChoiceText,
                                    IsCorrect,
                                    OrderIndex
                                )
                                VALUES
                                (
                                    @questionId,
                                    @text,
                                    @isCorrect,
                                    @orderIndex
                                )", connection))
                            {
                                insertChoiceCommand.Parameters.AddWithValue("@questionId", questionId);
                                insertChoiceCommand.Parameters.AddWithValue("@text", choice.text);
                                insertChoiceCommand.Parameters.AddWithValue("@isCorrect", choice.correct);
                                insertChoiceCommand.Parameters.AddWithValue("@orderIndex", choiceIndex);
                                insertChoiceCommand.ExecuteNonQuery();
                            }
                        }
                    }

                    Response.Redirect($"~/Pages/Quizzes/View.aspx?id={quizId}", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }
            }
            catch (Exception exception)
            {
                ShowPageError(exception.Message);
            }
        }

        private void ShowPageError(string message)
        {
            Page.ClientScript.RegisterStartupScript(GetType(), "pageError", $@"
            (function() {{
                var banner = document.getElementById('pageErrorBanner');
                var text   = document.getElementById('pageErrorText');
                text.textContent = '{message.Replace("'", "\\'")}';
                banner.classList.remove('hidden');
                banner.classList.add('flex');
                if (window.lucide) lucide.createIcons();
            }})();
        ", addScriptTags: true);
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
                        Name AS Language,
                        Quizzes.LanguageId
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
                            languageId = Convert.ToInt32(reader["LanguageId"]),
                            createdBy = Convert.ToInt32(reader["CreatedBy"]),
                            isApproved = reader["IsApproved"] == DBNull.Value
                                ? (bool?)null
                                : Convert.ToBoolean(reader["IsApproved"]),
                            questions = new List<QuestionDto>()
                        };

                        LanguageInput.SelectedValue = quiz.languageId.ToString();
                        DifficultyInput.SelectedValue = quiz.difficulty;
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