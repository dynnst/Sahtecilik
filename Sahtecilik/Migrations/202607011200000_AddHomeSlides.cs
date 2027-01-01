using System.Data.Entity.Migrations;

namespace Sahtecilik.Migrations
{
    public partial class AddHomeSlides : DbMigration
    {
        public override void Up()
        {
            Sql(@"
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
        }

        public override void Down()
        {
            Sql(@"
IF OBJECT_ID(N'dbo.HomeSlides', N'U') IS NOT NULL
    DROP TABLE dbo.HomeSlides;");
        }
    }
}
