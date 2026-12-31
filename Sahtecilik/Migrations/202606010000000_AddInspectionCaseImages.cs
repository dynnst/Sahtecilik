using System.Data.Entity.Migrations;

namespace Sahtecilik.Migrations
{
    public partial class AddInspectionCaseImages : DbMigration
    {
        public override void Up()
        {
            CreateTable(
                "dbo.InspectionCaseImages",
                c => new
                {
                    Id = c.Int(nullable: false, identity: true),
                    InspectionCaseId = c.Int(nullable: false),
                    LayerKey = c.String(nullable: false, maxLength: 100),
                    LayerName = c.String(nullable: false, maxLength: 150),
                    ImagePath = c.String(nullable: false, maxLength: 500),
                    Width = c.Int(nullable: false),
                    Height = c.Int(nullable: false),
                    CreatedAt = c.DateTime(nullable: false),
                })
                .PrimaryKey(t => t.Id)
                .ForeignKey("dbo.InspectionCases", t => t.InspectionCaseId, cascadeDelete: true)
                .Index(t => t.InspectionCaseId);
        }

        public override void Down()
        {
            DropForeignKey("dbo.InspectionCaseImages", "InspectionCaseId", "dbo.InspectionCases");
            DropIndex("dbo.InspectionCaseImages", new[] { "InspectionCaseId" });
            DropTable("dbo.InspectionCaseImages");
        }
    }
}
