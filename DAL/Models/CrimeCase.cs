using System;

namespace Netra.DAL.Models
{
    public class CrimeCase
    {
        public int CaseID { get; set; }
        public string CaseNumber { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public string CrimeType { get; set; }
        public string Severity { get; set; }
        public int StatusID { get; set; }
        public string StatusName { get; set; }
        public string District { get; set; }
        public string LocationSector { get; set; }
        public decimal? Latitude { get; set; }
        public decimal? Longitude { get; set; }
        public DateTime IncidentDate { get; set; }
        public int? AssignedOfficerID { get; set; }
        public string AssignedOfficerName { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
    }
}
