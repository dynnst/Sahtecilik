namespace Sahtecilik.Migrations
{
    using System;
    using System.Data.Entity.Migrations;
    
    public partial class AddWatermarkMicroPrint : DbMigration
    {
        public override void Up()
        {
            AddColumn("dbo.ReferenceDocuments", "WatermarkImagePath", c => c.String());
            AddColumn("dbo.ReferenceDocuments", "MicroPrintImagePath", c => c.String());
        }
        
        public override void Down()
        {
            DropColumn("dbo.ReferenceDocuments", "MicroPrintImagePath");
            DropColumn("dbo.ReferenceDocuments", "WatermarkImagePath");
        }
    }
}
