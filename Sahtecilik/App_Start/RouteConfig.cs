using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using System.Web.Routing;

namespace Sahtecilik
{
    public class RouteConfig
    {
        public static void RegisterRoutes(RouteCollection routes)
        {
            routes.IgnoreRoute("{resource}.axd/{*pathInfo}");

            routes.MapRoute(
                name: "Uploads",
                url: "Uploads/{*pathInfo}",
                defaults: new { controller = "Uploads", action = "File" }
            );

            routes.MapRoute(
                name: "UploadedFile",
                url: "UploadedFile/{*pathInfo}",
                defaults: new { controller = "Uploads", action = "File" }
            );

            routes.MapRoute(
                name: "Default",
                url: "{controller}/{action}/{id}",
                defaults: new { controller = "Home", action = "Index", id = UrlParameter.Optional }
            );
        }
    }
}
