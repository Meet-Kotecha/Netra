using System;

namespace Netra.DAL.Models
{
    public class AuditLog
    {
        public int LogID { get; set; }
        public int? UserID { get; set; }
        public string UserName { get; set; }
        public string Action { get; set; }
        public string Module { get; set; }
        public string IPAddress { get; set; }
        public string Details { get; set; }
        public DateTime Timestamp { get; set; }
    }
}
