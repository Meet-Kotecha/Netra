using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI.WebControls;
using Newtonsoft.Json;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class NetworkAnalysis : BaseAuthenticatedPage
    {
        public string GraphJson { get; private set; } = "{\"nodes\":[],\"edges\":[]}";
        public int PersonCount { get; private set; }
        public int CaseCount { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindPersonDropdowns();
            }
            BuildGraph();
        }

        private void BindPersonDropdowns()
        {
            var personRepo = new PersonRepository();
            var persons = personRepo.GetPersons();
            ddlPerson1.Items.Clear();
            ddlPerson2.Items.Clear();
            foreach (var p in persons)
            {
                ddlPerson1.Items.Add(new ListItem(p.FullName, p.PersonID.ToString()));
                ddlPerson2.Items.Add(new ListItem(p.FullName, p.PersonID.ToString()));
            }
            if (ddlPerson2.Items.Count > 1) ddlPerson2.SelectedIndex = 1;
        }

        protected void btnAddEdge_Click(object sender, EventArgs e)
        {
            if (int.TryParse(ddlPerson1.SelectedValue, out int p1) &&
                int.TryParse(ddlPerson2.SelectedValue, out int p2) &&
                p1 != p2)
            {
                string rel = string.IsNullOrWhiteSpace(txtRelType.Text) ? "Associate" : txtRelType.Text.Trim();
                var personRepo = new PersonRepository();
                personRepo.AddRelationship(p1, p2, rel, 0.80m, "Added via Network Analysis");
                AuditService.Log(CurrentUserId, "NETWORK_EDGE_CREATED", "Persons", $"Created relationship '{rel}' between PersonID={p1} and PersonID={p2}.", Request);
                lblEdgeStatus.Text = "Relationship edge added.";
                txtRelType.Text = string.Empty;
            }
            else
            {
                lblEdgeStatus.Text = "Select two distinct persons.";
            }
            BuildGraph();
        }

        private void BuildGraph()
        {
            var personRepo = new PersonRepository();
            var caseRepo = new CaseRepository();

            var persons = personRepo.GetPersons();
            var rels = personRepo.GetAllRelationships();
            var caseLinks = personRepo.GetAllCasePersonLinks();
            var cases = caseRepo.GetCases();

            PersonCount = persons.Count;
            var linkedCaseIds = new HashSet<int>(caseLinks.Select(cl => cl.CaseID));
            var relevantCases = cases.Where(c => linkedCaseIds.Contains(c.CaseID)).ToList();
            CaseCount = relevantCases.Count;

            var nodes = new List<object>();
            foreach (var p in persons)
            {
                nodes.Add(new
                {
                    key = "P_" + p.PersonID,
                    kind = "person",
                    name = p.FullName,
                    code = "PERSON #" + p.PersonID,
                    risk = p.RiskLevel,
                    info = p.LastKnownLocation ?? p.Alias ?? "—",
                    url = "PersonProfile.aspx?id=" + p.PersonID
                });
            }

            foreach (var c in relevantCases)
            {
                nodes.Add(new
                {
                    key = "C_" + c.CaseID,
                    kind = "case",
                    name = c.CaseNumber,
                    code = c.CrimeType,
                    risk = c.Severity,
                    info = c.Title,
                    url = "CrimeCases.aspx?caseId=" + c.CaseID
                });
            }

            var edges = new List<object>();
            foreach (var r in rels)
            {
                edges.Add(new
                {
                    source = "P_" + r.Person1ID,
                    target = "P_" + r.Person2ID,
                    edgeType = "person",
                    label = r.RelationshipType
                });
            }

            foreach (var cl in caseLinks)
            {
                edges.Add(new
                {
                    source = "P_" + cl.PersonID,
                    target = "C_" + cl.CaseID,
                    edgeType = "case",
                    label = cl.RoleInCase
                });
            }

            GraphJson = JsonConvert.SerializeObject(new { nodes, edges });
        }
    }
}