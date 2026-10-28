using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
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

            // No third-party SDK path handling required.
        }

        // ? Rol bilgisini authentication cookie'sinden ��kart
        protected void Application_PostAuthenticateRequest(Object sender, EventArgs e)
        {
            // E�er kullan�c� authentication cookie'si varsa
            if (Request.IsAuthenticated)
            {
                var authCookie = Request.Cookies[FormsAuthentication.FormsCookieName];
                if (authCookie != null && !string.IsNullOrEmpty(authCookie.Value))
                {
                    try
                    {
                        // Cookie'yi decrypt et
                        var authTicket = FormsAuthentication.Decrypt(authCookie.Value);
                        if (authTicket != null)
                        {
                            // userData alan�ndan rol bilgisini al
                            var roles = authTicket.UserData.Split(',');
                            
                            // GenericPrincipal olu�tur ve rol bilgisini ekle
                            var principal = new System.Security.Principal.GenericPrincipal(
                                new System.Security.Principal.GenericIdentity(authTicket.Name),
                                roles
                            );

                            // Context'e ata
                            Context.User = principal;
                            System.Threading.Thread.CurrentPrincipal = principal;
                        }
                    }
                    catch
                    {
                        // Cookie decrypt hatas� durumunda - sessizce devam et
                    }
                }
            }
        }
    }
}

