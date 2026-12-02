using System;
using System.Linq;
using System.Web.UI.WebControls;
using Newtonsoft.Json;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class Analytics : BaseAuthenticatedPage
    {
        public int FilteredCount { get; private set; }
        public string AvgPerDay { get; private set; } = "0.0";
        public string TopCrimeType { get; private set; } = "N/A";
        public string TopCrimeShare { get; private set; } = "0% of volume";
        public string TopDistrict { get; private set; } = "N/A";

        public string InsightSeverity { get; private set; } = "";
        public string InsightCategory { get; private set; } = "";
        public string InsightDistrict { get; private set; } = "";

        public string TrendLabelsJson { get; private set; } = "[]";
        public string TrendValuesJson { get; private set; } = "[]";
        public string CategoryLabelsJson { get; private set; } = "[]";
        public string CategoryValuesJson { get; private set; } = "[]";
        public string SeverityLabelsJson { get; private set; } = "[]";
        public string SeverityValuesJson { get; private set; } = "[]";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                PopulateFilters();
                LoadAnalytics();
            }
        }

        private void PopulateFilters()
        {
            var repo = new CaseRepository();
            ddlDistrict.Items.Clear();
            ddlDistrict.Items.Add(new ListItem("All Districts", "All"));
            foreach (var d in repo.GetCasesByDistrict())
            {
                ddlDistrict.Items.Add(new ListItem(d.Key, d.Key));
            }

            ddlCategory.Items.Clear();
            ddlCategory.Items.Add(new ListItem("All Categories", "All"));
            foreach (var c in repo.GetCasesByCategory())
            {
                ddlCategory.Items.Add(new ListItem(c.Key, c.Key));
            }
        }

        protected void btnApply_Click(object sender, EventArgs e)
        {
            LoadAnalytics();
        }

        private void LoadAnalytics()
        {
            DateTime? fromDate = null;
            int daysWindow = 30;
            if (int.TryParse(ddlDateRange.SelectedValue, out int parsedDays) && parsedDays > 0)
            {
                fromDate = DateTime.Now.AddDays(-parsedDays);
                daysWindow = parsedDays;
            }

            var repo = new CaseRepository();
            var cases = repo.GetCases(
                crimeType: ddlCategory.SelectedValue,
                severity: ddlSeverity.SelectedValue,
                district: ddlDistrict.SelectedValue,
                fromDate: fromDate);

            FilteredCount = cases.Count;
            AvgPerDay = (FilteredCount / (double)Math.Max(1, daysWindow)).ToString("0.00");

            var catGroups = cases.GroupBy(c => c.CrimeType ?? "Other")
                .Select(g => new { Key = g.Key, Count = g.Count() })
                .OrderByDescending(g => g.Count).ToList();

            if (catGroups.Any())
            {
                var top = catGroups.First();
                TopCrimeType = top.Key;
                int pct = FilteredCount > 0 ? (int)Math.Round(top.Count * 100.0 / FilteredCount) : 0;
                TopCrimeShare = $"{pct}% of matching cases ({top.Count})";
            }

            var distGroups = cases.GroupBy(c => string.IsNullOrWhiteSpace(c.District) ? "Unspecified" : c.District)
                .Select(g => new { Key = g.Key, Count = g.Count() })
                .OrderByDescending(g => g.Count).ToList();

            if (distGroups.Any())
            {
                TopDistrict = distGroups.First().Key;
            }

            var sevGroups = cases.GroupBy(c => c.Severity ?? "Medium")
                .Select(g => new { Key = g.Key, Count = g.Count() })
                .OrderByDescending(g => g.Count).ToList();

            var dateSeries = cases.GroupBy(c => c.IncidentDate.ToString("yyyy-MM-dd"))
                .OrderBy(g => g.Key)
                .Select(g => new { Date = g.Key, Count = g.Count() })
                .ToList();

            TrendLabelsJson = JsonConvert.SerializeObject(dateSeries.Select(x => x.Date));
            TrendValuesJson = JsonConvert.SerializeObject(dateSeries.Select(x => x.Count));
            CategoryLabelsJson = JsonConvert.SerializeObject(catGroups.Select(x => x.Key));
            CategoryValuesJson = JsonConvert.SerializeObject(catGroups.Select(x => x.Count));
            SeverityLabelsJson = JsonConvert.SerializeObject(sevGroups.Select(x => x.Key));
            SeverityValuesJson = JsonConvert.SerializeObject(sevGroups.Select(x => x.Count));

            int highCrit = cases.Count(c => c.Severity == "Critical" || c.Severity == "High");
            InsightSeverity = $"{highCrit} of {FilteredCount} matching case(s) are classified as Critical or High severity.";
            InsightCategory = catGroups.Any() ? $"'{TopCrimeType}' leads current incident volume ({TopCrimeShare})." : "No incidents match current category filters.";
            InsightDistrict = distGroups.Any() ? $"'{TopDistrict}' accounts for {distGroups.First().Count} incident(s) in the active dataset." : "No district concentration found.";
        }
    }
}