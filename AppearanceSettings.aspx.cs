using System;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class AppearanceSettings : BaseAuthenticatedPage
    {
        public string ActiveAccentHex { get; private set; } = "#00d2ff";

        protected void Page_Load(object sender, EventArgs e)
        {
            var repo = new SettingsRepository();
            var pref = repo.GetUserPreferences(CurrentUserId);
            ActiveAccentHex = pref.AccentColor ?? "#00d2ff";

            if (!IsPostBack)
            {
                if (ddlAppTheme.Items.FindByValue(pref.AppTheme) != null) ddlAppTheme.SelectedValue = pref.AppTheme;
                if (ddlAccentColor.Items.FindByValue(pref.AccentColor) != null) ddlAccentColor.SelectedValue = pref.AccentColor;
                if (ddlDisplayDensity.Items.FindByValue(pref.DisplayDensity) != null) ddlDisplayDensity.SelectedValue = pref.DisplayDensity;
                chkSidebarExpanded.Checked = pref.KeepSidebarExpanded;
                chkShowBadges.Checked = pref.ShowStatusBadges;
                chkShowTimestamps.Checked = pref.ShowTimestamps;
            }
        }

        protected void btnSaveAppearance_Click(object sender, EventArgs e)
        {
            var repo = new SettingsRepository();
            repo.SaveAppearancePreferences(
                CurrentUserId,
                ddlAppTheme.SelectedValue,
                ddlAccentColor.SelectedValue,
                ddlDisplayDensity.SelectedValue,
                chkSidebarExpanded.Checked,
                chkShowBadges.Checked,
                chkShowTimestamps.Checked);

            ActiveAccentHex = ddlAccentColor.SelectedValue;
            AuditService.Log(CurrentUserId, "APPEARANCE_PREFS_UPDATED", "Settings", $"Saved theme={ddlAppTheme.SelectedValue}, accent={ActiveAccentHex}.", Request);
            lblStatus.Text = "Appearance preferences saved to NetraDB.";
            lblStatus.Visible = true;
        }
    }
}