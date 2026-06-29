using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Vocademy___WAPP_Assignment.DTOs
{
    public class LessonDoDto
    {
        public int lessonId { get; set; }
        public string title { get; set; }
        public string description { get; set; }
        public string difficulty { get; set; }
        public string languageName { get; set; }
        public List<LessonCardDoDto> cards { get; set; }
    }
    public class LessonCardDoDto
    {
        public int lessonCardId { get; set; }
        public string cardType { get; set; }
        public string title { get; set; }
        public string content { get; set; }
        public string answer { get; set; }
        public string caption { get; set; }
        public string filePath { get; set; }
        public int orderIndex { get; set; }
    }
}