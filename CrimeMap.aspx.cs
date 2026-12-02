using System;
using System.Linq;
using Newtonsoft.Json;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class CrimeMap : BaseAuthenticatedPage
    {
        public string CasesGeoJson { get; private set; } = "[]";

        protected void Page_Load(object sender, EventArgs e)
        {
            var repo = new CaseRepository();
            var cases = repo.GetGeocodedCases();

            int idx = 0;
            var payload = cases.Select(c =>
            {
                // Fallback deterministic offset near Bengaluru center if older rows had null coordinates
                double fallbackLat = 12.9716 + ((idx % 5) - 2) * 0.015;
                double fallbackLng = 77.5946 + ((idx / 5) - 1) * 0.015;
                idx++;

                return new
                {
                    caseId = c.CaseID,
                    caseNumber = c.CaseNumber,
                    title = c.Title,
                    type = c.CrimeType,
                    severity = c.Severity ?? "Medium",
                    status = c.StatusName ?? "Open",
                    district = c.District ?? "Bengaluru Urban",
                    days = Math.Max(0, (int)(DateTime.Now - c.IncidentDate).TotalDays),
                    lat = c.Latitude.HasValue ? (double)c.Latitude.Value : fallbackLat,
                    lng = c.Longitude.HasValue ? (double)c.Longitude.Value : fallbackLng,
                    desc = c.Description ?? c.LocationSector ?? ""
                };
            }).ToList();

            CasesGeoJson = JsonConvert.SerializeObject(payload);
        }
    }
}