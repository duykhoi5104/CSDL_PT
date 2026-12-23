-- Chạy trên DESKTOP-FOLK8QA (DB: BDS_TrungTam) để đồng bộ danh mục/bản ghi mới sang 2 node
CREATE OR ALTER PROCEDURE dbo.usp_DongBo_PhanManh_Tu_TrungTam
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CntBac INT = 0, @CntNam INT = 0;

    INSERT INTO LINK_NODE_BAC.BDS_MienBac.dbo.BatDongSan_Bac
    SELECT s.*
    FROM BDS_MienBac.dbo.BatDongSan_Bac s
    WHERE NOT EXISTS (
        SELECT 1 FROM LINK_NODE_BAC.BDS_MienBac.dbo.BatDongSan_Bac t WHERE t.MaBDS = s.MaBDS
    );
    SET @CntBac = @@ROWCOUNT;

    INSERT INTO LINK_NODE_NAM.BDS_MienNam.dbo.BatDongSan_Nam
    SELECT s.*
    FROM BDS_MienNam.dbo.BatDongSan_Nam s
    WHERE NOT EXISTS (
        SELECT 1 FROM LINK_NODE_NAM.BDS_MienNam.dbo.BatDongSan_Nam t WHERE t.MaBDS = s.MaBDS
    );
    SET @CntNam = @@ROWCOUNT;

    INSERT INTO BDS_TrungTam.dbo.Sync_Audit_Log (SourceNode, TargetTable, RowCountSynced, Status)
    VALUES
        (@@SERVERNAME, N'LINK_NODE_BAC.BDS_MienBac.dbo.BatDongSan_Bac', @CntBac, N'OK'),
        (@@SERVERNAME, N'LINK_NODE_NAM.BDS_MienNam.dbo.BatDongSan_Nam', @CntNam, N'OK');
END
GO
