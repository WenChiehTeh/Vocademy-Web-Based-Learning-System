using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Vocademy___WAPP_Assignment.DTOs
{
    public class QuizAnswerDto
    {
        public int questionId { get; set; }
        public int choiceId { get; set; }
        public bool isCorrect { get; set; }
    }

    public class QuizDoDto
    {
        public int quizId { get; set; }
        public string title { get; set; }
        public string difficulty { get; set; }
        public string description { get; set; }
        public string languageName { get; set; }
        public List<QuizDoQuestionDto> questions { get; set; }
    }

    public class QuizDoQuestionDto
    {
        public int questionId { get; set; }
        public string type { get; set; }   // text / image / audio
        public string questionText { get; set; }
        public string caption { get; set; }
        public string filePath { get; set; }
        public int orderIndex { get; set; }
        public List<QuizDoChoiceDto> choices { get; set; }
    }

    public class QuizDoChoiceDto
    {
        public int choiceId { get; set; }
        public string text { get; set; }
        public bool isCorrect { get; set; }
        public int orderIndex { get; set; }
    }
}