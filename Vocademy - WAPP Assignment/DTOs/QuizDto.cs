using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using static Vocademy___WAPP_Assignment.Pages.Quizzes.Create;

namespace Vocademy___WAPP_Assignment.DTOs
{
    public class QuizDto
    {
        public int quizId { get; set; }
        public string title { get; set; }
        public string description { get; set; }
        public string difficulty { get; set; }
        public int languageId { get; set; }
        public string languageName { get; set; }
        public int createdBy { get; set; }
        public bool? isApproved { get; set; }
        public List<QuestionDto> questions { get; set; }
    }
}