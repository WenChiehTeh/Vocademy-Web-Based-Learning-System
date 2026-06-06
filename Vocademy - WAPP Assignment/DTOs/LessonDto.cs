using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Vocademy___WAPP_Assignment.DTOs
{
    public class LessonDto
    {
        public int lessonId { get; set; }
        public string title { get; set; }
        public string description { get; set; }
        public string difficulty { get; set; }
        public string languageName { get; set; }
        public int createdBy { get; set; }
        public bool? isApproved { get; set; }
        public List<LessonCardDto> lessonCards
        {
            get;
            set;
        }
        public int languageId { get; set; }
    }
}