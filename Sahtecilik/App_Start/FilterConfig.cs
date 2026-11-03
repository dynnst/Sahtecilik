using System;
using System.IO;
using System.Text;
using System.Web;
using System.Web.Mvc;

namespace Sahtecilik
{
    public class AppHandleErrorAttribute : HandleErrorAttribute
    {
        public override void OnException(ExceptionContext filterContext)
        {
            if (filterContext != null && filterContext.Exception != null)
            {
                var ex = filterContext.Exception;
                try
                {
                    var logDir = HttpContext.Current?.Server?.MapPath("~/App_Data/Logs");
                    if (!string.IsNullOrEmpty(logDir))
                    {
                        if (!Directory.Exists(logDir)) Directory.CreateDirectory(logDir);
                        var logPath = Path.Combine(logDir, "error_log.txt");
                        var sb = new StringBuilder();
                        sb.AppendLine("================================================================================");
                        sb.AppendLine($"[ZAMAN]: {DateTime.Now:yyyy-MM-dd HH:mm:ss}");
                        sb.AppendLine($"[URL]: {filterContext.HttpContext.Request?.HttpMethod} {filterContext.HttpContext.Request?.RawUrl}");
                        sb.AppendLine($"[IP]: {filterContext.HttpContext.Request?.UserHostAddress}");
                        sb.AppendLine($"[KONTROLÖR/EYLEM]: {filterContext.RouteData?.Values["controller"]}/{filterContext.RouteData?.Values["action"]}");
                        sb.AppendLine($"[HATA]: {ex.GetType().FullName} - {ex.Message}");
                        if (ex.InnerException != null)
                        {
                            sb.AppendLine($"[İÇ HATA]: {ex.InnerException.GetType().FullName} - {ex.InnerException.Message}");
                        }
                        sb.AppendLine("[STACK TRACE]:");
                        sb.AppendLine(ex.ToString());
                        sb.AppendLine();
                        File.AppendAllText(logPath, sb.ToString(), Encoding.UTF8);
                    }
                }
                catch { }

                try
                {
                    if (filterContext.Controller != null)
                    {
                        filterContext.Controller.ViewBag.ErrorMessage = ex.Message;
                        filterContext.Controller.ViewBag.ErrorDetails = ex.ToString();
                    }
                    if (filterContext.HttpContext.Session != null)
                    {
                        filterContext.HttpContext.Session["LastError"] = ex;
                    }
                }
                catch { }
            }

            base.OnException(filterContext);
        }
    }

    public class FilterConfig
    {
        public static void RegisterGlobalFilters(GlobalFilterCollection filters)
        {
            filters.Add(new AppHandleErrorAttribute());

            // Giriş yapmayanları otomatik olarak Login sayfasına yönlendirir
            filters.Add(new AuthorizeAttribute());
        }
    }
}
