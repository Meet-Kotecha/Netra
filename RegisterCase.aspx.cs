using System;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Web.UI.WebControls;
using Netra.DAL.Models;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class RegisterCase : BaseAuthenticatedPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                GenerateCaseNumber();
                txtIncidentDate.Text = DateTime.Now.ToString("yyyy-MM-dd");
                txtIncidentTime.Text = DateTime.Now.ToString("HH:mm");
                BindDropdowns();
            }
        }

        private void GenerateCaseNumber()
        {
            txtCaseNumber.Text = $"CAS-{DateTime.Now:yyyy}-{DateTime.Now:MMddHHmmss}";
        }

        private void BindDropdowns()
        {
            var caseRepo = new CaseRepository();
            ddlCaseStatus.DataSource = caseRepo.GetStatuses();
            ddlCaseStatus.DataTextField = "StatusName";
            ddlCaseStatus.DataValueField = "StatusID";
            ddlCaseStatus.DataBind();

            var userRepo = new UserRepository();
            ddlInvestigator.Items.Clear();
            foreach (var u in userRepo.GetAllUsers().Where(u => u.IsActive))
            {
                var item = new ListItem($"{u.FullName} ({u.RoleName})", u.UserID.ToString());
                if (u.UserID == CurrentUserId) item.Selected = true;
                ddlInvestigator.Items.Add(item);
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            PersistCase(overridePendingStatus: false);
        }

        protected void btnSaveDraft_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtTitle.Text))
            {
                txtTitle.Text = "Draft Incident " + txtCaseNumber.Text;
            }
            if (string.IsNullOrWhiteSpace(ddlCrimeType.SelectedValue))
            {
                ddlCrimeType.SelectedValue = "Cybercrime";
            }
            PersistCase(overridePendingStatus: true);
        }

        private void PersistCase(bool overridePendingStatus)
        {
            var caseRepo = new CaseRepository();
            var personRepo = new PersonRepository();
            var alertRepo = new AlertRepository();

            DateTime incidentDt = DateTime.Now;
            if (DateTime.TryParse(txtIncidentDate.Text, out DateTime parsedDate))
            {
                incidentDt = parsedDate;
                if (TimeSpan.TryParse(txtIncidentTime.Text, out TimeSpan parsedTime))
                {
                    incidentDt = parsedDate.Date.Add(parsedTime);
                }
            }

            decimal? lat = decimal.TryParse(txtLat.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal pLat) ? pLat : (decimal?)null;
            decimal? lng = decimal.TryParse(txtLng.Text, NumberStyles.Any, CultureInfo.InvariantCulture, out decimal pLng) ? pLng : (decimal?)null;

            int statusId = int.TryParse(ddlCaseStatus.SelectedValue, out int sId) ? sId : 1;
            if (overridePendingStatus)
            {
                var pending = caseRepo.GetStatuses().FirstOrDefault(s => s.StatusName.IndexOf("Pending", StringComparison.OrdinalIgnoreCase) >= 0);
                if (pending != null) statusId = pending.StatusID;
            }

            int? officerId = int.TryParse(ddlInvestigator.SelectedValue, out int oId) ? oId : (int?)CurrentUserId;

            string desc = txtSummary.Text.Trim();
            if (!string.IsNullOrWhiteSpace(txtModus.Text))
            {
                desc += $"\n[Modus Operandi: {txtModus.Text.Trim()}]";
            }

            string caseNum = txtCaseNumber.Text.Trim();
            if (caseRepo.GetByCaseNumber(caseNum) != null)
            {
                caseNum = $"CAS-{DateTime.Now:yyyy}-{Guid.NewGuid().ToString("N").Substring(0, 6).ToUpperInvariant()}";
            }

            var model = new CrimeCase
            {
                CaseNumber = caseNum,
                Title = txtTitle.Text.Trim(),
                Description = desc,
                CrimeType = ddlCrimeType.SelectedValue,
                Severity = ddlSeverity.SelectedValue,
                StatusID = statusId,
                District = ddlDistrict.SelectedValue,
                LocationSector = string.IsNullOrWhiteSpace(txtAddress.Text) ? ddlDistrict.SelectedValue : txtAddress.Text.Trim(),
                Latitude = lat,
                Longitude = lng,
                IncidentDate = incidentDt,
                AssignedOfficerID = officerId
            };

            int newCaseId = caseRepo.CreateCase(model);

            if (!string.IsNullOrWhiteSpace(txtNotes.Text))
            {
                caseRepo.AddCaseNote(newCaseId, CurrentUserId, txtNotes.Text.Trim());
            }

            if (fileUpload.HasFile)
            {
                string uploadsDir = Server.MapPath("~/App_Data/Uploads");
                Directory.CreateDirectory(uploadsDir);
                string safeName = $"{caseNum}_{Path.GetFileName(fileUpload.FileName)}";
                string fullPath = Path.Combine(uploadsDir, safeName);
                fileUpload.SaveAs(fullPath);
                caseRepo.AddCaseNote(newCaseId, CurrentUserId, $"Evidence file attached: {safeName} ({fileUpload.PostedFile.ContentLength} bytes).");
            }

            LinkOrCreatePerson(personRepo, newCaseId, txtSuspect.Text, "Suspect", model.Severity, model.LocationSector);
            LinkOrCreatePerson(personRepo, newCaseId, txtVictim.Text, "Victim", "Low", model.LocationSector);

            if (model.Severity == "Critical" || model.Severity == "High")
            {
                alertRepo.CreateAlert(
                    $"New {model.Severity} Case Registered: {caseNum}",
                    $"{model.Title} ({model.CrimeType}) reported in {model.LocationSector}.",
                    model.LocationSector,
                    model.Severity);
            }

            AuditService.Log(CurrentUserId, "CASE_CREATED", "Case Management", $"Registered case {caseNum} ('{model.Title}', Severity={model.Severity}, CaseID={newCaseId}).", Request);

            lblStatus.Text = $"✅ Crime Case {caseNum} saved to NetraDB (ID #{newCaseId})!";
            GenerateCaseNumber();
        }

        private static void LinkOrCreatePerson(PersonRepository personRepo, int caseId, string rawName, string roleInCase, string riskLevel, string location)
        {
            if (string.IsNullOrWhiteSpace(rawName)) return;
            string name = rawName.Trim();
            var existing = personRepo.GetPersons(search: name)
                .FirstOrDefault(p => p.FullName.Equals(name, StringComparison.OrdinalIgnoreCase));

            int personId = existing != null
                ? existing.PersonID
                : personRepo.CreatePerson(new Person
                {
                    FullName = name,
                    RiskLevel = riskLevel,
                    LastKnownLocation = location,
                    Notes = $"Linked during registration of CaseID #{caseId} ({roleInCase})."
                });

            personRepo.LinkPersonToCase(caseId, personId, roleInCase);
        }
    }
}