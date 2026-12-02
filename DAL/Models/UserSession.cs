using System;

namespace Netra.DAL.Models
{
    public class UserSession
    {
        public int SessionID { get; set; }
        public int UserID { get; set; }
        public string DeviceName { get; set; }
        public string Location { get; set; }
        public string IPAddress { get; set; }
        public DateTime LastActive { get; set; }
        public bool IsCurrentSession { get; set; }
        public bool IsActive { get; set; }
    }
}
