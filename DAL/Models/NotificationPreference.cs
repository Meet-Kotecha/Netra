namespace Netra.DAL.Models
{
    public class NotificationPreference
    {
        public int PreferenceID { get; set; }
        public int UserID { get; set; }
        public bool HighRiskAreaAlerts { get; set; }
        public bool UnusualActivityAlerts { get; set; }
        public bool PatternDetectedAlerts { get; set; }
        public bool CaseAssignedAlerts { get; set; }
        public bool InAppChannel { get; set; }
        public bool EmailChannel { get; set; }
        public bool DesktopChannel { get; set; }
        public string EmailFrequency { get; set; }
    }
}
