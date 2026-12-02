using System;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Web;
using System.Web.SessionState;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using Netra.DAL.Repositories;
using Netra.Security;

namespace Netra
{
    public class AIAssistantHandler : IHttpHandler, IReadOnlySessionState
    {
        private static readonly HttpClient SharedHttp = new HttpClient { Timeout = TimeSpan.FromSeconds(25) };

        private class PromptRequest
        {
            public string prompt { get; set; }
        }

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";

            if (context.Session == null || context.Session["UserId"] == null)
            {
                context.Response.StatusCode = 401;
                context.Response.Write(JsonConvert.SerializeObject(new { error = "Unauthorized" }));
                return;
            }

            int userId = Convert.ToInt32(context.Session["UserId"]);
            string body;
            using (var reader = new StreamReader(context.Request.InputStream))
            {
                body = reader.ReadToEnd();
            }

            var req = string.IsNullOrWhiteSpace(body) ? null : JsonConvert.DeserializeObject<PromptRequest>(body);
            string prompt = (req?.prompt ?? context.Request["prompt"] ?? string.Empty).Trim();
            if (string.IsNullOrEmpty(prompt))
            {
                context.Response.Write(JsonConvert.SerializeObject(new { reply = "Please enter an investigative query." }));
                return;
            }

            var caseRepo = new CaseRepository();
            var alertRepo = new AlertRepository();
            var personRepo = new PersonRepository();

            var kpis = caseRepo.GetDashboardKpis();
            var topCases = caseRepo.GetCases().Take(5).ToList();
            var matchedCases = caseRepo.GetCases(search: prompt).Take(5).ToList();
            var matchedPersons = personRepo.GetPersons(search: prompt).Take(5).ToList();
            var unreadAlerts = alertRepo.GetAlerts(unreadOnly: true).Take(4).ToList();

            var ctxBuilder = new StringBuilder();
            ctxBuilder.AppendLine($"NetraDB Live Snapshot ({DateTime.Now:yyyy-MM-dd HH:mm}):");
            ctxBuilder.AppendLine($"- Total Cases: {kpis["TotalCases"]} (Open: {kpis["OpenCases"]}, Closed: {kpis["ClosedCases"]}, High/Critical: {kpis["HighSeverityCases"]})");
            ctxBuilder.AppendLine($"- Persons Tracked: {kpis["TotalPersons"]} | Unread Alerts: {kpis["ActiveAlerts"]}");
            foreach (var c in topCases)
            {
                ctxBuilder.AppendLine($"- Case {c.CaseNumber}: {c.Title} [{c.CrimeType}, {c.Severity}, {c.District}, {c.StatusName}]");
            }

            string apiKey = ConfigurationManager.AppSettings["AIAssistantApiKey"];
            string endpoint = ConfigurationManager.AppSettings["AIAssistantEndpoint"];
            string model = ConfigurationManager.AppSettings["AIAssistantModel"] ?? "gpt-4o-mini";

            string replyText;
            string mode;

            if (!string.IsNullOrWhiteSpace(apiKey) && !string.IsNullOrWhiteSpace(endpoint))
            {
                try
                {
                    var payload = new
                    {
                        model,
                        messages = new object[]
                        {
                            new { role = "system", content = "You are NETRA Neural Intelligence Assistant. Answer concisely using the live SQL Server context below.\n" + ctxBuilder },
                            new { role = "user", content = prompt }
                        },
                        temperature = 0.2
                    };

                    using (var httpReq = new HttpRequestMessage(HttpMethod.Post, endpoint))
                    {
                        httpReq.Headers.Authorization = new AuthenticationHeaderValue("Bearer", apiKey);
                        httpReq.Content = new StringContent(JsonConvert.SerializeObject(payload), Encoding.UTF8, "application/json");
                        var httpResp = SharedHttp.SendAsync(httpReq).GetAwaiter().GetResult();
                        string respBody = httpResp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                        var parsed = JObject.Parse(respBody);
                        replyText = parsed["choices"]?[0]?["message"]?["content"]?.ToString() ?? BuildFallbackBriefing(prompt, kpis, topCases, matchedCases, matchedPersons, unreadAlerts);
                        mode = "LLM + Live NetraDB Context";
                    }
                }
                catch (Exception ex)
                {
                    replyText = BuildFallbackBriefing(prompt, kpis, topCases, matchedCases, matchedPersons, unreadAlerts) + $"\n\n(Note: External LLM endpoint returned an error: {ex.Message})";
                    mode = "Live NetraDB Fallback";
                }
            }
            else
            {
                replyText = BuildFallbackBriefing(prompt, kpis, topCases, matchedCases, matchedPersons, unreadAlerts);
                mode = "Live NetraDB Summary Mode (Configure AIAssistantApiKey in Web.config for external LLM)";
            }

            AuditService.Log(userId, "AI_ASSISTANT_QUERY", "AI Assistant", $"Query: '{(prompt.Length > 80 ? prompt.Substring(0, 80) + "..." : prompt)}'", context.Request);
            context.Response.Write(JsonConvert.SerializeObject(new { reply = replyText, mode }));
        }

        private static string BuildFallbackBriefing(
            string prompt,
            System.Collections.Generic.Dictionary<string, int> kpis,
            System.Collections.Generic.List<Netra.DAL.Models.CrimeCase> topCases,
            System.Collections.Generic.List<Netra.DAL.Models.CrimeCase> matchedCases,
            System.Collections.Generic.List<Netra.DAL.Models.Person> matchedPersons,
            System.Collections.Generic.List<Netra.DAL.Models.Alert> unreadAlerts)
        {
            var sb = new StringBuilder();
            sb.AppendLine($"NETRA LIVE INTELLIGENCE BRIEFING — Query: \"{prompt}\"");
            sb.AppendLine($"• Operational Totals: {kpis["TotalCases"]} total cases ({kpis["OpenCases"]} open, {kpis["HighSeverityCases"]} Critical/High), {kpis["TotalPersons"]} tracked persons, {kpis["ActiveAlerts"]} unread alerts.");

            if (matchedCases.Any())
            {
                sb.AppendLine("\nMatching Cases in NetraDB:");
                foreach (var c in matchedCases)
                    sb.AppendLine($"  - {c.CaseNumber}: {c.Title} ({c.CrimeType} | {c.Severity} | {c.District})");
            }
            else if (topCases.Any())
            {
                sb.AppendLine("\nRecent Priority Cases:");
                foreach (var c in topCases.Take(3))
                    sb.AppendLine($"  - {c.CaseNumber}: {c.Title} ({c.CrimeType} | {c.Severity} | {c.StatusName})");
            }

            if (matchedPersons.Any())
            {
                sb.AppendLine("\nMatching Persons of Interest:");
                foreach (var p in matchedPersons)
                    sb.AppendLine($"  - {p.FullName} (Risk: {p.RiskLevel}, Location: {p.LastKnownLocation ?? "Unknown"})");
            }

            if (unreadAlerts.Any())
            {
                sb.AppendLine("\nActive Unread Alerts:");
                foreach (var a in unreadAlerts)
                    sb.AppendLine($"  - [{a.Severity}] {a.Title} ({a.Sector})");
            }

            return sb.ToString();
        }

        public bool IsReusable => false;
    }
}
