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
    public partial class Create : System.Web.UI.Page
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
                    // File inputs are named fileImg_{index} or fileAud_{index}
                    var prefix = card.type == "image" ? "fileImg_" : "fileAud_";

                    var postedFile = Request.Files[prefix + card.index];

                    if (postedFile == null)
                    {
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

                        // Full physical path
                        var savePath = Path.Combine(targetFolder, fileName);

                        // Save file
                        postedFile.SaveAs(savePath);

                        // Save relative path to DB
                        card.filePath = virtualFolder + fileName;
                    }
                }
            }

            try
            {
                using (var connection = new SqlConnection(DATABASE_KEY))
                {
                    connection.Open();

                    int lessonId;

                    System.Diagnostics.Debug.WriteLine(basePath);

                    using (var insertLessonCommand = new SqlCommand(@"
                        INSERT INTO Lessons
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
                        insertLessonCommand.Parameters.AddWithValue("@title", title);
                        insertLessonCommand.Parameters.AddWithValue("@desc", (object)description ?? DBNull.Value);
                        insertLessonCommand.Parameters.AddWithValue("@createdBy", currentUserId);
                        insertLessonCommand.Parameters.AddWithValue("@languageId", languageId);
                        insertLessonCommand.Parameters.AddWithValue("@difficulty", DifficultyInput.SelectedValue);
                        lessonId = Convert.ToInt32(insertLessonCommand.ExecuteScalar());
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
                            insertCardCommand.Parameters.AddWithValue("@lessonId",lessonId);
                            insertCardCommand.Parameters.AddWithValue("@type",card.type);
                            insertCardCommand.Parameters.AddWithValue("@content",(object)card.content ?? DBNull.Value);
                            insertCardCommand.Parameters.AddWithValue("@answer",(object)card.answer ?? DBNull.Value);
                            insertCardCommand.Parameters.AddWithValue("@caption",(object)card.caption ?? DBNull.Value);
                            insertCardCommand.Parameters.AddWithValue("@filePath",(object)card.filePath ?? DBNull.Value);
                            insertCardCommand.Parameters.AddWithValue("@orderIndex",card.index);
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
    }
}