using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.Mvc;
using System.Web.Optimization;
using System.Web.Routing;
using System.Web.Security;
using System.Data.Entity;
using Sahtecilik.Data;
using Sahtecilik.Migrations;

namespace Sahtecilik
{
    public class MvcApplication : System.Web.HttpApplication
    {
        protected void Application_Start()
        {
            // Ensure |DataDirectory| resolves to the App_Data folder so LocalDB AttachDbFilename works
            AppDomain.CurrentDomain.SetData("DataDirectory", Server.MapPath("~/App_Data"));

            // Apply pending EF Code-First migrations at startup so the database schema
            // matches the current model. This avoids the "model backing the context has changed" error
            // during development. In production consider applying migrations explicitly.
            try
            {
                Database.SetInitializer(new MigrateDatabaseToLatestVersion<AppDbContext, Sahtecilik.Migrations.Configuration>());
                using (var db = new AppDbContext())
                {
                    db.Database.Initialize(false);
                }
            }
            catch
            {
                Database.SetInitializer<AppDbContext>(null);
            }

            AreaRegistration.RegisterAllAreas();
            FilterConfig.RegisterGlobalFilters(GlobalFilters.Filters);
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);

            // Güvenlik protokolleri ve Polnet iç ağ SSL yapılandırması
            Services.ReferenceScraperService.ConfigureSecurityProtocols();
        }

        protected void Application_Error(object sender, EventArgs e)
        {
            var ex = Server.GetLastError();
            if (ex == null) return;

            // Anti-Forgery token mismatch occurs when AppDomain restarts or user resubmits stale form
            if (ex is HttpAntiForgeryException)
            {
                Server.ClearError();
                Response.Clear();
                string returnUrl = Request.UrlReferrer != null ? Request.UrlReferrer.PathAndQuery : "~/ReferenceDocument/Index";
                Response.Redirect(returnUrl);
                return;
            }

            try
            {
                var logDir = Server.MapPath("~/App_Data/Logs");
                if (!Directory.Exists(logDir)) Directory.CreateDirectory(logDir);

                var logPath = Path.Combine(logDir, "error_log.txt");
                var sb = new StringBuilder();
                sb.AppendLine("================================================================================");
                sb.AppendLine($"[ZAMAN]: {DateTime.Now:yyyy-MM-dd HH:mm:ss}");
                sb.AppendLine($"[URL]: {Request?.HttpMethod} {Request?.RawUrl}");
                sb.AppendLine($"[IP]: {Request?.UserHostAddress}");
                sb.AppendLine($"[HATA]: {ex.GetType().FullName} - {ex.Message}");
                if (ex.InnerException != null)
                {
                    sb.AppendLine($"[İÇ HATA]: {ex.InnerException.GetType().FullName} - {ex.InnerException.Message}");
                }
                sb.AppendLine("[STACK TRACE]:");
                sb.AppendLine(ex.ToString());
                sb.AppendLine();

                File.AppendAllText(logPath, sb.ToString(), Encoding.UTF8);

                HttpContext.Current.Items["LastError"] = ex;
                try { Session["LastError"] = ex; } catch { }
            }
            catch { }
        }

        // Rol bilgisini authentication cookie'sinden çıkart
        protected void Application_PostAuthenticateRequest(Object sender, EventArgs e)
        {
            if (Request.IsAuthenticated)
            {
                var authCookie = Request.Cookies[FormsAuthentication.FormsCookieName];
                if (authCookie != null && !string.IsNullOrEmpty(authCookie.Value))
                {
                    try
                    {
                        var authTicket = FormsAuthentication.Decrypt(authCookie.Value);
                        if (authTicket != null)
                        {
                            var roles = authTicket.UserData.Split(',');
                            var principal = new System.Security.Principal.GenericPrincipal(
                                new System.Security.Principal.GenericIdentity(authTicket.Name),
                                roles
                            );

                            Context.User = principal;
                            System.Threading.Thread.CurrentPrincipal = principal;
                        }
                    }
                    catch
                    {
                        // Cookie decrypt hatası durumunda - sessizce devam et
                    }
                }
            }
        }
    }
}
