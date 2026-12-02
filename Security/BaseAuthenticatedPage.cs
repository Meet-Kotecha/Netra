using System;
using System.Linq;
using System.Web.UI;
using Netra.DAL.Repositories;

namespace Netra.Security
{
    public class BaseAuthenticatedPage : Page
    {
        protected int CurrentUserId => Session["UserId"] is int id ? id : (int.TryParse(Convert.ToString(Session["UserId"]), out int parsed) ? parsed : 0);

        protected int CurrentSessionId => Session["SessionId"] is int sid ? sid : (int.TryParse(Convert.ToString(Session["SessionId"]), out int parsed) ? parsed : 0);

        protected string CurrentUserRole => Convert.ToString(Session["Role"]) ?? string.Empty;

        protected string CurrentUserName => Convert.ToString(Session["UserName"]) ?? string.Empty;

        protected bool IsAdmin =>
            CurrentUserRole.Equals("Administrator", StringComparison.OrdinalIgnoreCase) ||
            CurrentUserRole.Equals("Admin", StringComparison.OrdinalIgnoreCase);

        protected override void OnInit(EventArgs e)
        {
            if (Session == null || Session["UserId"] == null || CurrentUserId <= 0 || CurrentSessionId <= 0)
            {
                RedirectToLogin();
                return;
            }

            var userRepo = new UserRepository();
            if (!userRepo.ValidateAndTouchSession(CurrentSessionId, CurrentUserId))
            {
                Session.Clear();
                Session.Abandon();
                RedirectToLogin();
                return;
            }

            base.OnInit(e);
        }

        protected void RequireRole(params string[] allowedRoles)
        {
            if (allowedRoles == null || allowedRoles.Length == 0) return;

            bool allowed = allowedRoles.Any(r =>
                CurrentUserRole.Equals(r, StringComparison.OrdinalIgnoreCase) ||
                (r.Equals("Admin", StringComparison.OrdinalIgnoreCase) && CurrentUserRole.Equals("Administrator", StringComparison.OrdinalIgnoreCase)));

            if (!allowed)
            {
                AuditService.Log(CurrentUserId, "UNAUTHORIZED_ACCESS", Page.GetType().BaseType?.Name ?? "Page", $"Access denied for role '{CurrentUserRole}'", Request);
                Response.Redirect("~/Default.aspx?error=forbidden", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        private void RedirectToLogin()
        {
            Response.Redirect("~/Login.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
