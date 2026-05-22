using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using static Vocademy___WAPP_Assignment.Pages.Quizzes.Create;

namespace Vocademy___WAPP_Assignment.DTOs
{
    public class QuestionDto
    {
        public int index { get; set; }
        public string type { get; set; }
        public string question { get; set; }
        public string caption { get; set; }
        public string filePath { get; set; }
        public List<ChoiceDto> choices { get; set; }
        public int correctIndex { get; set; }
    }
}