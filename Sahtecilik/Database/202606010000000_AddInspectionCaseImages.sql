/*
    Sahtecilik - InspectionCaseImages schema update
    Safe to run more than once. Existing tables and data are not modified.
*/

IF OBJECT_ID(N'dbo.InspectionCaseImages', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[InspectionCaseImages]
    (
        [Id]              INT IDENTITY(1,1) NOT NULL,
        [InspectionCaseId] INT NOT NULL,
        [LayerKey]        NVARCHAR(100) NOT NULL,
        [LayerName]       NVARCHAR(150) NOT NULL,
        [ImagePath]       NVARCHAR(500) NOT NULL,
        [Width]           INT NOT NULL CONSTRAINT [DF_InspectionCaseImages_Width] DEFAULT (0),
        [Height]          INT NOT NULL CONSTRAINT [DF_InspectionCaseImages_Height] DEFAULT (0),
        [CreatedAt]       DATETIME NOT NULL CONSTRAINT [DF_InspectionCaseImages_CreatedAt] DEFAULT (GETDATE()),
        CONSTRAINT [PK_InspectionCaseImages] PRIMARY KEY CLUSTERED ([Id]),
        CONSTRAINT [FK_InspectionCaseImages_InspectionCases]
            FOREIGN KEY ([InspectionCaseId]) REFERENCES [dbo].[InspectionCases] ([Id])
            ON DELETE CASCADE
    );

    CREATE NONCLUSTERED INDEX [IX_InspectionCaseImages_InspectionCaseId]
        ON [dbo].[InspectionCaseImages] ([InspectionCaseId]);
END
GO
