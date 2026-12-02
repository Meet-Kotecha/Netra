using System;
using Netra.DAL.Models;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class NotificationSettings : BaseAuthenticatedPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var repo = new SettingsRepository();
                var pref = repo.GetNotificationPreferences(CurrentUserId);
                chkHighRisk.Checked = pref.HighRiskAreaAlerts;
                chkUnusualActivity.Checked = pref.UnusualActivityAlerts;
                chkPatternDetected.Checked = pref.PatternDetectedAlerts;
                chkCaseAssigned.Checked = pref.CaseAssignedAlerts;
                chkInApp.Checked = pref.InAppChannel;
                chkEmail.Checked = pref.EmailChannel;
                chkDesktop.Checked = pref.DesktopChannel;
                if (ddlEmailFrequency.Items.FindByValue(pref.EmailFrequency) != null)
                {
                    ddlEmailFrequency.SelectedValue = pref.EmailFrequency;
                }
            }
        }

        protected void btnSaveNotifications_Click(object sender, EventArgs e)
        {
            var repo = new SettingsRepository();
            repo.SaveNotificationPreferences(new NotificationPreference
            {
                UserID = CurrentUserId,
                HighRiskAreaAlerts = chkHighRisk.Checked,
                UnusualActivityAlerts = chkUnusualActivity.Checked,
                PatternDetectedAlerts = chkPatternDetected.Checked,
                CaseAssignedAlerts = chkCaseAssigned.Checked,
                InAppChannel = chkInApp.Checked,
                EmailChannel = chkEmail.Checked,
                DesktopChannel = chkDesktop.Checked,
                EmailFrequency = ddlEmailFrequency.SelectedValue
            });

            AuditService.Log(CurrentUserId, "NOTIFICATION_PREFS_UPDATED", "Settings", $"Saved NotificationPreferences (Frequency={ddlEmailFrequency.SelectedValue}).", Request);
            lblStatus.Text = "Notification preferences saved to NetraDB.";
            lblStatus.Visible = true;
        }
    }
}