using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using Dapper;
using Netra.DAL.Models;

namespace Netra.DAL.Repositories
{
    public class PersonRepository
    {
        public List<Person> GetPersons(string search = null, string riskLevel = null)
        {
            const string sql = @"
                SELECT *
                FROM dbo.Persons
                WHERE (@Search IS NULL OR FullName LIKE @SearchLike OR Alias LIKE @SearchLike OR NationalID LIKE @SearchLike OR LastKnownLocation LIKE @SearchLike)
                  AND (@RiskLevel IS NULL OR RiskLevel = @RiskLevel)
                ORDER BY CreatedAt DESC, PersonID DESC";

            string norm = string.IsNullOrWhiteSpace(search) ? null : search.Trim();
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<Person>(sql, new
                {
                    Search = norm,
                    SearchLike = norm == null ? null : "%" + norm + "%",
                    RiskLevel = string.IsNullOrWhiteSpace(riskLevel) || riskLevel.StartsWith("All", StringComparison.OrdinalIgnoreCase) ? null : riskLevel
                }).ToList();
            }
        }

        public Person GetById(int personId)
        {
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.QueryFirstOrDefault<Person>("SELECT * FROM dbo.Persons WHERE PersonID = @PersonID", new { PersonID = personId });
            }
        }

        public Person GetFirstPerson()
        {
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.QueryFirstOrDefault<Person>("SELECT TOP 1 * FROM dbo.Persons ORDER BY PersonID");
            }
        }

        public int CreatePerson(Person person, IDbConnection existingConn = null, IDbTransaction tx = null)
        {
            const string sql = @"
                INSERT INTO dbo.Persons (FullName, Alias, NationalID, Gender, DateOfBirth, RiskLevel, PhotoPath, LastKnownLocation, Notes, CreatedAt)
                VALUES (@FullName, @Alias, @NationalID, @Gender, @DateOfBirth, @RiskLevel, @PhotoPath, @LastKnownLocation, @Notes, GETDATE());
                SELECT CAST(SCOPE_IDENTITY() AS INT);";

            var parameters = new
            {
                person.FullName,
                person.Alias,
                person.NationalID,
                person.Gender,
                person.DateOfBirth,
                RiskLevel = string.IsNullOrWhiteSpace(person.RiskLevel) ? "Medium" : person.RiskLevel,
                PhotoPath = string.IsNullOrWhiteSpace(person.PhotoPath) ? "Images/Keval.jpeg" : person.PhotoPath,
                person.LastKnownLocation,
                person.Notes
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

        public void UpdatePerson(Person person)
        {
            const string sql = @"
                UPDATE dbo.Persons
                SET FullName = @FullName,
                    Alias = @Alias,
                    NationalID = @NationalID,
                    Gender = @Gender,
                    DateOfBirth = @DateOfBirth,
                    RiskLevel = @RiskLevel,
                    PhotoPath = COALESCE(@PhotoPath, PhotoPath),
                    LastKnownLocation = @LastKnownLocation,
                    Notes = @Notes
                WHERE PersonID = @PersonID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, person);
            }
        }

        public void LinkPersonToCase(int caseId, int personId, string roleInCase)
        {
            const string sql = @"
                IF NOT EXISTS (SELECT 1 FROM dbo.CasePersons WHERE CaseID = @CaseID AND PersonID = @PersonID)
                INSERT INTO dbo.CasePersons (CaseID, PersonID, RoleInCase, AddedAt)
                VALUES (@CaseID, @PersonID, @RoleInCase, GETDATE());";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new { CaseID = caseId, PersonID = personId, RoleInCase = string.IsNullOrWhiteSpace(roleInCase) ? "Suspect" : roleInCase });
            }
        }

        public List<CasePerson> GetCasesForPerson(int personId)
        {
            const string sql = @"
                SELECT cp.*, c.CaseNumber, c.Title AS CaseTitle, c.Severity AS CaseSeverity, p.FullName AS PersonName
                FROM dbo.CasePersons cp
                INNER JOIN dbo.CrimeCases c ON cp.CaseID = c.CaseID
                INNER JOIN dbo.Persons p ON cp.PersonID = p.PersonID
                WHERE cp.PersonID = @PersonID
                ORDER BY cp.AddedAt DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<CasePerson>(sql, new { PersonID = personId }).ToList();
            }
        }

        public List<CasePerson> GetPersonsForCase(int caseId)
        {
            const string sql = @"
                SELECT cp.*, c.CaseNumber, c.Title AS CaseTitle, c.Severity AS CaseSeverity, p.FullName AS PersonName
                FROM dbo.CasePersons cp
                INNER JOIN dbo.CrimeCases c ON cp.CaseID = c.CaseID
                INNER JOIN dbo.Persons p ON cp.PersonID = p.PersonID
                WHERE cp.CaseID = @CaseID
                ORDER BY cp.AddedAt DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<CasePerson>(sql, new { CaseID = caseId }).ToList();
            }
        }

        public List<CasePerson> GetAllCasePersonLinks()
        {
            const string sql = @"
                SELECT cp.*, c.CaseNumber, c.Title AS CaseTitle, c.Severity AS CaseSeverity, p.FullName AS PersonName
                FROM dbo.CasePersons cp
                INNER JOIN dbo.CrimeCases c ON cp.CaseID = c.CaseID
                INNER JOIN dbo.Persons p ON cp.PersonID = p.PersonID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<CasePerson>(sql).ToList();
            }
        }

        public List<PersonRelationship> GetRelationshipsForPerson(int personId)
        {
            const string sql = @"
                SELECT r.*, p1.FullName AS Person1Name, p2.FullName AS Person2Name
                FROM dbo.PersonRelationships r
                INNER JOIN dbo.Persons p1 ON r.Person1ID = p1.PersonID
                INNER JOIN dbo.Persons p2 ON r.Person2ID = p2.PersonID
                WHERE r.Person1ID = @PersonID OR r.Person2ID = @PersonID
                ORDER BY r.StrengthScore DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<PersonRelationship>(sql, new { PersonID = personId }).ToList();
            }
        }

        public List<PersonRelationship> GetAllRelationships()
        {
            const string sql = @"
                SELECT r.*, p1.FullName AS Person1Name, p2.FullName AS Person2Name
                FROM dbo.PersonRelationships r
                INNER JOIN dbo.Persons p1 ON r.Person1ID = p1.PersonID
                INNER JOIN dbo.Persons p2 ON r.Person2ID = p2.PersonID
                ORDER BY r.RelationshipID DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<PersonRelationship>(sql).ToList();
            }
        }

        public int AddRelationship(int person1Id, int person2Id, string relationshipType, decimal strengthScore, string notes)
        {
            const string sql = @"
                INSERT INTO dbo.PersonRelationships (Person1ID, Person2ID, RelationshipType, StrengthScore, Notes, CreatedAt)
                VALUES (@Person1ID, @Person2ID, @RelationshipType, @StrengthScore, @Notes, GETDATE());
                SELECT CAST(SCOPE_IDENTITY() AS INT);";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.ExecuteScalar<int>(sql, new
                {
                    Person1ID = person1Id,
                    Person2ID = person2Id,
                    RelationshipType = string.IsNullOrWhiteSpace(relationshipType) ? "Associate" : relationshipType,
                    StrengthScore = strengthScore,
                    Notes = notes
                });
            }
        }
    }
}
