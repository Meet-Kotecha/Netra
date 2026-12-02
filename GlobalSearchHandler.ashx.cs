using System;
using System.Linq;
using System.Web;
using System.Web.SessionState;
using Newtonsoft.Json;
using Netra.DAL.Repositories;

namespace Netra
{
    public class GlobalSearchHandler : IHttpHandler, IReadOnlySessionState
    {
        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";

            if (context.Session == null || context.Session["UserId"] == null)
            {
                context.Response.StatusCode = 401;
                context.Response.Write("{\"error\":\"Unauthorized\"}");
                return;
            }

            string q = (context.Request.QueryString["q"] ?? string.Empty).Trim();
            if (q.Length < 1)
            {
                context.Response.Write("{\"cases\":[],\"persons\":[]}");
                return;
            }

            var caseRepo = new CaseRepository();
            var personRepo = new PersonRepository();

            var cases = caseRepo.GetCases(search: q).Take(6).Select(c => new
            {
                id = c.CaseID,
                caseNumber = c.CaseNumber,
                title = c.Title,
                severity = c.Severity,
                crimeType = c.CrimeType,
                url = "CrimeCases.aspx?q=" + HttpUtility.UrlEncode(c.CaseNumber)
            }).ToList();

            var persons = personRepo.GetPersons(search: q).Take(6).Select(p => new
            {
                id = p.PersonID,
                fullName = p.FullName,
                alias = p.Alias,
                riskLevel = p.RiskLevel,
                url = "PersonProfile.aspx?id=" + p.PersonID
            }).ToList();

            context.Response.Write(JsonConvert.SerializeObject(new { cases, persons }));
        }

        public bool IsReusable => false;
    }
}
