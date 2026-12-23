USE BDS_TrungTam;
GO

;WITH Numbers AS (
    SELECT TOP (10000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
),
SourceData AS (
    SELECT
        rn,
        CONCAT('BDS', RIGHT('000000' + CAST(rn AS VARCHAR(6)), 6)) AS MaBDS,
        CASE rn % 3
            WHEN 1 THEN 'BAC'
            WHEN 2 THEN 'TRUNG'
            ELSE 'NAM'
        END AS MaVung,
        CASE rn % 3
            WHEN 1 THEN CONCAT('KV_BAC_0', ((rn % 4) + 1))
            WHEN 2 THEN CONCAT('KV_TRUNG_0', ((rn % 4) + 1))
            ELSE CONCAT('KV_NAM_0', ((rn % 4) + 1))
        END AS MaKhuVuc,
        CONCAT('ND', RIGHT('00000' + CAST(((rn % 500) + 1) AS VARCHAR(5)), 5)) AS MaChuSoHuu,
        CASE rn % 4
            WHEN 0 THEN N'Căn hộ chung cư'
            WHEN 1 THEN N'Nhà phố'
            WHEN 2 THEN N'Đất nền'
            ELSE N'Biệt thự'
        END AS LoaiBDS,
        CONCAT(N'Số ', (rn % 499) + 1, N' Đường Số ', (rn % 50) + 1) AS DiaChi,
        CAST(45.00 + ((rn * 17) % 260) * 1.25 AS DECIMAL(10,2)) AS DienTich,
        CAST((1200 + ((rn * 313) % 18000)) * 1000000.00 AS DECIMAL(18,2)) AS GiaNiemYet,
        CASE
            WHEN rn % 10 = 0 THEN N'DaGiaoDich'
            WHEN rn % 5 = 0 THEN N'DaCoc'
            ELSE N'DangBan'
        END AS TrangThai,
        DATEADD(DAY, -(rn % 365), SYSDATETIME()) AS NgayDang
    FROM Numbers
)
SELECT *
INTO #SourceDataTemp
FROM SourceData;
GO

-- Nạp Miền Trung
INSERT INTO BDS_MienTrung.dbo.BatDongSan_Trung
    (MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang)
SELECT MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang
FROM #SourceDataTemp s
WHERE MaVung = 'TRUNG'
  AND NOT EXISTS (SELECT 1 FROM BDS_MienTrung.dbo.BatDongSan_Trung t WHERE t.MaBDS = s.MaBDS);

-- Nạp Miền Nam
INSERT INTO BDS_MienNam.dbo.BatDongSan_Nam
    (MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang)
SELECT MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang
FROM #SourceDataTemp s
WHERE MaVung = 'NAM'
  AND NOT EXISTS (SELECT 1 FROM BDS_MienNam.dbo.BatDongSan_Nam n WHERE n.MaBDS = s.MaBDS);

-- Nạp 10.000 chi tiết pháp lý
INSERT INTO BDS_TrungTam.dbo.ChiTietPhapLy_BDS
    (MaBDS, GiayToPhapLy, MoTaChiTiet, HuongNha, SoPhongNgu)
SELECT
    MaBDS,
    CASE rn % 3
        WHEN 0 THEN N'Sổ hồng riêng'
        WHEN 1 THEN N'Sổ đỏ chính chủ'
        ELSE N'Hợp đồng mua bán'
    END,
    CONCAT(N'Bất động sản ', LoaiBDS, N' tại ', DiaChi, N', vị trí thuận tiện giao thông và tiện ích xung quanh.'),
    CASE rn % 4
        WHEN 0 THEN N'Đông Nam'
        WHEN 1 THEN N'Nam'
        WHEN 2 THEN N'Đông'
        ELSE N'Tây Bắc'
    END,
    (rn % 5) + 1
FROM #SourceDataTemp s
WHERE NOT EXISTS (SELECT 1 FROM BDS_TrungTam.dbo.ChiTietPhapLy_BDS c WHERE c.MaBDS = s.MaBDS);

-- Nạp giao dịch mẫu
;WITH TxSource AS (
    SELECT TOP (2000)
        ROW_NUMBER() OVER (ORDER BY MaBDS) AS tx_id,
        MaBDS,
        MaChuSoHuu,
        GiaNiemYet,
        TrangThai,
        NgayDang
    FROM #SourceDataTemp
    WHERE TrangThai IN (N'DaCoc', N'DaGiaoDich')
)
INSERT INTO BDS_TrungTam.dbo.GiaoDich
    (MaGiaoDich, MaBDS, MaNguoiMua, MaNguoiBan, LoaiGiaoDich, GiaChot, TrangThai, NgayTao)
SELECT
    CONCAT('GD', RIGHT('000000' + CAST(tx_id AS VARCHAR(6)), 6)),
    MaBDS,
    CONCAT('ND', RIGHT('00000' + CAST(((tx_id * 7) % 500) + 1 AS VARCHAR(5)), 5)),
    MaChuSoHuu,
    CASE
        WHEN TrangThai = N'DaCoc' THEN N'DatCoc'
        WHEN tx_id % 6 = 0 THEN N'ChoThue'
        ELSE N'ChuyenNhuong'
    END,
    GiaNiemYet * 0.98,
    N'HoanTat',
    DATEADD(DAY, 3, NgayDang)
FROM TxSource t
WHERE NOT EXISTS (SELECT 1 FROM BDS_TrungTam.dbo.GiaoDich g WHERE g.MaGiaoDich = CONCAT('GD', RIGHT('000000' + CAST(t.tx_id AS VARCHAR(6)), 6)));

DROP TABLE #SourceDataTemp;
GO

-- Tạo View hợp nhất toàn quốc
CREATE OR ALTER VIEW dbo.vw_BatDongSan_ToanQuoc AS
SELECT * FROM BDS_MienBac.dbo.BatDongSan_Bac
UNION ALL
SELECT * FROM BDS_MienTrung.dbo.BatDongSan_Trung
UNION ALL
SELECT * FROM BDS_MienNam.dbo.BatDongSan_Nam;
GO

-- Kiểm tra tổng số dòng trên toàn hệ thống
SELECT 'MienBac' AS PhanManh, COUNT(*) AS SoLuong FROM BDS_MienBac.dbo.BatDongSan_Bac
UNION ALL
SELECT 'MienTrung', COUNT(*) FROM BDS_MienTrung.dbo.BatDongSan_Trung
UNION ALL
SELECT 'MienNam', COUNT(*) FROM BDS_MienNam.dbo.BatDongSan_Nam
UNION ALL
SELECT 'ToanQuoc_View', COUNT(*) FROM BDS_TrungTam.dbo.vw_BatDongSan_ToanQuoc
UNION ALL
SELECT 'ChiTietPhapLy', COUNT(*) FROM BDS_TrungTam.dbo.ChiTietPhapLy_BDS
UNION ALL
SELECT 'GiaoDich', COUNT(*) FROM BDS_TrungTam.dbo.GiaoDich;
