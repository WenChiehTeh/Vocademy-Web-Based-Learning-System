using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Vocademy___WAPP_Assignment.DTOs
{
    public class LessonCardDto
    {
        public int index { get; set; }
        public string type { get; set; }
        public string content { get; set; }
        public string answer { get; set; }
        public string caption { get; set; }
        public string filePath { get; set; }
    }
}