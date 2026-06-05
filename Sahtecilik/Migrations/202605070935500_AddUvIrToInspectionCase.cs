namespace Sahtecilik.Migrations
{
    using System;
    using System.Data.Entity.Migrations;
    
    public partial class AddUvIrToInspectionCase : DbMigration
    {
        public override void Up()
        {
            AddColumn("dbo.InspectionCases", "SubmittedUvImagePath", c => c.String());
            AddColumn("dbo.InspectionCases", "SubmittedIrImagePath", c => c.String());
            AddColumn("dbo.InspectionCases", "ImageSource", c => c.String(maxLength: 50));
        }
        
        public override void Down()
        {
            DropColumn("dbo.InspectionCases", "ImageSource");
            DropColumn("dbo.InspectionCases", "SubmittedIrImagePath");
            DropColumn("dbo.InspectionCases", "SubmittedUvImagePath");
        }
    }
}
