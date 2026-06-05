namespace Sahtecilik.Migrations
{
    using System;
    using System.Data.Entity.Migrations;
    
    public partial class AddCreatedByToRefDoc : DbMigration
    {
        public override void Up()
        {
            AddColumn("dbo.ReferenceDocuments", "CreatedBy", c => c.String(maxLength: 200));
        }
        
        public override void Down()
        {
            DropColumn("dbo.ReferenceDocuments", "CreatedBy");
        }
    }
}
