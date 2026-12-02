using System;
using System.Data;
using System.Linq;
using System.Text;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class Reports : BaseAuthenticatedPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtFromDate.Text = DateTime.Now.AddDays(-90).ToString("yyyy-MM-dd");
                txtToDate.Text = DateTime.Now.AddDays(1).ToString("yyyy-MM-dd");
                BindPreview();
            }
        }

        private DataTable BuildReportTable()
        {
            DateTime? from = DateTime.TryParse(txtFromDate.Text, out DateTime f) ? f.Date : (DateTime?)null;
            DateTime? to = DateTime.TryParse(txtToDate.Text, out DateTime t) ? t.Date.AddDays(1).AddSeconds(-1) : (DateTime?)null;

            string reportType = ddlReportType.SelectedValue;
            var dt = new DataTable();

            if (reportType == "CrimeCases")
            {
                var repo = new CaseRepository();
                var rows = repo.GetCases(fromDate: from, toDate: to);
                dt.Columns.Add("CaseNumber");
                dt.Columns.Add("Title");
                dt.Columns.Add("CrimeType");
                dt.Columns.Add("Severity");
                dt.Columns.Add("Status");
                dt.Columns.Add("District");
                dt.Columns.Add("IncidentDate");
                dt.Columns.Add("Investigator");
                foreach (var c in rows)
                {
                    dt.Rows.Add(c.CaseNumber, c.Title, c.CrimeType, c.Severity, c.StatusName, c.District, c.IncidentDate.ToString("yyyy-MM-dd HH:mm"), c.AssignedOfficerName ?? "Unassigned");
                }
            }
            else if (reportType == "Persons")
            {
                var repo = new PersonRepository();
                var rows = repo.GetPersons()
                    .Where(p => (!from.HasValue || p.CreatedAt >= from.Value) && (!to.HasValue || p.CreatedAt <= to.Value))
                    .ToList();
                dt.Columns.Add("PersonID");
                dt.Columns.Add("FullName");
                dt.Columns.Add("Alias");
                dt.Columns.Add("NationalID");
                dt.Columns.Add("RiskLevel");
                dt.Columns.Add("LastKnownLocation");
                dt.Columns.Add("CreatedAt");
                foreach (var p in rows)
                {
                    dt.Rows.Add(p.PersonID, p.FullName, p.Alias, p.NationalID, p.RiskLevel, p.LastKnownLocation, p.CreatedAt.ToString("yyyy-MM-dd"));
                }
            }
            else
            {
                var repo = new AuditRepository();
                var rows = repo.GetLogs(fromDate: from, toDate: to, page: 1, pageSize: 2000, totalCount: out _);
                dt.Columns.Add("LogID");
                dt.Columns.Add("Timestamp");
                dt.Columns.Add("User");
                dt.Columns.Add("Action");
                dt.Columns.Add("Module");
                dt.Columns.Add("IPAddress");
                dt.Columns.Add("Details");
                foreach (var l in rows)
                {
                    dt.Rows.Add(l.LogID, l.Timestamp.ToString("yyyy-MM-dd HH:mm:ss"), l.UserName, l.Action, l.Module, l.IPAddress, l.Details);
                }
            }

            return dt;
        }

        private void BindPreview()
        {
            DataTable dt = BuildReportTable();
            lblReportHeading.Text = ddlReportType.SelectedItem.Text;
            lblRowCount.Text = $"{dt.Rows.Count} record(s)";
            gvReport.DataSource = dt;
            gvReport.DataBind();
        }

        protected void btnPreview_Click(object sender, EventArgs e)
        {
            BindPreview();
        }

        protected void btnDownloadCsv_Click(object sender, EventArgs e)
        {
            DataTable dt = BuildReportTable();
            AuditService.Log(CurrentUserId, "REPORT_CSV_DOWNLOADED", "Reports", $"Downloaded {ddlReportType.SelectedValue} CSV ({dt.Rows.Count} rows).", Request);

            var sb = new StringBuilder();
            string[] headers = dt.Columns.Cast<DataColumn>().Select(col => $"\"{col.ColumnName}\"").ToArray();
            sb.AppendLine(string.Join(",", headers));

            foreach (DataRow row in dt.Rows)
            {
                string[] cells = row.ItemArray.Select(val => $"\"{Convert.ToString(val).Replace("\"", "\"\"")}\"").ToArray();
                sb.AppendLine(string.Join(",", cells));
            }

            Response.Clear();
            Response.ContentType = "text/csv";
            Response.AddHeader("Content-Disposition", $"attachment; filename=Netra_{ddlReportType.SelectedValue}_{DateTime.Now:yyyyMMdd_HHmm}.csv");
            Response.Write(sb.ToString());
            Response.End();
        }
    }
}