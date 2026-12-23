USE BDS_TrungTam;
GO
IF OBJECT_ID(N'dbo.BatDongSan_NhapTrungTam', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.BatDongSan_NhapTrungTam (
        MaBDS VARCHAR(20) NOT NULL PRIMARY KEY,
        MaVung VARCHAR(10) NOT NULL CHECK (MaVung IN ('BAC', 'TRUNG', 'NAM')),
        MaKhuVuc VARCHAR(20) NOT NULL,
        MaChuSoHuu VARCHAR(20) NOT NULL,
        LoaiBDS NVARCHAR(50) NOT NULL,
        DiaChi NVARCHAR(255) NOT NULL,
        DienTich DECIMAL(10,2) NOT NULL,
        GiaNiemYet DECIMAL(18,2) NOT NULL,
        TrangThai NVARCHAR(30) NOT NULL,
        NgayDang DATETIME2 NOT NULL DEFAULT SYSDATETIME()
    );
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_NhapTrungTam_PhanPhoi
ON dbo.BatDongSan_NhapTrungTam
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CntBac INT = 0, @CntNam INT = 0, @CntTrung INT = 0;

    -- 1. Đẩy dòng BAC sang NODE_BAC (chống trùng MaBDS)
    INSERT INTO LINK_NODE_BAC.BDS_MienBac.dbo.BatDongSan_Bac (
        MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang
    )
    SELECT i.MaBDS, i.MaVung, i.MaKhuVuc, i.MaChuSoHuu, i.LoaiBDS, i.DiaChi, i.DienTich, i.GiaNiemYet, i.TrangThai, i.NgayDang
    FROM inserted i
    WHERE i.MaVung = 'BAC'
      AND NOT EXISTS (
          SELECT 1 FROM LINK_NODE_BAC.BDS_MienBac.dbo.BatDongSan_Bac t WHERE t.MaBDS = i.MaBDS
      );
    SET @CntBac = @@ROWCOUNT;

    -- 2. Đẩy dòng NAM sang NODE_NAM (chống trùng MaBDS)
    INSERT INTO LINK_NODE_NAM.BDS_MienNam.dbo.BatDongSan_Nam (
        MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang
    )
    SELECT i.MaBDS, i.MaVung, i.MaKhuVuc, i.MaChuSoHuu, i.LoaiBDS, i.DiaChi, i.DienTich, i.GiaNiemYet, i.TrangThai, i.NgayDang
    FROM inserted i
    WHERE i.MaVung = 'NAM'
      AND NOT EXISTS (
          SELECT 1 FROM LINK_NODE_NAM.BDS_MienNam.dbo.BatDongSan_Nam t WHERE t.MaBDS = i.MaBDS
      );
    SET @CntNam = @@ROWCOUNT;

    -- 3. Nếu có dòng TRUNG thì giữ tại node trung tâm
    INSERT INTO BDS_MienTrung.dbo.BatDongSan_Trung (
        MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang
    )
    SELECT i.MaBDS, i.MaVung, i.MaKhuVuc, i.MaChuSoHuu, i.LoaiBDS, i.DiaChi, i.DienTich, i.GiaNiemYet, i.TrangThai, i.NgayDang
    FROM inserted i
    WHERE i.MaVung = 'TRUNG'
      AND NOT EXISTS (
          SELECT 1 FROM BDS_MienTrung.dbo.BatDongSan_Trung t WHERE t.MaBDS = i.MaBDS
      );
    SET @CntTrung = @@ROWCOUNT;

    -- 4. Ghi nhật ký đồng bộ nếu đã có bảng Sync_Audit_Log
    IF OBJECT_ID(N'dbo.Sync_Audit_Log', N'U') IS NOT NULL
    BEGIN
        INSERT INTO dbo.Sync_Audit_Log (SourceNode, TargetTable, RowCountSynced, Status)
        VALUES
            (@@SERVERNAME, N'LINK_NODE_BAC.BDS_MienBac.dbo.BatDongSan_Bac', @CntBac, N'TRIGGER_PUSH'),
            (@@SERVERNAME, N'LINK_NODE_NAM.BDS_MienNam.dbo.BatDongSan_Nam', @CntNam, N'TRIGGER_PUSH'),
            (@@SERVERNAME, N'BDS_MienTrung.dbo.BatDongSan_Trung', @CntTrung, N'LOCAL_KEEP');
    END
END;
GO

USE BDS_TrungTam;
GO

;WITH N AS (
    SELECT TOP (5000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.BatDongSan_NhapTrungTam (
    MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang
)
SELECT
    CONCAT('BDS-PUSH-BAC-', RIGHT(CONCAT('0000', rn), 5)),
    'BAC',
    CONCAT('KV-BAC-', (rn % 10) + 1),
    CONCAT('CSH-', (rn % 500) + 1),
    N'CanHo',
    CONCAT(N'So ', rn, N' Kim Ma, Ha Noi'),
    CAST(55 + (rn % 100) AS DECIMAL(10,2)),
    CAST(1800000000 + (rn % 500) * 10000000 AS DECIMAL(18,2)),
    N'DangBan',
    SYSDATETIME()
FROM N;

;WITH N AS (
    SELECT TOP (5000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.BatDongSan_NhapTrungTam (
    MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang
)
SELECT
    CONCAT('BDS-PUSH-NAM-', RIGHT(CONCAT('0000', rn), 5)),
    'NAM',
    CONCAT('KV-NAM-', (rn % 10) + 1),
    CONCAT('CSH-', (rn % 500) + 1),
    N'NhaPho',
    CONCAT(N'So ', rn, N' Le Loi, TP.HCM'),
    CAST(65 + (rn % 120) AS DECIMAL(10,2)),
    CAST(2500000000 + (rn % 500) * 15000000 AS DECIMAL(18,2)),
    N'DangBan',
    SYSDATETIME()
FROM N;
