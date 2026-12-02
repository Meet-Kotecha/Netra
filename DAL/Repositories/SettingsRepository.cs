using System.Collections.Generic;
using System.Linq;
using Dapper;
using Netra.DAL.Models;

namespace Netra.DAL.Repositories
{
    public class SettingsRepository
    {
        public NotificationPreference GetNotificationPreferences(int userId)
        {
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                var pref = conn.QueryFirstOrDefault<NotificationPreference>(
                    "SELECT * FROM dbo.NotificationPreferences WHERE UserID = @UserID",
                    new { UserID = userId });

                if (pref == null)
                {
                    conn.Execute("INSERT INTO dbo.NotificationPreferences (UserID) VALUES (@UserID)", new { UserID = userId });
                    pref = conn.QueryFirstOrDefault<NotificationPreference>(
                        "SELECT * FROM dbo.NotificationPreferences WHERE UserID = @UserID",
                        new { UserID = userId });
                }

                return pref;
            }
        }

        public void SaveNotificationPreferences(NotificationPreference pref)
        {
            const string sql = @"
                IF EXISTS (SELECT 1 FROM dbo.NotificationPreferences WHERE UserID = @UserID)
                BEGIN
                    UPDATE dbo.NotificationPreferences
                    SET HighRiskAreaAlerts = @HighRiskAreaAlerts,
                        UnusualActivityAlerts = @UnusualActivityAlerts,
                        PatternDetectedAlerts = @PatternDetectedAlerts,
                        CaseAssignedAlerts = @CaseAssignedAlerts,
                        InAppChannel = @InAppChannel,
                        EmailChannel = @EmailChannel,
                        DesktopChannel = @DesktopChannel,
                        EmailFrequency = @EmailFrequency
                    WHERE UserID = @UserID;
                END
                ELSE
                BEGIN
                    INSERT INTO dbo.NotificationPreferences
                        (UserID, HighRiskAreaAlerts, UnusualActivityAlerts, PatternDetectedAlerts, CaseAssignedAlerts, InAppChannel, EmailChannel, DesktopChannel, EmailFrequency)
                    VALUES
                        (@UserID, @HighRiskAreaAlerts, @UnusualActivityAlerts, @PatternDetectedAlerts, @CaseAssignedAlerts, @InAppChannel, @EmailChannel, @DesktopChannel, @EmailFrequency);
                END";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, pref);
            }
        }

        public UserPreference GetUserPreferences(int userId)
        {
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                var pref = conn.QueryFirstOrDefault<UserPreference>(
                    "SELECT * FROM dbo.UserPreferences WHERE UserID = @UserID",
                    new { UserID = userId });

                if (pref == null)
                {
                    conn.Execute("INSERT INTO dbo.UserPreferences (UserID) VALUES (@UserID)", new { UserID = userId });
                    pref = conn.QueryFirstOrDefault<UserPreference>(
                        "SELECT * FROM dbo.UserPreferences WHERE UserID = @UserID",
                        new { UserID = userId });
                }

                return pref;
            }
        }

        public void SaveAppearancePreferences(int userId, string appTheme, string accentColor, string displayDensity, bool keepSidebarExpanded, bool showStatusBadges, bool showTimestamps)
        {
            GetUserPreferences(userId);
            const string sql = @"
                UPDATE dbo.UserPreferences
                SET AppTheme = @AppTheme,
                    AccentColor = @AccentColor,
                    DisplayDensity = @DisplayDensity,
                    KeepSidebarExpanded = @KeepSidebarExpanded,
                    ShowStatusBadges = @ShowStatusBadges,
                    ShowTimestamps = @ShowTimestamps
                WHERE UserID = @UserID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new
                {
                    UserID = userId,
                    AppTheme = appTheme ?? "dark",
                    AccentColor = accentColor ?? "#00d2ff",
                    DisplayDensity = displayDensity ?? "compact",
                    KeepSidebarExpanded = keepSidebarExpanded,
                    ShowStatusBadges = showStatusBadges,
                    ShowTimestamps = showTimestamps
                });
            }
        }

        public void SaveSystemPreferences(int userId, string defaultDistrict, string defaultDateRange, string defaultCrimeType, string defaultSeverity, string language, string timeZone, string dateFormat, string timeFormat)
        {
            GetUserPreferences(userId);
            const string sql = @"
                UPDATE dbo.UserPreferences
                SET DefaultDistrict = @DefaultDistrict,
                    DefaultDateRange = @DefaultDateRange,
                    DefaultCrimeType = @DefaultCrimeType,
                    DefaultSeverity = @DefaultSeverity,
                    Language = @Language,
                    TimeZone = @TimeZone,
                    DateFormat = @DateFormat,
                    TimeFormat = @TimeFormat
                WHERE UserID = @UserID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new
                {
                    UserID = userId,
                    DefaultDistrict = defaultDistrict ?? "Bengaluru Urban",
                    DefaultDateRange = defaultDateRange ?? "Last 30 Days",
                    DefaultCrimeType = defaultCrimeType ?? "All Crime Types",
                    DefaultSeverity = defaultSeverity ?? "All Severities",
                    Language = language ?? "English",
                    TimeZone = timeZone ?? "IST (UTC+05:30)",
                    DateFormat = dateFormat ?? "DD/MM/YYYY",
                    TimeFormat = timeFormat ?? "24-hour"
                });
            }
        }

        public int LogBulkImport(DAL.Models.BulkDataImport importRecord)
        {
            const string sql = @"
                INSERT INTO dbo.BulkDataImports (FileName, FileType, TotalRecords, SuccessfulRecords, FailedRecords, Status, UploadedBy, UploadedAt)
                VALUES (@FileName, @FileType, @TotalRecords, @SuccessfulRecords, @FailedRecords, @Status, @UploadedBy, GETDATE());
                SELECT CAST(SCOPE_IDENTITY() AS INT);";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.ExecuteScalar<int>(sql, importRecord);
            }
        }

        public List<DAL.Models.BulkDataImport> GetBulkImportHistory()
        {
            const string sql = @"
                SELECT b.*, u.FullName AS UploadedByName
                FROM dbo.BulkDataImports b
                LEFT JOIN dbo.Users u ON b.UploadedBy = u.UserID
                ORDER BY b.UploadedAt DESC, b.ImportID DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<DAL.Models.BulkDataImport>(sql).ToList();
            }
        }
    }
}
