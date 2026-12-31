namespace Sahtecilik.Migrations
{
    using System;
    using System.Data.Entity;
    using System.Data.Entity.Migrations;
    using System.Linq;

    public sealed class Configuration : DbMigrationsConfiguration<Sahtecilik.Data.AppDbContext>
    {
        public Configuration()
        {
            // The database may contain tables created by an older migration history.
            // Do not let EF generate a complete automatic migration at startup.
            // Schema changes must be applied explicitly and reviewed first.
            AutomaticMigrationsEnabled = false;
            AutomaticMigrationDataLossAllowed = false;
            ContextKey = "Sahtecilik.Data.AppDbContext";
        }

        protected override void Seed(Sahtecilik.Data.AppDbContext context)
        {
            //  This method will be called after migrating to the latest version.

            //  You can use the DbSet<T>.AddOrUpdate() helper extension method
            //  to avoid creating duplicate seed data.
        }
    }
}
