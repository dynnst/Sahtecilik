namespace Sahtecilik.Migrations
{
    using System;
    using System.Data.Entity;
    using System.Data.Entity.Migrations;
    using System.Linq;

    internal sealed class Configuration : DbMigrationsConfiguration<Sahtecilik.Data.AppDbContext>
    {
        public Configuration()
        {
            // Allow automatic migrations so the application can update the database
            // schema to match the current model at startup during development.
            AutomaticMigrationsEnabled = true;
            // Permit automatic migrations that may cause data loss. This is useful
            // during development but should be avoided in production.
            AutomaticMigrationDataLossAllowed = true;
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
