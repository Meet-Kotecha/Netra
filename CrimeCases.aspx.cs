using System;
using System.Web.UI.WebControls;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class CrimeCases : BaseAuthenticatedPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                PopulateFilters();

                string q = Request.QueryString["q"];
                if (!string.IsNullOrWhiteSpace(q))
                {
                    txtSearch.Text = q;
                }

                BindCases();

                if (int.TryParse(Request.QueryString["caseId"], out int cid) && cid > 0)
                {
                    LoadCaseDetail(cid);
                }
            }
        }

        private void PopulateFilters()
        {
            var repo = new CaseRepository();
            var statuses = repo.GetStatuses();

            ddlStatus.Items.Clear();
            ddlStatus.Items.Add(new ListItem("All Statuses", ""));
            ddlUpdateStatus.Items.Clear();
            foreach (var s in statuses)
            {
                ddlStatus.Items.Add(new ListItem(s.StatusName, s.StatusID.ToString()));
                ddlUpdateStatus.Items.Add(new ListItem(s.StatusName, s.StatusID.ToString()));
            }

            ddlCrimeType.Items.Clear();
            ddlCrimeType.Items.Add(new ListItem("All Types", "All"));
            foreach (var c in repo.GetCasesByCategory())
            {
                ddlCrimeType.Items.Add(new ListItem(c.Key, c.Key));
            }

            ddlDistrict.Items.Clear();
            ddlDistrict.Items.Add(new ListItem("All Districts", "All"));
            foreach (var d in repo.GetCasesByDistrict())
            {
                ddlDistrict.Items.Add(new ListItem(d.Key, d.Key));
            }
        }

        private void BindCases()
        {
            var repo = new CaseRepository();
            int? statusId = int.TryParse(ddlStatus.SelectedValue, out int sid) ? sid : (int?)null;

            var cases = repo.GetCases(
                search: txtSearch.Text,
                crimeType: ddlCrimeType.SelectedValue,
                severity: ddlSeverity.SelectedValue,
                statusId: statusId,
                district: ddlDistrict.SelectedValue);

            rptCases.DataSource = cases;
            rptCases.DataBind();
            lblCaseCounter.Text = $"Showing {cases.Count} case(s) from NetraDB";
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            BindCases();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = string.Empty;
            ddlCrimeType.SelectedIndex = 0;
            ddlDistrict.SelectedIndex = 0;
            ddlStatus.SelectedIndex = 0;
            ddlSeverity.SelectedIndex = 0;
            BindCases();
        }

        protected void rptCases_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "Inspect" && int.TryParse(Convert.ToString(e.CommandArgument), out int caseId))
            {
                LoadCaseDetail(caseId);
            }
        }

        private void LoadCaseDetail(int caseId)
        {
            var repo = new CaseRepository();
            var c = repo.GetById(caseId);
            if (c == null) return;

            hfSelectedCaseId.Value = c.CaseID.ToString();
            lblDetailCaseNumber.Text = $"{c.CaseNumber} • {c.CrimeType} • {c.Severity}";
            lblDetailTitle.Text = c.Title;
            lblDetailDescription.Text = c.Description;
            if (ddlUpdateStatus.Items.FindByValue(c.StatusID.ToString()) != null)
            {
                ddlUpdateStatus.SelectedValue = c.StatusID.ToString();
            }

            rptCaseNotes.DataSource = repo.GetCaseNotes(caseId);
            rptCaseNotes.DataBind();
            pnlCaseDetail.Visible = true;
        }

        protected void btnUpdateStatus_Click(object sender, EventArgs e)
        {
            if (!int.TryParse(hfSelectedCaseId.Value, out int caseId) || !int.TryParse(ddlUpdateStatus.SelectedValue, out int statusId))
                return;

            var repo = new CaseRepository();
            repo.UpdateCaseStatus(caseId, statusId);
            AuditService.Log(CurrentUserId, "CASE_STATUS_UPDATED", "Case Management", $"Updated CaseID={caseId} to StatusID={statusId} ({ddlUpdateStatus.SelectedItem.Text}).", Request);

            lblActionStatus.Text = $"Updated case status to '{ddlUpdateStatus.SelectedItem.Text}'.";
            lblActionStatus.Visible = true;

            LoadCaseDetail(caseId);
            BindCases();
        }

        protected void btnAddNote_Click(object sender, EventArgs e)
        {
            if (!int.TryParse(hfSelectedCaseId.Value, out int caseId) || string.IsNullOrWhiteSpace(txtNewNote.Text))
                return;

            var repo = new CaseRepository();
            repo.AddCaseNote(caseId, CurrentUserId, txtNewNote.Text.Trim());
            AuditService.Log(CurrentUserId, "CASE_NOTE_ADDED", "Case Management", $"Added note to CaseID={caseId}.", Request);

            txtNewNote.Text = string.Empty;
            lblActionStatus.Text = "Investigation note recorded.";
            lblActionStatus.Visible = true;

            LoadCaseDetail(caseId);
        }

        protected void btnCloseDrawer_Click(object sender, EventArgs e)
        {
            pnlCaseDetail.Visible = false;
        }

        protected string GetSeverityCss(object sevObj)
        {
            string s = (Convert.ToString(sevObj) ?? "").ToLowerInvariant();
            if (s == "critical") return "severity-critical";
            if (s == "high") return "severity-high";
            if (s == "low") return "severity-low";
            return "severity-medium";
        }
    }
}