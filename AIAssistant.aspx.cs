using System;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class AIAssistant : BaseAuthenticatedPage
    {
        public int TotalCases { get; private set; }
        public int ActiveAlerts { get; private set; }
        public int TotalPersons { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            var repo = new CaseRepository();
            var kpis = repo.GetDashboardKpis();
            TotalCases = kpis["TotalCases"];
            ActiveAlerts = kpis["ActiveAlerts"];
            TotalPersons = kpis["TotalPersons"];
        }
    }
}