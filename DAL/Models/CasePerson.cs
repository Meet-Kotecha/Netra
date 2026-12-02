using System;

namespace Netra.DAL.Models
{
    public class CasePerson
    {
        public int CasePersonID { get; set; }
        public int CaseID { get; set; }
        public string CaseNumber { get; set; }
        public string CaseTitle { get; set; }
        public string CaseSeverity { get; set; }
        public int PersonID { get; set; }
        public string PersonName { get; set; }
        public string RoleInCase { get; set; }
        public DateTime AddedAt { get; set; }
    }
}
