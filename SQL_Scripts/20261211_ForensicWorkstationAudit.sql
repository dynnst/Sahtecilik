USE [PasaportDB];
GO

IF OBJECT_ID(N'dbo.ForensicAuditLogs', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ForensicAuditLogs
    (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_ForensicAuditLogs PRIMARY KEY CLUSTERED,
        InspectionId int NOT NULL,
        UserSicil nvarchar(200) NOT NULL,
        SessionId nvarchar(200) NOT NULL,
        EventType nvarchar(50) NOT NULL,
        DocumentRef nvarchar(250) NULL,
        Details nvarchar(1000) NULL,
        OccurredAtUtc datetime NOT NULL
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_ForensicAuditLogs_Inspection_User_Time'
      AND object_id = OBJECT_ID(N'dbo.ForensicAuditLogs')
)
BEGIN
    CREATE INDEX IX_ForensicAuditLogs_Inspection_User_Time
        ON dbo.ForensicAuditLogs (InspectionId, UserSicil, OccurredAtUtc DESC);
END;
GO

IF OBJECT_ID(N'dbo.ForensicAnnotationSnapshots', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ForensicAnnotationSnapshots
    (
        Id int IDENTITY(1,1) NOT NULL CONSTRAINT PK_ForensicAnnotationSnapshots PRIMARY KEY CLUSTERED,
        InspectionId int NOT NULL,
        UserSicil nvarchar(200) NOT NULL,
        SessionId nvarchar(200) NOT NULL,
        PayloadJson nvarchar(max) NOT NULL,
        UpdatedAtUtc datetime NOT NULL
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_ForensicAnnotationSnapshots_Inspection_User_Session'
      AND object_id = OBJECT_ID(N'dbo.ForensicAnnotationSnapshots')
)
BEGIN
    CREATE UNIQUE INDEX IX_ForensicAnnotationSnapshots_Inspection_User_Session
        ON dbo.ForensicAnnotationSnapshots (InspectionId, UserSicil, SessionId);
END;
GO
