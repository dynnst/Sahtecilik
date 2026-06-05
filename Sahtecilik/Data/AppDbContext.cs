using System.Data.Entity;
using Sahtecilik.Models;

namespace Sahtecilik.Data
{
    public class AppDbContext : DbContext
    {
        public AppDbContext() : base("AppDbContext")
        {
        }

        public DbSet<ReferenceDocument> ReferenceDocuments { get; set; }
        public DbSet<DocumentRegion> DocumentRegions { get; set; }
        public DbSet<InspectionCase> InspectionCases { get; set; }

        protected override void OnModelCreating(DbModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            modelBuilder.Entity<ReferenceDocument>()
                .HasMany(r => r.Regions)
                .WithRequired(d => d.ReferenceDocument)
                .HasForeignKey(d => d.ReferenceDocumentId)
                .WillCascadeOnDelete(true);

            modelBuilder.Entity<ReferenceDocument>()
                .HasMany(r => r.InspectionCases)
                .WithRequired(i => i.ReferenceDocument)
                .HasForeignKey(i => i.ReferenceDocumentId)
                .WillCascadeOnDelete(false);
        }
    }
}
