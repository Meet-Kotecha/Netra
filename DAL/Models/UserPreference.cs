namespace Netra.DAL.Models
{
    public class UserPreference
    {
        public int UserPrefID { get; set; }
        public int UserID { get; set; }
        public string AppTheme { get; set; }
        public string AccentColor { get; set; }
        public string DisplayDensity { get; set; }
        public bool KeepSidebarExpanded { get; set; }
        public bool ShowStatusBadges { get; set; }
        public bool ShowTimestamps { get; set; }
        public string DefaultDistrict { get; set; }
        public string DefaultDateRange { get; set; }
        public string DefaultCrimeType { get; set; }
        public string DefaultSeverity { get; set; }
        public string Language { get; set; }
        public string TimeZone { get; set; }
        public string DateFormat { get; set; }
        public string TimeFormat { get; set; }
    }
}
