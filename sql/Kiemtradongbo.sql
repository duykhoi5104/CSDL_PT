--- Đối soát số lượng từng phân mảnh và view toàn quốc
USE BDS_TrungTam;
GO

SELECT N'NODE_BAC (BatDongSan_Bac)' AS Nguon, COUNT(*) AS SoDong
FROM LINK_NODE_BAC.BDS_MienBac.dbo.BatDongSan_Bac
UNION ALL
SELECT N'CENTRAL (BatDongSan_Trung)', COUNT(*)
FROM BDS_MienTrung.dbo.BatDongSan_Trung
UNION ALL
SELECT N'NODE_NAM (BatDongSan_Nam)', COUNT(*)
FROM LINK_NODE_NAM.BDS_MienNam.dbo.BatDongSan_Nam
UNION ALL
SELECT N'STAGING (BatDongSan_NhapTrungTam)', COUNT(*)
FROM dbo.BatDongSan_NhapTrungTam
UNION ALL
SELECT N'VIEW (vw_BatDongSan_ToanQuoc)', COUNT(*)
FROM dbo.vw_BatDongSan_ToanQuoc;

--- Kiểm tra lệch vùng và trùng khóa chính MaBDS
SELECT
    SUM(CASE WHEN MaVung <> 'BAC' THEN 1 ELSE 0 END) AS SaiVung_Bac
FROM LINK_NODE_BAC.BDS_MienBac.dbo.BatDongSan_Bac;

SELECT
    SUM(CASE WHEN MaVung <> 'NAM' THEN 1 ELSE 0 END) AS SaiVung_Nam
FROM LINK_NODE_NAM.BDS_MienNam.dbo.BatDongSan_Nam;

SELECT
    COUNT(*) AS TongDong_View,
    COUNT(DISTINCT MaBDS) AS MaBDS_DuyNhat
FROM dbo.vw_BatDongSan_ToanQuoc;

--- Kiểm tra nhật ký đồng bộ và các bản ghi push mới nhất
IF OBJECT_ID(N'dbo.Sync_Audit_Log', N'U') IS NOT NULL
    SELECT TOP (10) *
    FROM dbo.Sync_Audit_Log
    ORDER BY SyncId DESC;

SELECT MaVung, COUNT(*) AS SoDong_Staging
FROM dbo.BatDongSan_NhapTrungTam
GROUP BY MaVung;
