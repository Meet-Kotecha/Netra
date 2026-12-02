using System;
using System.Linq;
using System.Web.UI.WebControls;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class PersonProfile : BaseAuthenticatedPage
    {
        protected int ActivePersonId => int.TryParse(hfPersonId.Value, out int pid) ? pid : 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var personRepo = new PersonRepository();
                int targetId = int.TryParse(Request.QueryString["id"], out int qid) ? qid : 0;
                var person = targetId > 0 ? personRepo.GetById(targetId) : null;
                if (person == null)
                {
                    person = personRepo.GetFirstPerson();
                }

                if (person == null)
                {
                    Response.Redirect("~/PersonsDirectory.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                hfPersonId.Value = person.PersonID.ToString();
                LoadProfile(person.PersonID);
            }
        }

        private void LoadProfile(int personId)
        {
            var personRepo = new PersonRepository();
            var caseRepo = new CaseRepository();
            var p = personRepo.GetById(personId);
            if (p == null) return;

            lblPersonID.Text = p.PersonID.ToString();
            lblFullName.Text = p.FullName;
            lblPersonType.Text = $"RISK CLASSIFICATION: {(p.RiskLevel ?? "MEDIUM").ToUpperInvariant()}";
            lblRiskBadge.Text = $"• {(p.RiskLevel ?? "MEDIUM").ToUpperInvariant()} RISK";
            lblDOB.Text = p.DateOfBirth.HasValue ? p.DateOfBirth.Value.ToString("yyyy-MM-dd") : "Unknown";
            lblNationalID.Text = string.IsNullOrWhiteSpace(p.NationalID) ? "Unrecorded" : p.NationalID;
            lblAlias.Text = string.IsNullOrWhiteSpace(p.Alias) ? "None" : p.Alias;
            lblGender.Text = string.IsNullOrWhiteSpace(p.Gender) ? "Unspecified" : p.Gender;
            lblLocation.Text = string.IsNullOrWhiteSpace(p.LastKnownLocation) ? "Unknown" : p.LastKnownLocation;
            lblNotes.Text = string.IsNullOrWhiteSpace(p.Notes) ? "No additional notes recorded." : p.Notes;

            string photo = string.IsNullOrWhiteSpace(p.PhotoPath) ? "~/Images/Keval.jpeg" : (p.PhotoPath.StartsWith("~") ? p.PhotoPath : "~/" + p.PhotoPath.TrimStart('/'));
            imgPersonPhoto.ImageUrl = photo;

            rptLinkedCases.DataSource = personRepo.GetCasesForPerson(personId);
            rptLinkedCases.DataBind();

            rptAssociates.DataSource = personRepo.GetRelationshipsForPerson(personId);
            rptAssociates.DataBind();

            ddlLinkCase.Items.Clear();
            foreach (var c in caseRepo.GetCases())
            {
                ddlLinkCase.Items.Add(new ListItem($"{c.CaseNumber} - {c.Title}", c.CaseID.ToString()));
            }

            ddlAssociatePerson.Items.Clear();
            foreach (var other in personRepo.GetPersons().Where(x => x.PersonID != personId))
            {
                ddlAssociatePerson.Items.Add(new ListItem(other.FullName, other.PersonID.ToString()));
            }
        }

        protected void btnLinkCase_Click(object sender, EventArgs e)
        {
            if (ActivePersonId <= 0 || !int.TryParse(ddlLinkCase.SelectedValue, out int caseId)) return;
            var repo = new PersonRepository();
            repo.LinkPersonToCase(caseId, ActivePersonId, ddlCaseRole.SelectedValue);
            AuditService.Log(CurrentUserId, "PERSON_CASE_LINKED", "Persons", $"Linked PersonID={ActivePersonId} to CaseID={caseId} as {ddlCaseRole.SelectedValue}.", Request);
            LoadProfile(ActivePersonId);
        }

        protected void btnAddAssociate_Click(object sender, EventArgs e)
        {
            if (ActivePersonId <= 0 || !int.TryParse(ddlAssociatePerson.SelectedValue, out int otherId)) return;
            string relType = string.IsNullOrWhiteSpace(txtRelationshipType.Text) ? "Associate" : txtRelationshipType.Text.Trim();
            var repo = new PersonRepository();
            repo.AddRelationship(ActivePersonId, otherId, relType, 0.75m, "Linked from Person Profile");
            AuditService.Log(CurrentUserId, "RELATIONSHIP_ADDED", "Persons", $"Linked PersonID={ActivePersonId} and PersonID={otherId} ({relType}).", Request);
            txtRelationshipType.Text = string.Empty;
            LoadProfile(ActivePersonId);
        }

        protected int GetOtherPersonId(object p1Obj, object p2Obj)
        {
            int p1 = Convert.ToInt32(p1Obj);
            int p2 = Convert.ToInt32(p2Obj);
            return p1 == ActivePersonId ? p2 : p1;
        }

        protected string GetOtherPersonName(object p1Obj, object n1Obj, object n2Obj)
        {
            int p1 = Convert.ToInt32(p1Obj);
            return p1 == ActivePersonId ? Convert.ToString(n2Obj) : Convert.ToString(n1Obj);
        }
    }
}