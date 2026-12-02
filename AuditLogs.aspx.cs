using System;
using System.Linq;
using System.Text;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class AuditLogs : BaseAuthenticatedPage
    {
        private const int PageSize = 25;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindLogs(1);
            }
        }

        private DateTime? GetFromDate()
        {
            switch (ddlDateRange.SelectedValue)
            {
                case "24h": return DateTime.Now.AddHours(-24);
                case "7d": return DateTime.Now.AddDays(-7);
                case "30d": return DateTime.Now.AddDays(-30);
                default: return null;
            }
        }

        private void BindLogs(int page)
        {
            int safePage = Math.Max(1, page);
            hfPage.Value = safePage.ToString();

            var repo = new AuditRepository();
            var logs = repo.GetLogs(
                out int totalCount,
                search: txtSearch.Text,
                module: ddlModule.SelectedValue,
                action: txtActionFilter.Text,
                fromDate: GetFromDate(),
                toDate: null,
                page: safePage,
                pageSize: PageSize);

            int totalPages = Math.Max(1, (int)Math.Ceiling(totalCount / (double)PageSize));
            if (safePage > totalPages)
            {
                safePage = totalPages;
                hfPage.Value = safePage.ToString();
                logs = repo.GetLogs(out totalCount, txtSearch.Text, ddlModule.SelectedValue, txtActionFilter.Text, GetFromDate(), null, safePage, PageSize);
            }

            rptAuditLogs.DataSource = logs;
            rptAuditLogs.DataBind();

            lblSummary.Text = $"Total Audit Events: {totalCount}";
            lblPageIndicator.Text = $"Page {safePage} of {totalPages}";
            btnPrev.Enabled = safePage > 1;
            btnNext.Enabled = safePage < totalPages;
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            BindLogs(1);
        }

        protected void btnResetFilters_Click(object sender, EventArgs e)
        {
            txtSearch.Text = string.Empty;
            ddlDateRange.SelectedValue = "all";
            ddlModule.SelectedValue = "All";
            txtActionFilter.Text = string.Empty;
            BindLogs(1);
        }

        protected void btnPrev_Click(object sender, EventArgs e)
        {
            int p = int.TryParse(hfPage.Value, out int cur) ? cur : 1;
            BindLogs(Math.Max(1, p - 1));
        }

        protected void btnNext_Click(object sender, EventArgs e)
        {
            int p = int.TryParse(hfPage.Value, out int cur) ? cur : 1;
            BindLogs(p + 1);
        }

        protected void btnExportCsv_Click(object sender, EventArgs e)
        {
            var repo = new AuditRepository();
            var logs = repo.GetLogs(out _, txtSearch.Text, ddlModule.SelectedValue, txtActionFilter.Text, GetFromDate(), null, 1, 5000);

            AuditService.Log(CurrentUserId, "AUDIT_EXPORT_CSV", "Reports", $"Exported {logs.Count} audit log entries to CSV.", Request);

            var sb = new StringBuilder();
            sb.AppendLine("LogID,Timestamp,User,Action,Module,IPAddress,Details");
            foreach (var l in logs)
            {
                sb.AppendLine($"{l.LogID},\"{l.Timestamp:yyyy-MM-dd HH:mm:ss}\",\"{CsvEscape(l.UserName)}\",\"{CsvEscape(l.Action)}\",\"{CsvEscape(l.Module)}\",\"{CsvEscape(l.IPAddress)}\",\"{CsvEscape(l.Details)}\"");
            }

            Response.Clear();
            Response.ContentType = "text/csv";
            Response.AddHeader("Content-Disposition", $"attachment; filename=Netra_AuditLogs_{DateTime.Now:yyyyMMdd_HHmm}.csv");
            Response.Write(sb.ToString());
            Response.End();
        }

        private static string CsvEscape(string s) => (s ?? string.Empty).Replace("\"", "\"\"");

        protected bool IsFailureAction(object actionObj)
        {
            string a = Convert.ToString(actionObj) ?? string.Empty;
            return a.IndexOf("FAIL", StringComparison.OrdinalIgnoreCase) >= 0 ||
                   a.IndexOf("UNAUTHORIZED", StringComparison.OrdinalIgnoreCase) >= 0 ||
                   a.IndexOf("INVALID", StringComparison.OrdinalIgnoreCase) >= 0;
        }

        protected string GetInitials(object nameObj)
        {
            string name = Convert.ToString(nameObj) ?? "SYS";
            if (name.Equals("System", StringComparison.OrdinalIgnoreCase)) return "SYS";
            string init = string.Join("", name.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries).Select(p => char.ToUpperInvariant(p[0])));
            return init.Length > 2 ? init.Substring(0, 2) : (init.Length > 0 ? init : "U");
        }
    }
}