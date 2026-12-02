using System;

namespace Netra.DAL.Models
{
    public class PersonRelationship
    {
        public int RelationshipID { get; set; }
        public int Person1ID { get; set; }
        public string Person1Name { get; set; }
        public int Person2ID { get; set; }
        public string Person2Name { get; set; }
        public string RelationshipType { get; set; }
        public decimal StrengthScore { get; set; }
        public string Notes { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
