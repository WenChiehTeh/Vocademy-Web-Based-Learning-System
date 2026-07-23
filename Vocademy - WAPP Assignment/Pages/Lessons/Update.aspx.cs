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

namespace Vocademy___WAPP_Assignment.Pages.Lessons
{
    public partial class Update : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        private string UploadFolder = "Uploads";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Role"]?.ToString() != "Educator")
            {
                throw new HttpException(403, "Forbidden");
            }

            if (!IsPostBack)
            {
                loadLanguages();
                loadDifficulties();
                loadLesson();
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
            if (!int.TryParse(Request.QueryString["id"], out int lessonId))
            {
                Response.Redirect("~/Pages/Errors/404.aspx");
                return;
            }

            var title = LessonTitle.Text.Trim();
            var description = LessonDescription.Text.Trim();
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

            var lessonCardData = FlashcardsJson.Value;
            if (string.IsNullOrEmpty(lessonCardData))
            {
                ShowPageError("Please add at least one flashcard.");
                return;
            }

            var deserializer = new JavaScriptSerializer();
            var lessonCards = deserializer.Deserialize<List<LessonCardDto>>(lessonCardData);

            string basePath = Server.MapPath("~/Uploads");
            string imagePath = Path.Combine(basePath, "Images");
            string audioPath = Path.Combine(basePath, "Audio");

            Directory.CreateDirectory(basePath);
            Directory.CreateDirectory(imagePath);
            Directory.CreateDirectory(audioPath);

            foreach (var card in lessonCards)
            {
                if (card.type == "image" || card.type == "audio")
                {
                    var prefix = card.type == "image" ? "fileImg_" : "fileAud_";
                    var postedFile = Request.Files[prefix + card.index];

                    if (postedFile == null)
                    {
                        continue;
                    }

                    if (postedFile != null && postedFile.ContentLength > 0)
                    {
                        var ext = Path.GetExtension(postedFile.FileName).ToLowerInvariant();

                        var fileName = $"{Guid.NewGuid()}{ext}";
                        string targetFolder;
                        string virtualFolder;

                        if (card.type == "image")
                        {
                            targetFolder = imagePath;
                            virtualFolder = "/Uploads/Images/";
                        }
                        else
                        {
                            targetFolder = audioPath;
                            virtualFolder = "/Uploads/Audio/";
                        }

                        var savePath = Path.Combine(targetFolder, fileName);
                        postedFile.SaveAs(savePath);
                        card.filePath = virtualFolder + fileName;
                    }
                }
            }

            try
            {
                using (var connection = new SqlConnection(DATABASE_KEY))
                {
                    connection.Open();

                    using (var updateLessonCommand = new SqlCommand(@"
                        UPDATE Lessons
                        SET
                            Title = @title,
                            Description = @desc,
                            LanguageId = @languageId,
                            Difficulty = @difficulty,
                            UpdatedAt = GETDATE()

                        WHERE LessonId = @lessonId

                    ", connection))
                    {
                        updateLessonCommand.Parameters.AddWithValue("@lessonId", lessonId);
                        updateLessonCommand.Parameters.AddWithValue("@title",title);
                        updateLessonCommand.Parameters.AddWithValue("@desc", string.IsNullOrWhiteSpace(description)
                            ? DBNull.Value
                            : (object)description
                        );
                        updateLessonCommand.Parameters.AddWithValue("@languageId",languageId);
                        updateLessonCommand.Parameters.AddWithValue("@difficulty", difficulty);
                        updateLessonCommand.ExecuteNonQuery();
                    }

                    using (var deleteCardsCommand = new SqlCommand(@"
                        DELETE FROM LessonCards
                        WHERE LessonId = @lessonId
                    ", connection))
                    {
                        deleteCardsCommand.Parameters.AddWithValue("@lessonId",lessonId);

                        deleteCardsCommand.ExecuteNonQuery();
                    }

                    foreach (var card in lessonCards)
                    {
                        using (var insertCardCommand = new SqlCommand(@"
                            INSERT INTO LessonCards
                            (
                                LessonId,
                                CardType,
                                Content,
                                Answer,
                                Caption,
                                FilePath,
                                OrderIndex
                            )
                            VALUES
                            (
                                @lessonId,
                                @type,
                                @content,
                                @answer,
                                @caption,
                                @filePath,
                                @orderIndex
                            )

                        ", connection))
                        {
                            insertCardCommand.Parameters.AddWithValue("@lessonId", lessonId);
                            insertCardCommand.Parameters.AddWithValue("@type", card.type);
                            insertCardCommand.Parameters.AddWithValue("@content", string.IsNullOrWhiteSpace(card.content)
                                ? DBNull.Value
                                : (object)card.content);
                            insertCardCommand.Parameters.AddWithValue("@answer", string.IsNullOrWhiteSpace(card.answer)
                                ? DBNull.Value
                                : (object)card.answer);
                            insertCardCommand.Parameters.AddWithValue("@caption", string.IsNullOrWhiteSpace(card.caption)
                                ? DBNull.Value
                                : (object)card.caption);
                            insertCardCommand.Parameters.AddWithValue("@filePath", (object)card.filePath ?? DBNull.Value);
                            insertCardCommand.Parameters.AddWithValue("@orderIndex", card.index);
                            insertCardCommand.ExecuteNonQuery();
                        }
                    }

                    Response.Redirect($"~/Pages/Lessons/View.aspx?id={lessonId}", false);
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

        private void loadLesson()
        {
            if (!int.TryParse(Request.QueryString["id"], out int lessonId))
            {
                Response.Redirect("~/Pages/Errors/404.aspx");
                return;
            }

            LessonDto lesson = null;

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                using (SqlCommand lessonQuery = new SqlCommand(@"
                    SELECT
                        LessonId,
                        Title,
                        Description,
                        Difficulty,
                        Lessons.LanguageId,
                        Lessons.CreatedBy,
                        IsApproved,
                        Languages.Name AS Language
                    FROM Lessons
                    INNER JOIN Languages
                    ON Languages.LanguageId = Lessons.LanguageId
                    WHERE Lessons.LessonId = @lessonId
                ", connection))
                {
                    lessonQuery.Parameters.AddWithValue("@lessonId", lessonId);
                    using (SqlDataReader reader = lessonQuery.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            Response.Redirect("~/Pages/Errors/404.aspx");
                            return;
                        }

                        lesson = new LessonDto
                        {
                            lessonId = Convert.ToInt32(reader["LessonId"]),
                            title = reader["Title"].ToString(),
                            description = reader["Description"]?.ToString(),
                            difficulty = reader["Difficulty"].ToString(),
                            languageName = reader["Language"].ToString(),
                            createdBy = Convert.ToInt32(reader["CreatedBy"]),
                            isApproved = reader["IsApproved"] == DBNull.Value
                                ? (bool?)null
                                : Convert.ToBoolean(reader["IsApproved"]),
                            lessonCards = new List<LessonCardDto>(),
                            languageId = Convert.ToInt32(reader["LanguageId"]),
                        };
                    }
                }

                using (SqlCommand cardQuery = new SqlCommand(@"
                    SELECT
                        LessonCardId,
                        CardType,
                        Content,
                        Answer,
                        Caption,
                        FilePath,
                        OrderIndex
                    FROM LessonCards
                    WHERE LessonId = @lessonId
                    ORDER BY OrderIndex ASC
                ", connection))
                {
                    cardQuery.Parameters.AddWithValue("@lessonId", lessonId);

                    using (SqlDataReader cardReader = cardQuery.ExecuteReader())
                    {
                        while (cardReader.Read())
                        {
                            lesson.lessonCards.Add(new LessonCardDto
                            {
                                index = Convert.ToInt32(cardReader["OrderIndex"]),
                                type = cardReader["CardType"].ToString(),
                                content = cardReader["Content"]?.ToString(),
                                answer = cardReader["Answer"]?.ToString(),
                                caption = cardReader["Caption"]?.ToString(),
                                filePath = cardReader["FilePath"]?.ToString()
                            }
                            );
                        }
                    }
                }
            }

            JavaScriptSerializer serializer = new JavaScriptSerializer();
            LessonJson.Value = serializer.Serialize(lesson);
        }
    }
}