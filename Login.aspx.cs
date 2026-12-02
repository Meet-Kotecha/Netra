using System;
using System.Linq;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session != null && Session["UserId"] != null)
            {
                Response.Redirect("~/Default.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        protected void btnSignIn_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string identifier = txtUsername.Text.Trim();
            string password = txtPassword.Text;

            var userRepo = new UserRepository();
            var user = userRepo.GetByEmailOrName(identifier);

            if (user == null || !user.IsActive)
            {
                AuditService.Log(user?.UserID, "LOGIN_FAILED", "Auth", $"Failed login attempt for '{identifier}' (inactive or not found).", Request);
                lblLoginError.Text = "Access Denied: Invalid credentials or inactive account.";
                return;
            }

            if (!PasswordHasher.VerifyPassword(password, user.PasswordHash, out bool needsUpgrade))
            {
                AuditService.Log(user.UserID, "LOGIN_FAILED", "Auth", $"Invalid password entered for '{user.Email}'.", Request);
                lblLoginError.Text = "Access Denied: Invalid credentials.";
                return;
            }

            if (needsUpgrade)
            {
                string upgradedHash = PasswordHasher.HashPassword(password);
                userRepo.UpdatePasswordHash(user.UserID, upgradedHash);
                AuditService.Log(user.UserID, "PASSWORD_HASH_UPGRADED", "Auth", "Upgraded legacy SHA-256 password hash to PBKDF2-SHA256.", Request);
            }

            string browserInfo = Request.Browser != null ? $"{Request.Browser.Browser} on {Request.Browser.Platform}" : "Web Browser";
            string clientIp = AuditService.GetClientIp(Request);
            int sessionId = userRepo.CreateSession(user.UserID, browserInfo, "Local Network", clientIp);

            string initials = string.Join("", (user.FullName ?? "U")
                .Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)
                .Select(p => char.ToUpperInvariant(p[0])));
            if (initials.Length > 2) initials = initials.Substring(0, 2);
            if (string.IsNullOrEmpty(initials)) initials = "U";

            Session["UserId"] = user.UserID;
            Session["SessionId"] = sessionId;
            Session["UserName"] = user.FullName;
            Session["UserEmail"] = user.Email;
            Session["UserInitials"] = initials;
            Session["Role"] = user.RoleName;

            AuditService.Log(user.UserID, "USER_LOGIN", "Auth", $"Authenticated session #{sessionId} established for {user.Email} ({user.RoleName}).", Request);

            Response.Redirect("~/Default.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}