namespace Sahtecilik.Migrations
{
    using System;
    using System.Data.Entity.Migrations;
    
    public partial class AddInspectionWatermarkAndMicro : DbMigration
    {
        public override void Up()
        {
            AddColumn("dbo.InspectionCases", "SubmittedWatermarkImagePath", c => c.String());
            AddColumn("dbo.InspectionCases", "SubmittedMicroPrintImagePath", c => c.String());
        }
        
        public override void Down()
        {
            DropColumn("dbo.InspectionCases", "SubmittedMicroPrintImagePath");
            DropColumn("dbo.InspectionCases", "SubmittedWatermarkImagePath");
        }
    }
}
