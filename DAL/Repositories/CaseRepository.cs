using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using Dapper;
using Netra.DAL.Models;

namespace Netra.DAL.Repositories
{
    public class CaseRepository
    {
        public List<CaseStatus> GetStatuses()
        {
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<CaseStatus>("SELECT * FROM dbo.CaseStatuses ORDER BY StatusID").ToList();
            }
        }

        public List<CrimeCase> GetCases(string search = null, string crimeType = null, string severity = null, int? statusId = null, string district = null, DateTime? fromDate = null, DateTime? toDate = null)
        {
            const string sql = @"
                SELECT c.*, s.StatusName, u.FullName AS AssignedOfficerName
                FROM dbo.CrimeCases c
                INNER JOIN dbo.CaseStatuses s ON c.StatusID = s.StatusID
                LEFT JOIN dbo.Users u ON c.AssignedOfficerID = u.UserID
                WHERE (@Search IS NULL OR c.CaseNumber LIKE @SearchLike OR c.Title LIKE @SearchLike OR c.Description LIKE @SearchLike OR c.LocationSector LIKE @SearchLike)
                  AND (@CrimeType IS NULL OR c.CrimeType = @CrimeType)
                  AND (@Severity IS NULL OR c.Severity = @Severity)
                  AND (@StatusID IS NULL OR c.StatusID = @StatusID)
                  AND (@District IS NULL OR c.District = @District)
                  AND (@FromDate IS NULL OR c.IncidentDate >= @FromDate)
                  AND (@ToDate IS NULL OR c.IncidentDate <= @ToDate)
                ORDER BY c.IncidentDate DESC, c.CaseID DESC";

            string normSearch = string.IsNullOrWhiteSpace(search) ? null : search.Trim();
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<CrimeCase>(sql, new
                {
                    Search = normSearch,
                    SearchLike = normSearch == null ? null : "%" + normSearch + "%",
                    CrimeType = string.IsNullOrWhiteSpace(crimeType) || crimeType.StartsWith("All", StringComparison.OrdinalIgnoreCase) ? null : crimeType,
                    Severity = string.IsNullOrWhiteSpace(severity) || severity.StartsWith("All", StringComparison.OrdinalIgnoreCase) ? null : severity,
                    StatusID = statusId,
                    District = string.IsNullOrWhiteSpace(district) || district.StartsWith("All", StringComparison.OrdinalIgnoreCase) ? null : district,
                    FromDate = fromDate,
                    ToDate = toDate
                }).ToList();
            }
        }

        public CrimeCase GetById(int caseId)
        {
            const string sql = @"
                SELECT c.*, s.StatusName, u.FullName AS AssignedOfficerName
                FROM dbo.CrimeCases c
                INNER JOIN dbo.CaseStatuses s ON c.StatusID = s.StatusID
                LEFT JOIN dbo.Users u ON c.AssignedOfficerID = u.UserID
                WHERE c.CaseID = @CaseID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.QueryFirstOrDefault<CrimeCase>(sql, new { CaseID = caseId });
            }
        }

        public CrimeCase GetByCaseNumber(string caseNumber)
        {
            const string sql = @"
                SELECT c.*, s.StatusName, u.FullName AS AssignedOfficerName
                FROM dbo.CrimeCases c
                INNER JOIN dbo.CaseStatuses s ON c.StatusID = s.StatusID
                LEFT JOIN dbo.Users u ON c.AssignedOfficerID = u.UserID
                WHERE c.CaseNumber = @CaseNumber";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.QueryFirstOrDefault<CrimeCase>(sql, new { CaseNumber = caseNumber });
            }
        }

        public int CreateCase(CrimeCase crimeCase, IDbConnection existingConn = null, IDbTransaction tx = null)
        {
            const string sql = @"
                INSERT INTO dbo.CrimeCases
                    (CaseNumber, Title, Description, CrimeType, Severity, StatusID, District, LocationSector, Latitude, Longitude, IncidentDate, AssignedOfficerID, CreatedAt, UpdatedAt)
                VALUES
                    (@CaseNumber, @Title, @Description, @CrimeType, @Severity, @StatusID, @District, @LocationSector, @Latitude, @Longitude, @IncidentDate, @AssignedOfficerID, GETDATE(), GETDATE());
                SELECT CAST(SCOPE_IDENTITY() AS INT);";

            var parameters = new
            {
                crimeCase.CaseNumber,
                crimeCase.Title,
                crimeCase.Description,
                crimeCase.CrimeType,
                Severity = string.IsNullOrWhiteSpace(crimeCase.Severity) ? "Medium" : crimeCase.Severity,
                StatusID = crimeCase.StatusID <= 0 ? 1 : crimeCase.StatusID,
                District = string.IsNullOrWhiteSpace(crimeCase.District) ? "Bengaluru Urban" : crimeCase.District,
                crimeCase.LocationSector,
                crimeCase.Latitude,
                crimeCase.Longitude,
                IncidentDate = crimeCase.IncidentDate == default(DateTime) ? DateTime.Now : crimeCase.IncidentDate,
                crimeCase.AssignedOfficerID
            };

            if (existingConn != null)
            {
                return existingConn.ExecuteScalar<int>(sql, parameters, tx);
            }

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.ExecuteScalar<int>(sql, parameters);
            }
        }

        public void UpdateCaseStatus(int caseId, int statusId)
        {
            const string sql = "UPDATE dbo.CrimeCases SET StatusID = @StatusID, UpdatedAt = GETDATE() WHERE CaseID = @CaseID";
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new { CaseID = caseId, StatusID = statusId });
            }
        }

        public void UpdateCase(CrimeCase crimeCase)
        {
            const string sql = @"
                UPDATE dbo.CrimeCases
                SET Title = @Title,
                    Description = @Description,
                    CrimeType = @CrimeType,
                    Severity = @Severity,
                    StatusID = @StatusID,
                    District = @District,
                    LocationSector = @LocationSector,
                    Latitude = @Latitude,
                    Longitude = @Longitude,
                    IncidentDate = @IncidentDate,
                    AssignedOfficerID = @AssignedOfficerID,
                    UpdatedAt = GETDATE()
                WHERE CaseID = @CaseID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, crimeCase);
            }
        }

        public List<CaseNote> GetCaseNotes(int caseId)
        {
            const string sql = @"
                SELECT n.*, u.FullName AS AuthorName
                FROM dbo.CaseNotes n
                INNER JOIN dbo.Users u ON n.UserID = u.UserID
                WHERE n.CaseID = @CaseID
                ORDER BY n.CreatedAt DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<CaseNote>(sql, new { CaseID = caseId }).ToList();
            }
        }

        public int AddCaseNote(int caseId, int userId, string noteText)
        {
            const string sql = @"
                INSERT INTO dbo.CaseNotes (CaseID, UserID, NoteText, CreatedAt)
                VALUES (@CaseID, @UserID, @NoteText, GETDATE());
                SELECT CAST(SCOPE_IDENTITY() AS INT);";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.ExecuteScalar<int>(sql, new { CaseID = caseId, UserID = userId, NoteText = noteText });
            }
        }

        public List<CrimeCase> GetGeocodedCases()
        {
            const string sql = @"
                SELECT c.*, s.StatusName, u.FullName AS AssignedOfficerName
                FROM dbo.CrimeCases c
                INNER JOIN dbo.CaseStatuses s ON c.StatusID = s.StatusID
                LEFT JOIN dbo.Users u ON c.AssignedOfficerID = u.UserID
                ORDER BY c.IncidentDate DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<CrimeCase>(sql).ToList();
            }
        }

        public Dictionary<string, int> GetDashboardKpis()
        {
            const string sql = @"
                SELECT
                    (SELECT COUNT(*) FROM dbo.CrimeCases) AS TotalCases,
                    (SELECT COUNT(*) FROM dbo.CrimeCases c INNER JOIN dbo.CaseStatuses s ON c.StatusID = s.StatusID WHERE s.StatusName <> 'Closed') AS OpenCases,
                    (SELECT COUNT(*) FROM dbo.CrimeCases c INNER JOIN dbo.CaseStatuses s ON c.StatusID = s.StatusID WHERE s.StatusName = 'Closed') AS ClosedCases,
                    (SELECT COUNT(*) FROM dbo.CrimeCases WHERE Severity IN ('Critical', 'High')) AS HighSeverityCases,
                    (SELECT COUNT(*) FROM dbo.Alerts WHERE IsRead = 0) AS ActiveAlerts,
                    (SELECT COUNT(*) FROM dbo.Persons) AS TotalPersons";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                var row = conn.QueryFirst<dynamic>(sql);
                return new Dictionary<string, int>
                {
                    ["TotalCases"] = (int)row.TotalCases,
                    ["OpenCases"] = (int)row.OpenCases,
                    ["ClosedCases"] = (int)row.ClosedCases,
                    ["HighSeverityCases"] = (int)row.HighSeverityCases,
                    ["ActiveAlerts"] = (int)row.ActiveAlerts,
                    ["TotalPersons"] = (int)row.TotalPersons
                };
            }
        }

        public List<KeyValuePair<string, int>> GetCasesByCategory()
        {
            const string sql = @"
                SELECT CrimeType AS [Key], COUNT(*) AS [Value]
                FROM dbo.CrimeCases
                GROUP BY CrimeType
                ORDER BY COUNT(*) DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query(sql)
                    .Select(r => new KeyValuePair<string, int>((string)r.Key, (int)r.Value))
                    .ToList();
            }
        }

        public List<KeyValuePair<string, int>> GetCasesBySeverity()
        {
            const string sql = @"
                SELECT Severity AS [Key], COUNT(*) AS [Value]
                FROM dbo.CrimeCases
                GROUP BY Severity
                ORDER BY COUNT(*) DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query(sql)
                    .Select(r => new KeyValuePair<string, int>((string)r.Key, (int)r.Value))
                    .ToList();
            }
        }

        public List<KeyValuePair<string, int>> GetCasesByDistrict()
        {
            const string sql = @"
                SELECT COALESCE(District, 'Unspecified') AS [Key], COUNT(*) AS [Value]
                FROM dbo.CrimeCases
                GROUP BY COALESCE(District, 'Unspecified')
                ORDER BY COUNT(*) DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query(sql)
                    .Select(r => new KeyValuePair<string, int>((string)r.Key, (int)r.Value))
                    .ToList();
            }
        }

        public List<KeyValuePair<string, int>> GetMonthlyCaseSeries(int months = 6)
        {
            const string sql = @"
                SELECT FORMAT(IncidentDate, 'yyyy-MM') AS [MonthKey], COUNT(*) AS [CountVal]
                FROM dbo.CrimeCases
                WHERE IncidentDate >= DATEADD(MONTH, -@Months, GETDATE())
                GROUP BY FORMAT(IncidentDate, 'yyyy-MM')
                ORDER BY [MonthKey]";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                var raw = conn.Query(sql, new { Months = months })
                    .ToDictionary(r => (string)r.MonthKey, r => (int)r.CountVal);

                var result = new List<KeyValuePair<string, int>>();
                for (int i = months - 1; i >= 0; i--)
                {
                    var dt = DateTime.Now.AddMonths(-i);
                    string key = dt.ToString("yyyy-MM");
                    string label = dt.ToString("MMM yyyy");
                    result.Add(new KeyValuePair<string, int>(label, raw.ContainsKey(key) ? raw[key] : 0));
                }
                return result;
            }
        }
    }
}
