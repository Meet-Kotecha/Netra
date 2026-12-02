using System;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class SystemPreferences : BaseAuthenticatedPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var repo = new SettingsRepository();
                var pref = repo.GetUserPreferences(CurrentUserId);

                SelectValue(ddlDistrict, pref.DefaultDistrict);
                SelectValue(ddlDateRange, pref.DefaultDateRange);
                SelectValue(ddlCrimeType, pref.DefaultCrimeType);
                SelectValue(ddlSeverity, pref.DefaultSeverity);
                SelectValue(ddlLanguage, pref.Language);
                SelectValue(ddlTimeZone, pref.TimeZone);
                SelectValue(ddlDateFormat, pref.DateFormat);
                SelectValue(ddlTimeFormat, pref.TimeFormat);
            }
        }

        protected void btnSavePreferences_Click(object sender, EventArgs e)
        {
            var repo = new SettingsRepository();
            repo.SaveSystemPreferences(
                CurrentUserId,
                ddlDistrict.SelectedValue,
                ddlDateRange.SelectedValue,
                ddlCrimeType.SelectedValue,
                ddlSeverity.SelectedValue,
                ddlLanguage.SelectedValue,
                ddlTimeZone.SelectedValue,
                ddlDateFormat.SelectedValue,
                ddlTimeFormat.SelectedValue);

            AuditService.Log(
                CurrentUserId,
                "SYSTEM_PREFS_UPDATED",
                "Settings",
                $"Saved district={ddlDistrict.SelectedValue}, dateRange={ddlDateRange.SelectedValue}, language={ddlLanguage.SelectedValue}.",
                Request);

            lblStatus.Text = "System preferences saved to NetraDB.";
            lblStatus.Visible = true;
        }

        private static void SelectValue(System.Web.UI.WebControls.DropDownList ddl, string value)
        {
            if (string.IsNullOrEmpty(value)) return;
            var item = ddl.Items.FindByValue(value) ?? ddl.Items.FindByText(value);
            if (item != null)
            {
                ddl.ClearSelection();
                item.Selected = true;
            }
        }
    }
}