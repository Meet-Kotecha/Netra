using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class RiskAnalysis : BaseAuthenticatedPage
    {
        private class DistrictRiskRow
        {
            public string District { get; set; }
            public int TotalCount { get; set; }
            public int HighCount { get; set; }
            public int RiskScore { get; set; }
            public string RiskLevel { get; set; }
            public string BadgeClass { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindRiskData();
            }
        }

        private List<DistrictRiskRow> ComputeDistrictRisks()
        {
            var caseRepo = new CaseRepository();
            var cases = caseRepo.GetCases();

            return cases.GroupBy(c => string.IsNullOrWhiteSpace(c.District) ? "Bengaluru Urban" : c.District)
                .Select(g =>
                {
                    int total = g.Count();
                    int crit = g.Count(x => x.Severity == "Critical");
                    int high = g.Count(x => x.Severity == "High");
                    int score = Math.Min(100, 25 + crit * 25 + high * 15 + total * 5);
                    string level = score >= 80 ? "CRITICAL" : (score >= 55 ? "ELEVATED" : "MODERATE");
                    string css = score >= 80 ? "badge-critical" : (score >= 55 ? "badge-high" : "badge-low");
                    return new DistrictRiskRow
                    {
                        District = g.Key,
                        TotalCount = total,
                        HighCount = crit + high,
                        RiskScore = score,
                        RiskLevel = level,
                        BadgeClass = css
                    };
                })
                .OrderByDescending(r => r.RiskScore)
                .ToList();
        }

        private void BindRiskData()
        {
            rptDistrictRisks.DataSource = ComputeDistrictRisks();
            rptDistrictRisks.DataBind();

            var alertRepo = new AlertRepository();
            rptAnomalyAlerts.DataSource = alertRepo.GetAlerts().Take(6).ToList();
            rptAnomalyAlerts.DataBind();
        }

        protected void btnExportRiskCsv_Click(object sender, EventArgs e)
        {
            var rows = ComputeDistrictRisks();
            AuditService.Log(CurrentUserId, "RISK_EXPORT_CSV", "Reports", $"Exported {rows.Count} district risk rows.", Request);

            var sb = new StringBuilder();
            sb.AppendLine("District,TotalCases,CriticalOrHighCases,RiskScore,RiskLevel");
            foreach (var r in rows)
            {
                sb.AppendLine($"\"{r.District.Replace("\"", "\"\"")}\",{r.TotalCount},{r.HighCount},{r.RiskScore},{r.RiskLevel}");
            }

            Response.Clear();
            Response.ContentType = "text/csv";
            Response.AddHeader("Content-Disposition", "attachment; filename=Netra_RiskAnalysis.csv");
            Response.Write(sb.ToString());
            Response.End();
        }
    }
}