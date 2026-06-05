namespace Sahtecilik.Migrations
{
    using System;
    using System.Data.Entity.Migrations;
    
    public partial class InitialCreate : DbMigration
    {
        public override void Up()
        {
            CreateTable(
                "dbo.DocumentRegions",
                c => new
                    {
                        Id = c.Int(nullable: false, identity: true),
                        ReferenceDocumentId = c.Int(nullable: false),
                        RegionType = c.Int(nullable: false),
                        X = c.Int(nullable: false),
                        Y = c.Int(nullable: false),
                        Width = c.Int(nullable: false),
                        Height = c.Int(nullable: false),
                    })
                .PrimaryKey(t => t.Id)
                .ForeignKey("dbo.ReferenceDocuments", t => t.ReferenceDocumentId, cascadeDelete: true)
                .Index(t => t.ReferenceDocumentId);
            
            CreateTable(
                "dbo.ReferenceDocuments",
                c => new
                    {
                        Id = c.Int(nullable: false, identity: true),
                        DocumentType = c.String(nullable: false, maxLength: 100),
                        Country = c.String(nullable: false, maxLength: 100),
                        Description = c.String(maxLength: 500),
                        VisibleImagePath = c.String(),
                        UvImagePath = c.String(),
                        IrImagePath = c.String(),
                        CreatedAt = c.DateTime(nullable: false),
                    })
                .PrimaryKey(t => t.Id);
            
            CreateTable(
                "dbo.InspectionCases",
                c => new
                    {
                        Id = c.Int(nullable: false, identity: true),
                        ReferenceDocumentId = c.Int(nullable: false),
                        SubmittedImagePath = c.String(nullable: false),
                        Decision = c.Int(),
                        OperatorNote = c.String(maxLength: 1000),
                        InspectedAt = c.DateTime(nullable: false),
                        OperatorName = c.String(maxLength: 200),
                    })
                .PrimaryKey(t => t.Id)
                .ForeignKey("dbo.ReferenceDocuments", t => t.ReferenceDocumentId)
                .Index(t => t.ReferenceDocumentId);
            
        }
        
        public override void Down()
        {
            DropForeignKey("dbo.DocumentRegions", "ReferenceDocumentId", "dbo.ReferenceDocuments");
            DropForeignKey("dbo.InspectionCases", "ReferenceDocumentId", "dbo.ReferenceDocuments");
            DropIndex("dbo.InspectionCases", new[] { "ReferenceDocumentId" });
            DropIndex("dbo.DocumentRegions", new[] { "ReferenceDocumentId" });
            DropTable("dbo.InspectionCases");
            DropTable("dbo.ReferenceDocuments");
            DropTable("dbo.DocumentRegions");
        }
    }
}
