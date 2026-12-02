using System;

namespace Netra.DAL.Models
{
    public class Person
    {
        public int PersonID { get; set; }
        public string FullName { get; set; }
        public string Alias { get; set; }
        public string NationalID { get; set; }
        public string Gender { get; set; }
        public DateTime? DateOfBirth { get; set; }
        public string RiskLevel { get; set; }
        public string PhotoPath { get; set; }
        public string LastKnownLocation { get; set; }
        public string Notes { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
