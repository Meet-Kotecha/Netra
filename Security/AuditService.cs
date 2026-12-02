using System.Web;
using Netra.DAL.Repositories;

namespace Netra.Security
{
    public static class AuditService
    {
        public static void Log(int? userId, string action, string module, string details, HttpRequest request = null)
        {
            try
            {
                string ip = GetClientIp(request ?? HttpContext.Current?.Request);
                var repo = new AuditRepository();
                repo.InsertLog(userId, action, module, ip, details);
            }
            catch
            {
                // Avoid crashing user flows if audit table write fails transiently
            }
        }

        public static string GetClientIp(HttpRequest request)
        {
            if (request == null) return "127.0.0.1";
            string forwarded = request.ServerVariables["HTTP_X_FORWARDED_FOR"];
            if (!string.IsNullOrWhiteSpace(forwarded))
            {
                return forwarded.Split(',')[0].Trim();
            }
            string addr = request.UserHostAddress;
            return string.IsNullOrWhiteSpace(addr) || addr == "::1" ? "127.0.0.1" : addr;
        }
    }
}
