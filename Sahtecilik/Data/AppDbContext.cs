using System;
using System.Data.Entity;
using System.Linq;
using Sahtecilik.Models;

namespace Sahtecilik.Data
{
    public class AppDbContext : DbContext
    {
        static AppDbContext()
        {
            Database.SetInitializer(new MigrateDatabaseToLatestVersion<AppDbContext, Sahtecilik.Migrations.Configuration>());
        }

        public AppDbContext() : base("AppDbContext")
        {
        }

        public AppDbContext(string nameOrConnectionString) : base(nameOrConnectionString)
        {
        }

        public DbSet<ReferenceDocument> ReferenceDocuments { get; set; }
        public DbSet<ReferenceDocumentImage> ReferenceDocumentImages { get; set; }
        public DbSet<DocumentRegion> DocumentRegions { get; set; }
        public DbSet<InspectionCase> InspectionCases { get; set; }
        public DbSet<InspectionCaseImage> InspectionCaseImages { get; set; }
        public DbSet<DocumentNavigationLog> DocumentNavigationLogs { get; set; }
        public DbSet<ForensicAuditLog> ForensicAuditLogs { get; set; }
        public DbSet<ForensicAnnotationSnapshot> ForensicAnnotationSnapshots { get; set; }
        public DbSet<HomeSlide> HomeSlides { get; set; }

        protected override void OnModelCreating(DbModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            modelBuilder.Entity<ReferenceDocument>()
                .HasMany(r => r.Regions)
                .WithRequired(d => d.ReferenceDocument)
                .HasForeignKey(d => d.ReferenceDocumentId)
                .WillCascadeOnDelete(true);

            modelBuilder.Entity<ReferenceDocument>()
                .HasMany(r => r.AdditionalImages)
                .WithRequired(i => i.ReferenceDocument)
                .HasForeignKey(i => i.ReferenceDocumentId)
                .WillCascadeOnDelete(true);

            modelBuilder.Entity<ReferenceDocument>()
                .HasMany(r => r.InspectionCases)
                .WithRequired(i => i.ReferenceDocument)
                .HasForeignKey(i => i.ReferenceDocumentId)
                .WillCascadeOnDelete(false);

            modelBuilder.Entity<InspectionCase>()
                .HasMany(i => i.AdditionalImages)
                .WithRequired(i => i.InspectionCase)
                .HasForeignKey(i => i.InspectionCaseId)
                .WillCascadeOnDelete(true);
        }
    }
}
