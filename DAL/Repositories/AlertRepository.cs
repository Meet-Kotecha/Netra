using System;
using System.Collections.Generic;
using System.Linq;
using Dapper;
using Netra.DAL.Models;

namespace Netra.DAL.Repositories
{
    public class AlertRepository
    {
        public List<Alert> GetAlerts(string severity = null, bool? unreadOnly = null)
        {
            const string sql = @"
                SELECT *
                FROM dbo.Alerts
                WHERE (@Severity IS NULL OR Severity = @Severity)
                  AND (@UnreadOnly IS NULL OR IsRead = CASE WHEN @UnreadOnly = 1 THEN 0 ELSE IsRead END)
                ORDER BY IsRead ASC, CreatedAt DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<Alert>(sql, new
                {
                    Severity = string.IsNullOrWhiteSpace(severity) || severity.StartsWith("All", StringComparison.OrdinalIgnoreCase) ? null : severity,
                    UnreadOnly = unreadOnly
                }).ToList();
            }
        }

        public int GetUnreadCount()
        {
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.ExecuteScalar<int>("SELECT COUNT(*) FROM dbo.Alerts WHERE IsRead = 0");
            }
        }

        public void MarkAsRead(int alertId)
        {
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute("UPDATE dbo.Alerts SET IsRead = 1 WHERE AlertID = @AlertID", new { AlertID = alertId });
            }
        }

        public void MarkAllAsRead()
        {
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute("UPDATE dbo.Alerts SET IsRead = 1 WHERE IsRead = 0");
            }
        }

        public int CreateAlert(string title, string message, string sector, string severity)
        {
            const string sql = @"
                INSERT INTO dbo.Alerts (Title, Message, Sector, Severity, IsRead, CreatedAt)
                VALUES (@Title, @Message, @Sector, @Severity, 0, GETDATE());
                SELECT CAST(SCOPE_IDENTITY() AS INT);";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.ExecuteScalar<int>(sql, new
                {
                    Title = title,
                    Message = message,
                    Sector = string.IsNullOrWhiteSpace(sector) ? "Central Command" : sector,
                    Severity = string.IsNullOrWhiteSpace(severity) ? "Medium" : severity
                });
            }
        }
    }
}
