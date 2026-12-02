using System;
using System.Linq;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class Settings : BaseAuthenticatedPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadUserProfile();
            }
        }

        private void LoadUserProfile()
        {
            var repo = new UserRepository();
            var u = repo.GetById(CurrentUserId);
            if (u == null) return;

            txtFullName.Text = u.FullName;
            txtEmailAddress.Text = u.Email;
            txtRole.Text = u.RoleName;
            txtDepartment.Text = u.Department;
        }

        protected void btnSaveChanges_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string fullName = txtFullName.Text.Trim();
            string email = txtEmailAddress.Text.Trim();
            string dept = txtDepartment.Text.Trim();

            var repo = new UserRepository();
            repo.UpdateUserProfile(CurrentUserId, fullName, email, dept);

            string initials = string.Join("", fullName.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries).Select(p => char.ToUpperInvariant(p[0])));
            if (initials.Length > 2) initials = initials.Substring(0, 2);

            Session["UserName"] = fullName;
            Session["UserEmail"] = email;
            Session["UserInitials"] = string.IsNullOrEmpty(initials) ? "U" : initials;

            AuditService.Log(CurrentUserId, "PROFILE_UPDATED", "Settings", $"Updated profile for {email}.", Request);

            lblStatusMessage.Text = "Profile changes persisted to NetraDB.";
            lblStatusMessage.Visible = true;
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            if (CurrentSessionId > 0 && CurrentUserId > 0)
            {
                var repo = new UserRepository();
                repo.RevokeSession(CurrentSessionId, CurrentUserId);
                AuditService.Log(CurrentUserId, "USER_LOGOUT", "Auth", $"Terminated session #{CurrentSessionId}.", Request);
            }

            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Login.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}