-- Chạy trên NODE_BAC (DB: BDS_MienBac)
USE BDS_MienBac;
GO

IF OBJECT_ID(N'dbo.Sync_Audit_Log', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Sync_Audit_Log (
        SyncId INT IDENTITY(1,1) PRIMARY KEY,
        SourceNode SYSNAME NOT NULL,
        TargetTable SYSNAME NOT NULL,
        RowCountSynced INT NOT NULL,
        Status NVARCHAR(20) NOT NULL,
        SyncedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
    );
END
GO
