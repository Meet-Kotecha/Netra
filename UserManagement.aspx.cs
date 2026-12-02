using System;
using System.Linq;
using System.Web.UI.WebControls;
using Netra.DAL.Models;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class UserManagement : BaseAuthenticatedPage
    {
        public int TotalUsersCount { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            RequireRole("Administrator", "Admin");

            if (!IsPostBack)
            {
                BindRoles();
                BindUsers();
            }
        }

        private void BindRoles()
        {
            var repo = new UserRepository();
            var roles = repo.GetAllRoles();
            ddlModalRole.DataSource = roles;
            ddlModalRole.DataTextField = "RoleName";
            ddlModalRole.DataValueField = "RoleID";
            ddlModalRole.DataBind();
        }

        private void BindUsers()
        {
            var repo = new UserRepository();
            var users = repo.GetAllUsers();
            TotalUsersCount = users.Count;
            rptUsers.DataSource = users;
            rptUsers.DataBind();
        }

        protected string GetInitials(object fullNameObj)
        {
            string fullName = Convert.ToString(fullNameObj) ?? "U";
            string initials = string.Join("", fullName.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries).Select(s => char.ToUpperInvariant(s[0])));
            return initials.Length > 2 ? initials.Substring(0, 2) : (initials.Length > 0 ? initials : "U");
        }

        protected void btnSaveUser_Click(object sender, EventArgs e)
        {
            int editId = int.TryParse(hfEditUserId.Value, out int parsedId) ? parsedId : 0;
            string fullName = txtModalFullName.Text.Trim();
            string email = txtModalEmail.Text.Trim();
            int roleId = int.TryParse(ddlModalRole.SelectedValue, out int parsedRole) ? parsedRole : 2;
            string dept = string.IsNullOrWhiteSpace(txtModalDepartment.Text) ? "Crime Intelligence Unit" : txtModalDepartment.Text.Trim();
            string password = txtModalPassword.Text;

            if (string.IsNullOrWhiteSpace(fullName) || string.IsNullOrWhiteSpace(email))
            {
                ShowBanner("Full Name and Email are required.", isError: true);
                BindUsers();
                return;
            }

            var repo = new UserRepository();
            try
            {
                if (editId > 0)
                {
                    var existing = repo.GetById(editId);
                    if (existing != null)
                    {
                        repo.UpdateUserAdmin(editId, fullName, email, roleId, dept, existing.IsActive);
                        if (!string.IsNullOrWhiteSpace(password))
                        {
                            repo.UpdatePasswordHash(editId, PasswordHasher.HashPassword(password));
                        }
                        AuditService.Log(CurrentUserId, "USER_UPDATED", "User Management", $"Updated user #{editId} ({email}), RoleID={roleId}.", Request);
                        ShowBanner($"Updated account for {fullName}.", isError: false);
                    }
                }
                else
                {
                    if (string.IsNullOrWhiteSpace(password) || password.Length < 6)
                    {
                        ShowBanner("A password of at least 6 characters is required for new users.", isError: true);
                        BindUsers();
                        return;
                    }

                    int newId = repo.CreateUser(new User
                    {
                        FullName = fullName,
                        Email = email,
                        PasswordHash = PasswordHasher.HashPassword(password),
                        RoleID = roleId,
                        Department = dept,
                        IsActive = true,
                        TwoFactorEnabled = true,
                        TwoFactorMethod = "Authenticator App"
                    });

                    AuditService.Log(CurrentUserId, "USER_CREATED", "User Management", $"Created user #{newId} ({email}), RoleID={roleId}.", Request);
                    ShowBanner($"Created account for {fullName}.", isError: false);
                }
            }
            catch (Exception ex)
            {
                ShowBanner("Unable to save user: " + ex.Message, isError: true);
            }

            BindUsers();
        }

        protected void rptUsers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "ToggleActive")
            {
                string[] parts = Convert.ToString(e.CommandArgument).Split('|');
                if (parts.Length == 2 && int.TryParse(parts[0], out int targetUserId) && bool.TryParse(parts[1], out bool currentlyActive))
                {
                    if (targetUserId == CurrentUserId && currentlyActive)
                    {
                        ShowBanner("You cannot deactivate your own active administrator account.", isError: true);
                        BindUsers();
                        return;
                    }

                    var repo = new UserRepository();
                    bool nextState = !currentlyActive;
                    repo.SetUserActiveStatus(targetUserId, nextState);
                    AuditService.Log(CurrentUserId, nextState ? "USER_ACTIVATED" : "USER_DEACTIVATED", "User Management", $"Changed active status of UserID={targetUserId} to {nextState}.", Request);
                    ShowBanner($"User #{targetUserId} {(nextState ? "activated" : "deactivated")}.", isError: false);
                    BindUsers();
                }
            }
        }

        private void ShowBanner(string message, bool isError)
        {
            lblBanner.Text = message;
            lblBanner.Visible = true;
            lblBanner.Style["background"] = isError ? "rgba(239,68,68,0.12)" : "rgba(16,185,129,0.12)";
            lblBanner.Style["border-color"] = isError ? "rgba(239,68,68,0.35)" : "rgba(16,185,129,0.35)";
            lblBanner.Style["color"] = isError ? "#f87171" : "#34d399";
        }
    }
}