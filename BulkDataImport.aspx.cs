using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using Netra.DAL;
using Netra.DAL.Models;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class BulkDataImport : BaseAuthenticatedPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindHistory();
            }
        }

        private void BindHistory()
        {
            var repo = new SettingsRepository();
            rptImportHistory.DataSource = repo.GetBulkImportHistory();
            rptImportHistory.DataBind();
        }

        protected void btnProcessImport_Click(object sender, EventArgs e)
        {
            if (!fuCsvFile.HasFile)
            {
                ShowBanner("Please choose a .csv file to upload.", isError: true);
                BindHistory();
                return;
            }

            string ext = Path.GetExtension(fuCsvFile.FileName) ?? "";
            if (!ext.Equals(".csv", StringComparison.OrdinalIgnoreCase))
            {
                ShowBanner("Only .csv files are supported for bulk ingestion.", isError: true);
                BindHistory();
                return;
            }

            string uploadsDir = Server.MapPath("~/App_Data/Uploads");
            Directory.CreateDirectory(uploadsDir);
            string savedName = $"IMPORT_{DateTime.Now:yyyyMMddHHmmss}_{Path.GetFileName(fuCsvFile.FileName)}";
            string fullPath = Path.Combine(uploadsDir, savedName);
            fuCsvFile.SaveAs(fullPath);

            string targetType = ddlImportType.SelectedValue;
            int total = 0, success = 0, failed = 0;
            string status = "Completed";

            string[] lines = File.ReadAllLines(fullPath);
            var caseRepo = new CaseRepository();
            var personRepo = new PersonRepository();

            using (var conn = DbConnectionFactory.CreateOpenConnection())
            using (var tx = conn.BeginTransaction())
            {
                try
                {
                    for (int i = 0; i < lines.Length; i++)
                    {
                        string raw = lines[i].Trim();
                        if (string.IsNullOrWhiteSpace(raw)) continue;

                        List<string> cols = ParseCsvLine(raw);
                        if (i == 0 && IsHeaderRow(cols)) continue;

                        total++;
                        try
                        {
                            if (targetType == "CrimeCases")
                            {
                                string caseNo = cols.Count > 0 && !string.IsNullOrWhiteSpace(cols[0])
                                    ? cols[0]
                                    : $"IMP-{DateTime.Now:MMddHHmmss}-{total}";
                                string title = cols.Count > 1 && !string.IsNullOrWhiteSpace(cols[1]) ? cols[1] : "Imported Incident";
                                string cType = cols.Count > 2 && !string.IsNullOrWhiteSpace(cols[2]) ? cols[2] : "Cybercrime";
                                string sev = cols.Count > 3 && !string.IsNullOrWhiteSpace(cols[3]) ? cols[3] : "Medium";
                                string dist = cols.Count > 4 && !string.IsNullOrWhiteSpace(cols[4]) ? cols[4] : "Bengaluru Urban";
                                string sector = cols.Count > 5 ? cols[5] : dist;
                                decimal? lat = cols.Count > 6 && decimal.TryParse(cols[6], NumberStyles.Any, CultureInfo.InvariantCulture, out decimal pLat) ? pLat : (decimal?)null;
                                decimal? lng = cols.Count > 7 && decimal.TryParse(cols[7], NumberStyles.Any, CultureInfo.InvariantCulture, out decimal pLng) ? pLng : (decimal?)null;

                                caseRepo.CreateCase(new CrimeCase
                                {
                                    CaseNumber = caseNo,
                                    Title = title,
                                    Description = "Imported via Bulk Data Import",
                                    CrimeType = cType,
                                    Severity = sev,
                                    StatusID = 1,
                                    District = dist,
                                    LocationSector = sector,
                                    Latitude = lat,
                                    Longitude = lng,
                                    IncidentDate = DateTime.Now,
                                    AssignedOfficerID = CurrentUserId
                                }, conn, tx);
                            }
                            else
                            {
                                string fullName = cols.Count > 0 ? cols[0] : "";
                                if (string.IsNullOrWhiteSpace(fullName)) throw new InvalidOperationException("Missing FullName");

                                personRepo.CreatePerson(new Person
                                {
                                    FullName = fullName,
                                    Alias = cols.Count > 1 ? cols[1] : null,
                                    NationalID = cols.Count > 2 ? cols[2] : null,
                                    RiskLevel = cols.Count > 3 && !string.IsNullOrWhiteSpace(cols[3]) ? cols[3] : "Medium",
                                    LastKnownLocation = cols.Count > 4 ? cols[4] : "Bengaluru Urban",
                                    Notes = cols.Count > 5 ? cols[5] : "Imported via CSV"
                                }, conn, tx);
                            }
                            success++;
                        }
                        catch
                        {
                            failed++;
                        }
                    }

                    tx.Commit();
                    if (failed > 0 && success > 0) status = "Completed with Warnings";
                    else if (total > 0 && success == 0) status = "Failed";
                }
                catch (Exception ex)
                {
                    tx.Rollback();
                    status = "Rolled Back";
                    failed = total;
                    success = 0;
                    ShowBanner("Transaction rolled back: " + ex.Message, isError: true);
                }
            }

            var settingsRepo = new SettingsRepository();
            settingsRepo.LogBulkImport(new Netra.DAL.Models.BulkDataImport
            {
                FileName = fuCsvFile.FileName,
                FileType = targetType,
                TotalRecords = total,
                SuccessfulRecords = success,
                FailedRecords = failed,
                Status = status,
                UploadedBy = CurrentUserId
            });

            AuditService.Log(CurrentUserId, "BULK_CSV_IMPORT", "Bulk Import", $"File '{fuCsvFile.FileName}' -> {targetType}: Total={total}, Success={success}, Failed={failed}, Status={status}.", Request);

            if (status != "Rolled Back")
            {
                ShowBanner($"Processed '{fuCsvFile.FileName}': {success} inserted, {failed} failed ({status}).", isError: failed > 0 && success == 0);
            }

            BindHistory();
        }

        private static bool IsHeaderRow(List<string> cols)
        {
            if (cols.Count == 0) return false;
            string first = cols[0].Trim().ToLowerInvariant();
            return first == "casenumber" || first == "case_number" || first == "fullname" || first == "full_name" || first == "name";
        }

        private static List<string> ParseCsvLine(string line)
        {
            var result = new List<string>();
            bool inQuotes = false;
            var current = new System.Text.StringBuilder();
            for (int i = 0; i < line.Length; i++)
            {
                char c = line[i];
                if (c == '"')
                {
                    inQuotes = !inQuotes;
                }
                else if (c == ',' && !inQuotes)
                {
                    result.Add(current.ToString().Trim());
                    current.Clear();
                }
                else
                {
                    current.Append(c);
                }
            }
            result.Add(current.ToString().Trim());
            return result;
        }

        private void ShowBanner(string msg, bool isError)
        {
            lblImportResult.Text = msg;
            lblImportResult.Visible = true;
            lblImportResult.Style["background"] = isError ? "rgba(239,68,68,0.12)" : "rgba(16,185,129,0.12)";
            lblImportResult.Style["border-color"] = isError ? "rgba(239,68,68,0.35)" : "rgba(16,185,129,0.35)";
            lblImportResult.Style["color"] = isError ? "#f87171" : "#34d399";
        }
    }
}