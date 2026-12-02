using System;
using System.Configuration;
using System.Net;
using System.Net.Mail;
using System.Security.Cryptography;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class ForgotPassword : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string emailParam = Request.QueryString["email"];
                string tokenParam = Request.QueryString["token"];
                if (!string.IsNullOrWhiteSpace(emailParam) && !string.IsNullOrWhiteSpace(tokenParam))
                {
                    txtEmail.Text = emailParam;
                    txtResetToken.Text = tokenParam;
                    pnlCompleteReset.Visible = true;
                }
            }
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string email = txtEmail.Text.Trim();
            var userRepo = new UserRepository();
            var user = userRepo.GetByEmailOrName(email);

            if (user == null || !user.Email.Equals(email, StringComparison.OrdinalIgnoreCase) || !user.IsActive)
            {
                AuditService.Log(null, "PASSWORD_RESET_UNKNOWN", "Auth", $"Password reset requested for unknown/inactive email '{email}'.", Request);
                lblStatus.ForeColor = System.Drawing.Color.FromArgb(239, 68, 68);
                lblStatus.Text = "No active account matches the provided email address.";
                return;
            }

            byte[] tokenBytes = new byte[18];
            using (var rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(tokenBytes);
            }
            string token = BitConverter.ToString(tokenBytes).Replace("-", "");
            DateTime expiryUtc = DateTime.UtcNow.AddMinutes(30);

            userRepo.SavePasswordResetToken(user.UserID, token, expiryUtc);
            AuditService.Log(user.UserID, "PASSWORD_RESET_REQUESTED", "Auth", $"Generated 30-minute reset token for {user.Email}.", Request);

            bool emailed = TrySendResetEmail(user.Email, token);
            pnlCompleteReset.Visible = true;
            lblStatus.ForeColor = System.Drawing.Color.FromArgb(16, 185, 129);

            if (emailed)
            {
                lblStatus.Text = "Reset token dispatched via SMTP. Enter the token and your new password above.";
            }
            else
            {
                txtResetToken.Text = token;
                lblStatus.Text = "SMTP is not configured in Web.config; recovery token generated and pre-filled for local verification (expires in 30 mins).";
            }
        }

        protected void btnConfirmReset_Click(object sender, EventArgs e)
        {
            string email = txtEmail.Text.Trim();
            string token = txtResetToken.Text.Trim();
            string newPass = txtNewPassword.Text;

            if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(token) || string.IsNullOrWhiteSpace(newPass) || newPass.Length < 6)
            {
                lblStatus.ForeColor = System.Drawing.Color.FromArgb(239, 68, 68);
                lblStatus.Text = "Provide a valid email, reset token, and password (minimum 6 characters).";
                return;
            }

            var userRepo = new UserRepository();
            var user = userRepo.GetByResetToken(email, token);
            if (user == null)
            {
                AuditService.Log(null, "PASSWORD_RESET_INVALID_TOKEN", "Auth", $"Invalid or expired reset token submitted for '{email}'.", Request);
                lblStatus.ForeColor = System.Drawing.Color.FromArgb(239, 68, 68);
                lblStatus.Text = "Invalid or expired reset token.";
                return;
            }

            string hashed = PasswordHasher.HashPassword(newPass);
            userRepo.UpdatePasswordHash(user.UserID, hashed);
            AuditService.Log(user.UserID, "PASSWORD_RESET_COMPLETED", "Auth", $"Password reset completed for {user.Email}.", Request);

            pnlCompleteReset.Visible = false;
            lblStatus.ForeColor = System.Drawing.Color.FromArgb(16, 185, 129);
            lblStatus.Text = "Password updated successfully. You may now sign in.";
        }

        private bool TrySendResetEmail(string recipientEmail, string token)
        {
            string smtpHost = ConfigurationManager.AppSettings["SmtpHost"];
            if (string.IsNullOrWhiteSpace(smtpHost)) return false;

            try
            {
                int port = int.TryParse(ConfigurationManager.AppSettings["SmtpPort"], out int p) ? p : 587;
                string smtpUser = ConfigurationManager.AppSettings["SmtpUser"];
                string smtpPass = ConfigurationManager.AppSettings["SmtpPassword"];
                string smtpFrom = ConfigurationManager.AppSettings["SmtpFrom"] ?? "noreply@netra.local";

                using (var client = new SmtpClient(smtpHost, port))
                {
                    client.EnableSsl = true;
                    if (!string.IsNullOrWhiteSpace(smtpUser))
                    {
                        client.Credentials = new NetworkCredential(smtpUser, smtpPass);
                    }

                    using (var msg = new MailMessage(smtpFrom, recipientEmail))
                    {
                        msg.Subject = "NETRA Password Recovery Token";
                        msg.Body = $"Your NETRA recovery token is: {token}\nThis token expires in 30 minutes.";
                        client.Send(msg);
                    }
                }
                return true;
            }
            catch
            {
                return false;
            }
        }
    }
}