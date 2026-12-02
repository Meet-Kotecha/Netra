using System;
using System.Collections.Generic;
using System.Linq;
using Dapper;
using Netra.DAL.Models;

namespace Netra.DAL.Repositories
{
    public class UserRepository
    {
        public User GetByEmailOrName(string identifier)
        {
            const string sql = @"
                SELECT TOP 1 u.*, r.RoleName
                FROM dbo.Users u
                INNER JOIN dbo.Roles r ON u.RoleID = r.RoleID
                WHERE u.Email = @Identifier OR u.FullName = @Identifier";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.QueryFirstOrDefault<User>(sql, new { Identifier = identifier });
            }
        }

        public User GetById(int userId)
        {
            const string sql = @"
                SELECT u.*, r.RoleName
                FROM dbo.Users u
                INNER JOIN dbo.Roles r ON u.RoleID = r.RoleID
                WHERE u.UserID = @UserID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.QueryFirstOrDefault<User>(sql, new { UserID = userId });
            }
        }

        public List<User> GetAllUsers()
        {
            const string sql = @"
                SELECT u.*, r.RoleName
                FROM dbo.Users u
                INNER JOIN dbo.Roles r ON u.RoleID = r.RoleID
                ORDER BY u.CreatedAt DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<User>(sql).ToList();
            }
        }

        public List<Role> GetAllRoles()
        {
            const string sql = "SELECT * FROM dbo.Roles ORDER BY RoleID";
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<Role>(sql).ToList();
            }
        }

        public int CreateUser(User user)
        {
            const string sql = @"
                INSERT INTO dbo.Users (FullName, Email, PasswordHash, RoleID, Department, ProfilePicturePath, IsActive, TwoFactorEnabled, TwoFactorMethod, LastPasswordChangeDate, CreatedAt)
                VALUES (@FullName, @Email, @PasswordHash, @RoleID, @Department, @ProfilePicturePath, @IsActive, @TwoFactorEnabled, @TwoFactorMethod, GETDATE(), GETDATE());
                SELECT CAST(SCOPE_IDENTITY() AS INT);";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                int newId = conn.ExecuteScalar<int>(sql, new
                {
                    user.FullName,
                    user.Email,
                    user.PasswordHash,
                    user.RoleID,
                    Department = string.IsNullOrWhiteSpace(user.Department) ? "Crime Intelligence Unit" : user.Department,
                    ProfilePicturePath = string.IsNullOrWhiteSpace(user.ProfilePicturePath) ? "Images/Digvijay.jpeg" : user.ProfilePicturePath,
                    user.IsActive,
                    user.TwoFactorEnabled,
                    TwoFactorMethod = string.IsNullOrWhiteSpace(user.TwoFactorMethod) ? "Authenticator App" : user.TwoFactorMethod
                });

                conn.Execute("IF NOT EXISTS (SELECT 1 FROM dbo.UserPreferences WHERE UserID = @Id) INSERT INTO dbo.UserPreferences (UserID) VALUES (@Id);", new { Id = newId });
                conn.Execute("IF NOT EXISTS (SELECT 1 FROM dbo.NotificationPreferences WHERE UserID = @Id) INSERT INTO dbo.NotificationPreferences (UserID) VALUES (@Id);", new { Id = newId });
                return newId;
            }
        }

        public void UpdateUserProfile(int userId, string fullName, string email, string department, string profilePicturePath = null)
        {
            const string sql = @"
                UPDATE dbo.Users
                SET FullName = @FullName,
                    Email = @Email,
                    Department = COALESCE(@Department, Department),
                    ProfilePicturePath = COALESCE(@ProfilePicturePath, ProfilePicturePath)
                WHERE UserID = @UserID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new { UserID = userId, FullName = fullName, Email = email, Department = department, ProfilePicturePath = profilePicturePath });
            }
        }

        public void UpdateUserAdmin(int userId, string fullName, string email, int roleId, string department, bool isActive)
        {
            const string sql = @"
                UPDATE dbo.Users
                SET FullName = @FullName,
                    Email = @Email,
                    RoleID = @RoleID,
                    Department = @Department,
                    IsActive = @IsActive
                WHERE UserID = @UserID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new { UserID = userId, FullName = fullName, Email = email, RoleID = roleId, Department = department, IsActive = isActive });
            }
        }

        public void SetUserActiveStatus(int userId, bool isActive)
        {
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute("UPDATE dbo.Users SET IsActive = @IsActive WHERE UserID = @UserID", new { UserID = userId, IsActive = isActive });
                if (!isActive)
                {
                    conn.Execute("UPDATE dbo.UserSessions SET IsActive = 0, IsCurrentSession = 0 WHERE UserID = @UserID", new { UserID = userId });
                }
            }
        }

        public void UpdatePasswordHash(int userId, string newPasswordHash)
        {
            const string sql = @"
                UPDATE dbo.Users
                SET PasswordHash = @PasswordHash,
                    LastPasswordChangeDate = GETDATE(),
                    ResetToken = NULL,
                    ResetTokenExpiry = NULL
                WHERE UserID = @UserID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new { UserID = userId, PasswordHash = newPasswordHash });
            }
        }

        public void UpdateTwoFactorSettings(int userId, bool enabled, string method)
        {
            const string sql = @"
                UPDATE dbo.Users
                SET TwoFactorEnabled = @Enabled,
                    TwoFactorMethod = @Method
                WHERE UserID = @UserID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new { UserID = userId, Enabled = enabled, Method = method ?? "Authenticator App" });
            }
        }

        public void SavePasswordResetToken(int userId, string token, DateTime expiryUtc)
        {
            const string sql = @"
                UPDATE dbo.Users
                SET ResetToken = @Token,
                    ResetTokenExpiry = @Expiry
                WHERE UserID = @UserID";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new { UserID = userId, Token = token, Expiry = expiryUtc });
            }
        }

        public User GetByResetToken(string email, string token)
        {
            const string sql = @"
                SELECT TOP 1 u.*, r.RoleName
                FROM dbo.Users u
                INNER JOIN dbo.Roles r ON u.RoleID = r.RoleID
                WHERE u.Email = @Email
                  AND u.ResetToken = @Token
                  AND u.ResetTokenExpiry > GETUTCDATE()";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.QueryFirstOrDefault<User>(sql, new { Email = email, Token = token });
            }
        }

        public int CreateSession(int userId, string deviceName, string location, string ipAddress)
        {
            const string sql = @"
                UPDATE dbo.UserSessions SET IsCurrentSession = 0 WHERE UserID = @UserID;
                INSERT INTO dbo.UserSessions (UserID, DeviceName, Location, IPAddress, LastActive, IsCurrentSession, IsActive)
                VALUES (@UserID, @DeviceName, @Location, @IPAddress, GETDATE(), 1, 1);
                SELECT CAST(SCOPE_IDENTITY() AS INT);";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.ExecuteScalar<int>(sql, new
                {
                    UserID = userId,
                    DeviceName = string.IsNullOrWhiteSpace(deviceName) ? "Web Browser" : deviceName,
                    Location = string.IsNullOrWhiteSpace(location) ? "Local Network" : location,
                    IPAddress = string.IsNullOrWhiteSpace(ipAddress) ? "127.0.0.1" : ipAddress
                });
            }
        }

        public bool ValidateAndTouchSession(int sessionId, int userId)
        {
            const string sql = @"
                UPDATE dbo.UserSessions
                SET LastActive = GETDATE()
                WHERE SessionID = @SessionID AND UserID = @UserID AND IsActive = 1
                  AND EXISTS (SELECT 1 FROM dbo.Users WHERE UserID = @UserID AND IsActive = 1);
                SELECT @@ROWCOUNT;";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                int affected = conn.ExecuteScalar<int>(sql, new { SessionID = sessionId, UserID = userId });
                return affected > 0;
            }
        }

        public List<UserSession> GetActiveSessions(int userId)
        {
            const string sql = @"
                SELECT * FROM dbo.UserSessions
                WHERE UserID = @UserID AND IsActive = 1
                ORDER BY IsCurrentSession DESC, LastActive DESC";

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                return conn.Query<UserSession>(sql, new { UserID = userId }).ToList();
            }
        }

        public void RevokeSession(int sessionId, int userId)
        {
            const string sql = "UPDATE dbo.UserSessions SET IsActive = 0, IsCurrentSession = 0 WHERE SessionID = @SessionID AND UserID = @UserID";
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new { SessionID = sessionId, UserID = userId });
            }
        }

        public void RevokeAllOtherSessions(int userId, int currentSessionId)
        {
            const string sql = "UPDATE dbo.UserSessions SET IsActive = 0, IsCurrentSession = 0 WHERE UserID = @UserID AND SessionID <> @CurrentSessionID";
            using (var conn = DbConnectionFactory.CreateOpenConnection())
            {
                conn.Execute(sql, new { UserID = userId, CurrentSessionID = currentSessionId });
            }
        }
    }
}
