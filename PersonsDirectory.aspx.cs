using System;
using Netra.DAL.Models;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class PersonsDirectory : BaseAuthenticatedPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindPersons();
            }
        }

        private void BindPersons()
        {
            var repo = new PersonRepository();
            var list = repo.GetPersons(txtSearchQuery.Text, ddlRiskFilter.SelectedValue);
            rptPersons.DataSource = list;
            rptPersons.DataBind();
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            BindPersons();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearchQuery.Text = string.Empty;
            ddlRiskFilter.SelectedIndex = 0;
            BindPersons();
        }

        protected void btnSavePerson_Click(object sender, EventArgs e)
        {
            string fullName = txtNewFullName.Text.Trim();
            if (string.IsNullOrWhiteSpace(fullName))
            {
                lblBanner.Text = "Full Name is required to add a person record.";
                lblBanner.Visible = true;
                BindPersons();
                return;
            }

            DateTime? dob = DateTime.TryParse(txtNewDob.Text, out DateTime parsedDob) ? parsedDob : (DateTime?)null;

            var repo = new PersonRepository();
            int newId = repo.CreatePerson(new Person
            {
                FullName = fullName,
                Alias = string.IsNullOrWhiteSpace(txtNewAlias.Text) ? null : txtNewAlias.Text.Trim(),
                NationalID = string.IsNullOrWhiteSpace(txtNewNationalId.Text) ? null : txtNewNationalId.Text.Trim(),
                Gender = "Unspecified",
                DateOfBirth = dob,
                RiskLevel = ddlNewRiskLevel.SelectedValue,
                PhotoPath = "Images/Keval.jpeg",
                LastKnownLocation = string.IsNullOrWhiteSpace(txtNewLocation.Text) ? "Bengaluru Urban" : txtNewLocation.Text.Trim(),
                Notes = txtNewNotes.Text.Trim()
            });

            AuditService.Log(CurrentUserId, "PERSON_CREATED", "Persons", $"Added person '{fullName}' (PersonID={newId}, Risk={ddlNewRiskLevel.SelectedValue}).", Request);

            txtNewFullName.Text = string.Empty;
            txtNewAlias.Text = string.Empty;
            txtNewNationalId.Text = string.Empty;
            txtNewLocation.Text = string.Empty;
            txtNewNotes.Text = string.Empty;

            lblBanner.Text = $"Added '{fullName}' to Persons Directory (ID #{newId}).";
            lblBanner.Visible = true;
            BindPersons();
        }

        protected string ResolvePhoto(object photoObj)
        {
            string p = Convert.ToString(photoObj);
            if (string.IsNullOrWhiteSpace(p)) return "Images/Keval.jpeg";
            return p.TrimStart('~', '/');
        }

        protected string FormatDob(object dobObj)
        {
            if (dobObj == null || dobObj == DBNull.Value) return "Unknown";
            return Convert.ToDateTime(dobObj).ToString("yyyy-MM-dd");
        }

        protected string GetRiskCss(object riskObj)
        {
            string r = (Convert.ToString(riskObj) ?? "").ToLowerInvariant();
            if (r == "critical" || r == "high") return "badge-high";
            if (r == "low") return "badge-low";
            return "badge-med";
        }
    }
}