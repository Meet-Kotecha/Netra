using System;
using System.Collections.Generic;
using System.Linq;
using Dapper;
using Netra.DAL.Models;

namespace Netra.DAL.Repositories
{
    public class AuditRepository
    {
        public void InsertLog(int? userId, string action, string module, string ipAddress, string details)
        {
            const string sql = @"
                INSERT INTO dbo.AuditLogs (UserID, Action, Module, IPAddress, Details, Timestamp)
                VALUES (@UserID, @Action, @Module, @IPAddress, @Details, GETDATE())";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new
                {
                    UserID = userId,
                    Action = action ?? "EVENT",
                    Module = module ?? "System",
                    IPAddress = ipAddress ?? "127.0.0.1",
                    Details = details
                });
            }
        }

        public List<AuditLog> GetLogs(out int totalCount, string search = null, string module = null, string action = null, DateTime? fromDate = null, DateTime? toDate = null, int page = 1, int pageSize = 50)
        {
            string normSearch = string.IsNullOrWhiteSpace(search) ? null : search.Trim();
            string normModule = string.IsNullOrWhiteSpace(module) || module.StartsWith("All", StringComparison.OrdinalIgnoreCase) ? null : module;
            string normAction = string.IsNullOrWhiteSpace(action) || action.StartsWith("All", StringComparison.OrdinalIgnoreCase) ? null : action;

            const string whereClause = @"
                WHERE (@Search IS NULL OR l.Action LIKE @SearchLike OR l.Module LIKE @SearchLike OR l.Details LIKE @SearchLike OR l.IPAddress LIKE @SearchLike OR u.FullName LIKE @SearchLike)
                  AND (@Module IS NULL OR l.Module = @Module)
                  AND (@Action IS NULL OR l.Action = @Action)
                  AND (@FromDate IS NULL OR l.Timestamp >= @FromDate)
                  AND (@ToDate IS NULL OR l.Timestamp <= @ToDate)";

            string countSql = "SELECT COUNT(*) FROM dbo.AuditLogs l LEFT JOIN dbo.Users u ON l.UserID = u.UserID " + whereClause;
            string pageSql = @"
                SELECT l.*, COALESCE(u.FullName, 'System') AS UserName
                FROM dbo.AuditLogs l
                LEFT JOIN dbo.Users u ON l.UserID = u.UserID
                " + whereClause + @"
                ORDER BY l.Timestamp DESC, l.LogID DESC
                OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY";

            int safePage = Math.Max(1, page);
            int safeSize = Math.Max(1, pageSize);

            var parameters = new
            {
                Search = normSearch,
                SearchLike = normSearch == null ? null : "%" + normSearch + "%",
                Module = normModule,
                Action = normAction,
                FromDate = fromDate,
                ToDate = toDate,
                Offset = (safePage - 1) * safeSize,
                PageSize = safeSize
            };

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                totalCount = conn.ExecuteScalar<int>(countSql, parameters);
                return conn.Query<AuditLog>(pageSql, parameters).ToList();
            }
        }
    }
}
