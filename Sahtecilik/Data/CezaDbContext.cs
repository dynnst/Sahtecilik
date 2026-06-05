using System.Data.Entity;
using Sahtecilik.Models;

namespace Sahtecilik.Data
{
    public class CezaDbContext : DbContext
    {
        // "CezaDbContext" ismi Web.config'deki connectionString name ile birebir aynı olmalıdır
        public CezaDbContext() : base("name=CezaDbContext")
        {
            // Veritabanı oluşturma veya migration işlemlerini bu context için devre dışı bırakıyoruz
            Database.SetInitializer<CezaDbContext>(null);
        }

        public DbSet<E_User> E_Users { get; set; }
    }
}