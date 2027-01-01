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

        private static readonly object HomeSlideSchemaLock = new object();
        private static bool _homeSlidesReady;

        /// <summary>
        /// Duyuru tablosunu ilk kullanımda oluşturur. Son şema anlık görüntüsü bu tabloyu
        /// içermediği için başlangıçta eksik kalmasın diye sorgu idempotent tutulur.
        /// </summary>
        public void EnsureHomeSlides()
        {
            if (_homeSlidesReady) return;

            lock (HomeSlideSchemaLock)
            {
                if (_homeSlidesReady) return;

                Database.ExecuteSqlCommand(@"
IF OBJECT_ID(N'dbo.HomeSlides', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.HomeSlides (
        Id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_dbo_HomeSlides PRIMARY KEY,
        Title NVARCHAR(160) NOT NULL,
        Summary NVARCHAR(500) NOT NULL,
        Body NVARCHAR(MAX) NULL,
        ImagePath NVARCHAR(500) NULL,
        LinkUrl NVARCHAR(500) NULL,
        IsPublished BIT NOT NULL,
        SortOrder INT NOT NULL,
        PublishedAt DATETIME NOT NULL,
        CreatedAt DATETIME NOT NULL,
        CreatedBy NVARCHAR(120) NULL
    );
    CREATE INDEX IX_HomeSlides_Published ON dbo.HomeSlides (IsPublished, SortOrder, PublishedAt);
END");

                var count = Database.SqlQuery<int>("SELECT COUNT(*) FROM dbo.HomeSlides").FirstOrDefault();
                if (count == 0)
                {
                    var now = DateTime.Now;
                    SeedSlide(
                        "Beş spektral katman tek masada",
                        "Görünür, UV, kızılötesi, filigran ve mikro yazı katmanları aynı iş istasyonunda karşılaştırılır.",
                        "İnceleme akışı referans belgeyi ve şüpheli belgeyi spektral katmanlarına ayırır. Eksik katmanlar kart üzerinde ayrı işaretlenir; karar, yalnızca görünen ışığa bırakılmaz.",
                        1, now);
                    SeedSlide(
                        "Kapalı ağda duyuru ve inceleme",
                        "Anasayfa, giriş ve belge incelemesi dış bağlantı olmadan yerel veriyle sürer.",
                        "Duyuru görselleri ve metinleri sunucu üzerindeki veritabanında tutulur. Slider uzak bir haber servisine bağlanmaz; içerik yönetim ekranından yayınlanır.",
                        2, now);
                    SeedSlide(
                        "MRZ kontrolü ve referans kütüphanesi",
                        "Kontrol hanesi doğrulaması ile son eklenen referans belgeler anasayfadan izlenir.",
                        "Kütüphaneye eklenen pasaport ve kimlik kayıtları anasayfadaki vitrinde görünür. Yeni bir duyuru, sıra numarası ve yayın tarihiyle sliderın başına alınabilir.",
                        3, now);
                }

                _homeSlidesReady = true;
            }
        }

        private void SeedSlide(string title, string summary, string body, int sortOrder, DateTime now)
        {
            Database.ExecuteSqlCommand(
                @"INSERT INTO dbo.HomeSlides
                    (Title, Summary, Body, ImagePath, LinkUrl, IsPublished, SortOrder, PublishedAt, CreatedAt, CreatedBy)
                  VALUES (@p0, @p1, @p2, NULL, NULL, 1, @p3, @p4, @p5, @p6)",
                title, summary, body, sortOrder, now, now, "Sistem");
        }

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
