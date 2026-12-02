using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web.UI.WebControls;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public partial class ImageInvestigation : BaseAuthenticatedPage
    {
        private static readonly string[] AllowedExtensions = { ".jpg", ".jpeg", ".png", ".bmp", ".gif" };

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var caseRepo = new CaseRepository();
                ddlCaseLink.Items.Clear();
                ddlCaseLink.Items.Add(new ListItem("— Do not attach to a case —", "0"));
                foreach (var c in caseRepo.GetCases())
                {
                    ddlCaseLink.Items.Add(new ListItem($"{c.CaseNumber} — {c.Title}", c.CaseID.ToString()));
                }
            }
        }

        protected void btnAnalyzeImage_Click(object sender, EventArgs e)
        {
            if (!fuImage.HasFile)
            {
                ShowMessage("Please choose an image file to analyze.", isError: true);
                return;
            }

            string ext = (Path.GetExtension(fuImage.FileName) ?? "").ToLowerInvariant();
            if (!AllowedExtensions.Contains(ext))
            {
                ShowMessage("Unsupported file format. Upload .jpg, .jpeg, .png, .bmp, or .gif.", isError: true);
                return;
            }

            byte[] fileBytes = fuImage.FileBytes;
            string sha256Hex;
            using (var sha = SHA256.Create())
            {
                sha256Hex = BitConverter.ToString(sha.ComputeHash(fileBytes)).Replace("-", "").ToLowerInvariant();
            }

            string uploadsDir = Server.MapPath("~/App_Data/Uploads");
            Directory.CreateDirectory(uploadsDir);
            string storedName = $"IMG_{DateTime.Now:yyyyMMddHHmmss}_{Path.GetFileName(fuImage.FileName)}";
            File.WriteAllBytes(Path.Combine(uploadsDir, storedName), fileBytes);

            string widthHeight = "Unknown";
            string camera = "Not present in EXIF";
            string exifTime = "Not present in EXIF";
            string exifGps = "Not present in EXIF";

            try
            {
                using (var ms = new MemoryStream(fileBytes))
                using (var img = System.Drawing.Image.FromStream(ms))
                {
                    widthHeight = $"{img.Width} × {img.Height} px ({ext.TrimStart('.').ToUpperInvariant()})";

                    string make = ReadAsciiProperty(img, 0x010F);
                    string model = ReadAsciiProperty(img, 0x0110);
                    if (!string.IsNullOrWhiteSpace(make) || !string.IsNullOrWhiteSpace(model))
                    {
                        camera = $"{make} {model}".Trim();
                    }

                    string dtOrig = ReadAsciiProperty(img, 0x9003) ?? ReadAsciiProperty(img, 0x0132);
                    if (!string.IsNullOrWhiteSpace(dtOrig))
                    {
                        exifTime = dtOrig;
                    }

                    double? lat = ReadGpsCoordinate(img, 0x0002, 0x0001);
                    double? lng = ReadGpsCoordinate(img, 0x0004, 0x0003);
                    if (lat.HasValue && lng.HasValue)
                    {
                        exifGps = $"{lat.Value:F6}, {lng.Value:F6}";
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Invalid or corrupted image stream: " + ex.Message, isError: true);
                return;
            }

            string mime = ext == ".png" ? "image/png" : (ext == ".gif" ? "image/gif" : (ext == ".bmp" ? "image/bmp" : "image/jpeg"));
            imgPreview.ImageUrl = $"data:{mime};base64,{Convert.ToBase64String(fileBytes)}";

            lblFileName.Text = storedName;
            lblFileSize.Text = $"{fileBytes.Length:N0} bytes";
            lblDimensions.Text = widthHeight;
            lblSha256.Text = sha256Hex.Substring(0, 32) + "...";
            lblCamera.Text = camera;
            lblExifTime.Text = exifTime;
            lblExifGps.Text = exifGps;

            pnlPlaceholder.Visible = false;
            pnlResults.Visible = true;

            if (int.TryParse(ddlCaseLink.SelectedValue, out int caseId) && caseId > 0)
            {
                var caseRepo = new CaseRepository();
                string summary = $"[IMAGE FORENSICS] File={storedName}, Size={widthHeight}, SHA256={sha256Hex}, Camera={camera}, Timestamp={exifTime}, GPS={exifGps}. Notes: {txtForensicNotes.Text.Trim()}";
                caseRepo.AddCaseNote(caseId, CurrentUserId, summary);
            }

            AuditService.Log(CurrentUserId, "IMAGE_ANALYZED", "Image Investigation", $"Analyzed '{storedName}' ({widthHeight}), CaseID={ddlCaseLink.SelectedValue}.", Request);
            ShowMessage($"Forensic analysis complete for '{fuImage.FileName}'.", isError: false);
        }

        private static string ReadAsciiProperty(System.Drawing.Image img, int propId)
        {
            if (!img.PropertyIdList.Contains(propId)) return null;
            var item = img.GetPropertyItem(propId);
            if (item?.Value == null) return null;
            return Encoding.ASCII.GetString(item.Value).Trim('\0', ' ');
        }

        private static double? ReadGpsCoordinate(System.Drawing.Image img, int coordPropId, int refPropId)
        {
            if (!img.PropertyIdList.Contains(coordPropId)) return null;
            PropertyItem item = img.GetPropertyItem(coordPropId);
            if (item?.Value == null || item.Value.Length < 24) return null;

            double degrees = ReadRational(item.Value, 0);
            double minutes = ReadRational(item.Value, 8);
            double seconds = ReadRational(item.Value, 16);
            double coord = degrees + (minutes / 60.0) + (seconds / 3600.0);

            string hemi = ReadAsciiProperty(img, refPropId);
            if (hemi == "S" || hemi == "W") coord = -coord;
            return coord;
        }

        private static double ReadRational(byte[] bytes, int offset)
        {
            uint num = BitConverter.ToUInt32(bytes, offset);
            uint den = BitConverter.ToUInt32(bytes, offset + 4);
            return den == 0 ? 0 : (double)num / den;
        }

        private void ShowMessage(string msg, bool isError)
        {
            lblStatus.Text = msg;
            lblStatus.Visible = true;
            lblStatus.Style["background"] = isError ? "rgba(239,68,68,0.12)" : "rgba(16,185,129,0.12)";
            lblStatus.Style["border-color"] = isError ? "rgba(239,68,68,0.35)" : "rgba(16,185,129,0.35)";
            lblStatus.Style["color"] = isError ? "#f87171" : "#34d399";
        }
    }
}