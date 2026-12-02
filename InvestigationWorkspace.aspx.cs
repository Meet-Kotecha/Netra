using System;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Web.UI.WebControls;
using Newtonsoft.Json;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class InvestigationWorkspace : BaseAuthenticatedPage
    {
        public string ActiveLatJson { get; private set; } = "12.9716";
        public string ActiveLngJson { get; private set; } = "77.5946";
        public string ActivePopupJson { get; private set; } = "\"Incident Location\"";

        protected int SelectedCaseId => int.TryParse(ddlSelectCase.SelectedValue, out int id) ? id : 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                PopulateDropdowns();
            }
            LoadWorkspace();
        }

        private void PopulateDropdowns()
        {
            var caseRepo = new CaseRepository();
            var cases = caseRepo.GetCases();

            ddlSelectCase.Items.Clear();
            foreach (var c in cases)
            {
                ddlSelectCase.Items.Add(new ListItem($"{c.CaseNumber} — {c.Title}", c.CaseID.ToString()));
            }

            if (int.TryParse(Request.QueryString["caseId"], out int qId) && ddlSelectCase.Items.FindByValue(qId.ToString()) != null)
            {
                ddlSelectCase.SelectedValue = qId.ToString();
            }
            else if (!string.IsNullOrWhiteSpace(Request.QueryString["case"]))
            {
                var matched = cases.FirstOrDefault(x => x.CaseNumber.Equals(Request.QueryString["case"], StringComparison.OrdinalIgnoreCase));
                if (matched != null && ddlSelectCase.Items.FindByValue(matched.CaseID.ToString()) != null)
                {
                    ddlSelectCase.SelectedValue = matched.CaseID.ToString();
                }
            }

            ddlWorkspaceStatus.DataSource = caseRepo.GetStatuses();
            ddlWorkspaceStatus.DataTextField = "StatusName";
            ddlWorkspaceStatus.DataValueField = "StatusID";
            ddlWorkspaceStatus.DataBind();
        }

        protected void ddlSelectCase_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadWorkspace(forceSummaryRefresh: true);
        }

        private void LoadWorkspace(bool forceSummaryRefresh = false)
        {
            if (SelectedCaseId <= 0) return;

            var caseRepo = new CaseRepository();
            var personRepo = new PersonRepository();
            var c = caseRepo.GetById(SelectedCaseId);
            if (c == null) return;

            lblCaseHeaderCode.Text = $"{c.CaseNumber} • {c.CrimeType} • {c.Severity}";
            lblCaseTitle.Text = c.Title;
            lblCaseMeta.Text = $"Incident: {c.IncidentDate:yyyy-MM-dd HH:mm} | Officer: {c.AssignedOfficerName ?? "Unassigned"}";
            lblSector.Text = $"{c.District} • {c.LocationSector}";

            if (!IsPostBack || forceSummaryRefresh)
            {
                txtCaseSummary.Text = c.Description;
                if (ddlWorkspaceStatus.Items.FindByValue(c.StatusID.ToString()) != null)
                {
                    ddlWorkspaceStatus.SelectedValue = c.StatusID.ToString();
                }
            }

            double lat = c.Latitude.HasValue ? (double)c.Latitude.Value : 12.9716;
            double lng = c.Longitude.HasValue ? (double)c.Longitude.Value : 77.5946;
            ActiveLatJson = lat.ToString(CultureInfo.InvariantCulture);
            ActiveLngJson = lng.ToString(CultureInfo.InvariantCulture);
            ActivePopupJson = JsonConvert.SerializeObject($"{c.CaseNumber}: {c.LocationSector ?? c.District}");

            rptWorkspaceNotes.DataSource = caseRepo.GetCaseNotes(c.CaseID);
            rptWorkspaceNotes.DataBind();

            rptCasePersons.DataSource = personRepo.GetPersonsForCase(c.CaseID);
            rptCasePersons.DataBind();
        }

        protected void btnSaveStatus_Click(object sender, EventArgs e)
        {
            if (SelectedCaseId <= 0 || !int.TryParse(ddlWorkspaceStatus.SelectedValue, out int statusId)) return;
            var repo = new CaseRepository();
            repo.UpdateCaseStatus(SelectedCaseId, statusId);
            AuditService.Log(CurrentUserId, "WORKSPACE_STATUS_UPDATED", "Case Management", $"CaseID={SelectedCaseId} status updated to {ddlWorkspaceStatus.SelectedItem.Text}.", Request);
            lblBanner.Text = $"Case status updated to '{ddlWorkspaceStatus.SelectedItem.Text}'.";
            lblBanner.Visible = true;
            LoadWorkspace();
        }

        protected void btnUpdateSummary_Click(object sender, EventArgs e)
        {
            if (SelectedCaseId <= 0) return;
            var repo = new CaseRepository();
            var c = repo.GetById(SelectedCaseId);
            if (c == null) return;
            c.Description = txtCaseSummary.Text.Trim();
            repo.UpdateCase(c);
            AuditService.Log(CurrentUserId, "CASE_SUMMARY_UPDATED", "Case Management", $"Updated description on {c.CaseNumber}.", Request);
            lblBanner.Text = "Case summary saved to NetraDB.";
            lblBanner.Visible = true;
            LoadWorkspace();
        }

        protected void btnPostNote_Click(object sender, EventArgs e)
        {
            if (SelectedCaseId <= 0 || string.IsNullOrWhiteSpace(txtWorkspaceNote.Text)) return;
            var repo = new CaseRepository();
            repo.AddCaseNote(SelectedCaseId, CurrentUserId, txtWorkspaceNote.Text.Trim());
            AuditService.Log(CurrentUserId, "WORKSPACE_NOTE_ADDED", "Case Management", $"Posted note on CaseID={SelectedCaseId}.", Request);
            txtWorkspaceNote.Text = string.Empty;
            lblBanner.Text = "Investigation note saved.";
            lblBanner.Visible = true;
            LoadWorkspace();
        }

        protected void btnUploadEvidence_Click(object sender, EventArgs e)
        {
            if (SelectedCaseId <= 0 || !fileUploadEvidence.HasFile) return;
            string uploadsDir = Server.MapPath("~/App_Data/Uploads");
            Directory.CreateDirectory(uploadsDir);
            string safeFile = $"CASE_{SelectedCaseId}_{DateTime.Now:yyyyMMddHHmmss}_{Path.GetFileName(fileUploadEvidence.FileName)}";
            fileUploadEvidence.SaveAs(Path.Combine(uploadsDir, safeFile));

            var repo = new CaseRepository();
            repo.AddCaseNote(SelectedCaseId, CurrentUserId, $"[EVIDENCE UPLOADED] {safeFile} ({fileUploadEvidence.PostedFile.ContentLength} bytes)");
            AuditService.Log(CurrentUserId, "EVIDENCE_UPLOADED", "Case Management", $"Uploaded evidence '{safeFile}' to CaseID={SelectedCaseId}.", Request);
            lblBanner.Text = $"Uploaded '{safeFile}' and logged to case notes.";
            lblBanner.Visible = true;
            LoadWorkspace();
        }
    }
}