using System;

namespace Netra.DAL.Models
{
    public class BulkDataImport
    {
        public int ImportID { get; set; }
        public string FileName { get; set; }
        public string FileType { get; set; }
        public int TotalRecords { get; set; }
        public int SuccessfulRecords { get; set; }
        public int FailedRecords { get; set; }
        public string Status { get; set; }
        public int UploadedBy { get; set; }
        public string UploadedByName { get; set; }
        public DateTime UploadedAt { get; set; }
    }
}
