using System;
using System.Configuration;
using System.Data.Entity;
using System.Text.RegularExpressions;
using Sahtecilik.Models;

namespace Sahtecilik.Data
{
    public class CezaDbContext : DbContext
    {
        public CezaDbContext() : base(ResolveConnectionString())
        {
            Database.SetInitializer<CezaDbContext>(null);
        }

        private static string ResolveConnectionString()
        {
            try
            {
                // 1. Web.config içinde "CezaDbContext" tanımlıysa onu kullan
                var cezaSetting = ConfigurationManager.ConnectionStrings["CezaDbContext"];
                if (cezaSetting != null && !string.IsNullOrWhiteSpace(cezaSetting.ConnectionString))
                {
                    return "name=CezaDbContext";
                }

                // 2. Eğer "GZPEGM1" (EntityClient biçiminde) tanımlıysa içindeki ADO.NET SQL connection string'ini çıkar
                var gzpegmSetting = ConfigurationManager.ConnectionStrings["GZPEGM1"];
                if (gzpegmSetting != null && !string.IsNullOrWhiteSpace(gzpegmSetting.ConnectionString))
                {
                    var match = Regex.Match(gzpegmSetting.ConnectionString, @"provider connection string=[""'](.*?)[""']", RegexOptions.IgnoreCase);
                    if (match.Success)
                    {
                        return match.Groups[1].Value;
                    }
                }
            }
            catch { }

            return "name=CezaDbContext";
        }

        public DbSet<E_User> E_Users { get; set; }
        public DbSet<E_Token> E_Tokens { get; set; }
    }
}