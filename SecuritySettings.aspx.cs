using System;
using System.Web.UI.WebControls;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class SecuritySettings : BaseAuthenticatedPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadSecurityData();
            }
        }

        private void LoadSecurityData()
        {
            var repo = new UserRepository();
            var u = repo.GetById(CurrentUserId);
            if (u != null)
            {
                chkTwoFactor.Checked = u.TwoFactorEnabled;
                if (ddlTwoFactorMethod.Items.FindByValue(u.TwoFactorMethod) != null)
                {
                    ddlTwoFactorMethod.SelectedValue = u.TwoFactorMethod;
                }
            }

            rptSessions.DataSource = repo.GetActiveSessions(CurrentUserId);
            rptSessions.DataBind();
        }

        protected void btnChangePassword_Click(object sender, EventArgs e)
        {
            string current = txtCurrentPassword.Text;
            string next = txtNewPassword.Text;
            string confirm = txtConfirmPassword.Text;

            if (string.IsNullOrWhiteSpace(current) || string.IsNullOrWhiteSpace(next) || next.Length < 6)
            {
                ShowBanner("Enter your current password and a new password of at least 6 characters.", isError: true);
                return;
            }
            if (next != confirm)
            {
                ShowBanner("New password and confirmation do not match.", isError: true);
                return;
            }

            var repo = new UserRepository();
            var user = repo.GetById(CurrentUserId);
            if (user == null || !PasswordHasher.VerifyPassword(current, user.PasswordHash, out _))
            {
                AuditService.Log(CurrentUserId, "PASSWORD_CHANGE_FAILED", "Settings", "Current password verification failed.", Request);
                ShowBanner("Current password is incorrect.", isError: true);
                return;
            }

            repo.UpdatePasswordHash(CurrentUserId, PasswordHasher.HashPassword(next));
            AuditService.Log(CurrentUserId, "PASSWORD_CHANGED", "Settings", "Password updated with PBKDF2-SHA256.", Request);
            ShowBanner("Password updated successfully.", isError: false);
            LoadSecurityData();
        }

        protected void btnSave2FA_Click(object sender, EventArgs e)
        {
            var repo = new UserRepository();
            repo.UpdateTwoFactorSettings(CurrentUserId, chkTwoFactor.Checked, ddlTwoFactorMethod.SelectedValue);
            AuditService.Log(CurrentUserId, "2FA_UPDATED", "Settings", $"TwoFactorEnabled={chkTwoFactor.Checked}, Method={ddlTwoFactorMethod.SelectedValue}.", Request);
            ShowBanner("Two-factor preferences saved to NetraDB.", isError: false);
            LoadSecurityData();
        }

        protected void rptSessions_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "Revoke" && int.TryParse(Convert.ToString(e.CommandArgument), out int sid))
            {
                var repo = new UserRepository();
                repo.RevokeSession(sid, CurrentUserId);
                AuditService.Log(CurrentUserId, "SESSION_REVOKED", "Settings", $"Revoked SessionID={sid}.", Request);
                ShowBanner($"Revoked session #{sid}.", isError: false);
                LoadSecurityData();
            }
        }

        protected void btnRevokeOthers_Click(object sender, EventArgs e)
        {
            var repo = new UserRepository();
            repo.RevokeAllOtherSessions(CurrentUserId, CurrentSessionId);
            AuditService.Log(CurrentUserId, "OTHER_SESSIONS_REVOKED", "Settings", "Revoked all other active sessions.", Request);
            ShowBanner("All other active sessions have been revoked.", isError: false);
            LoadSecurityData();
        }

        private void ShowBanner(string msg, bool isError)
        {
            lblSecurityStatus.Text = msg;
            lblSecurityStatus.Visible = true;
            lblSecurityStatus.Style["background"] = isError ? "rgba(239,68,68,0.12)" : "rgba(16,185,129,0.12)";
            lblSecurityStatus.Style["border-color"] = isError ? "rgba(239,68,68,0.35)" : "rgba(16,185,129,0.35)";
            lblSecurityStatus.Style["color"] = isError ? "#f87171" : "#34d399";
        }
    }
}