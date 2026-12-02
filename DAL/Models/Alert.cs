using System;

namespace Netra.DAL.Models
{
    public class Alert
    {
        public int AlertID { get; set; }
        public string Title { get; set; }
        public string Message { get; set; }
        public string Sector { get; set; }
        public string Severity { get; set; }
        public bool IsRead { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
