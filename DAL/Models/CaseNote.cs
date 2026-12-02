using System;

namespace Netra.DAL.Models
{
    public class CaseNote
    {
        public int NoteID { get; set; }
        public int CaseID { get; set; }
        public int UserID { get; set; }
        public string AuthorName { get; set; }
        public string NoteText { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
