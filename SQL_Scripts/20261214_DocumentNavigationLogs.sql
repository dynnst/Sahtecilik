USE [PasaportDB];
GO

IF OBJECT_ID(N'dbo.DocumentNavigationLogs', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DocumentNavigationLogs
    (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_DocumentNavigationLogs PRIMARY KEY CLUSTERED,
        UserSicil nvarchar(200) NOT NULL,
        UserName nvarchar(200) NULL,
        FromDocumentId int NULL,
        FromDocumentTitle nvarchar(250) NULL,
        ToDocumentId int NOT NULL,
        ToDocumentTitle nvarchar(250) NOT NULL,
        EventType nvarchar(100) NOT NULL,
        OccurredAtUtc datetime NOT NULL,
        PagePath nvarchar(300) NULL
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_DocumentNavigationLogs_OccurredAtUtc'
      AND object_id = OBJECT_ID(N'dbo.DocumentNavigationLogs')
)
BEGIN
    CREATE INDEX IX_DocumentNavigationLogs_OccurredAtUtc
        ON dbo.DocumentNavigationLogs (OccurredAtUtc DESC);
END;
GO
