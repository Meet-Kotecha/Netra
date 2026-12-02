using System;
using System.Web.UI.WebControls;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class Alerts : BaseAuthenticatedPage
    {
        public int UnreadCount { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindAlerts();
            }
        }

        private void BindAlerts()
        {
            var repo = new AlertRepository();
            UnreadCount = repo.GetUnreadCount();
            bool? unreadOnly = ddlReadFilter.SelectedValue == "unread" ? true : (bool?)null;
            rptAlerts.DataSource = repo.GetAlerts(ddlSeverityFilter.SelectedValue, unreadOnly);
            rptAlerts.DataBind();
        }

        protected void Filter_Changed(object sender, EventArgs e)
        {
            BindAlerts();
        }

        protected void rptAlerts_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "MarkRead" && int.TryParse(Convert.ToString(e.CommandArgument), out int alertId))
            {
                var repo = new AlertRepository();
                repo.MarkAsRead(alertId);
                AuditService.Log(CurrentUserId, "ALERT_MARKED_READ", "Alerts", $"Marked AlertID={alertId} as read.", Request);
                BindAlerts();
            }
        }

        protected void btnMarkAllRead_Click(object sender, EventArgs e)
        {
            var repo = new AlertRepository();
            repo.MarkAllAsRead();
            AuditService.Log(CurrentUserId, "ALERTS_ALL_MARKED_READ", "Alerts", "Marked all unread alerts as read.", Request);
            BindAlerts();
        }

        protected void btnCreateAlert_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtNewAlertTitle.Text))
            {
                BindAlerts();
                return;
            }

            string title = txtNewAlertTitle.Text.Trim();
            string sector = string.IsNullOrWhiteSpace(txtNewAlertSector.Text) ? "Central Command" : txtNewAlertSector.Text.Trim();
            var repo = new AlertRepository();
            int id = repo.CreateAlert(title, $"Dispatched by {CurrentUserName} via Operations Console.", sector, ddlNewAlertSev.SelectedValue);
            AuditService.Log(CurrentUserId, "ALERT_CREATED", "Alerts", $"Broadcasted Alert #{id}: '{title}'.", Request);

            txtNewAlertTitle.Text = string.Empty;
            txtNewAlertSector.Text = string.Empty;
            BindAlerts();
        }
    }
}