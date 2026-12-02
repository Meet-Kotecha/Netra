using System;
using System.Linq;
using Newtonsoft.Json;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class Default : BaseAuthenticatedPage
    {
        public int TotalCases { get; private set; }
        public int OpenCases { get; private set; }
        public int ClosedCases { get; private set; }
        public int HighSeverityCases { get; private set; }
        public int ActiveAlerts { get; private set; }
        public int TotalPersons { get; private set; }

        public string TrendLabelsJson { get; private set; } = "[]";
        public string TrendValuesJson { get; private set; } = "[]";
        public string TypeLabelsJson { get; private set; } = "[]";
        public string TypeValuesJson { get; private set; } = "[]";
        public string DistrictLabelsJson { get; private set; } = "[]";
        public string DistrictValuesJson { get; private set; } = "[]";

        protected void Page_Load(object sender, EventArgs e)
        {
            var caseRepo = new CaseRepository();
            var alertRepo = new AlertRepository();

            var kpis = caseRepo.GetDashboardKpis();
            TotalCases = kpis["TotalCases"];
            OpenCases = kpis["OpenCases"];
            ClosedCases = kpis["ClosedCases"];
            HighSeverityCases = kpis["HighSeverityCases"];
            ActiveAlerts = kpis["ActiveAlerts"];
            TotalPersons = kpis["TotalPersons"];

            var monthly = caseRepo.GetMonthlyCaseSeries(6);
            TrendLabelsJson = JsonConvert.SerializeObject(monthly.Select(m => m.Key));
            TrendValuesJson = JsonConvert.SerializeObject(monthly.Select(m => m.Value));

            var byType = caseRepo.GetCasesByCategory();
            TypeLabelsJson = JsonConvert.SerializeObject(byType.Select(x => x.Key));
            TypeValuesJson = JsonConvert.SerializeObject(byType.Select(x => x.Value));

            var byDistrict = caseRepo.GetCasesByDistrict();
            DistrictLabelsJson = JsonConvert.SerializeObject(byDistrict.Select(x => x.Key));
            DistrictValuesJson = JsonConvert.SerializeObject(byDistrict.Select(x => x.Value));

            rptDistricts.DataSource = byDistrict.Take(5).ToList();
            rptDistricts.DataBind();

            rptRecentAlerts.DataSource = alertRepo.GetAlerts().Take(4).ToList();
            rptRecentAlerts.DataBind();
        }
    }
}