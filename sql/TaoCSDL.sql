-- 1. TẠO CÁC DATABASE MÔ PHỎNG NODE PHÂN TÁN
IF DB_ID('BDS_MienBac') IS NULL CREATE DATABASE BDS_MienBac;
IF DB_ID('BDS_MienTrung') IS NULL CREATE DATABASE BDS_MienTrung;
IF DB_ID('BDS_MienNam') IS NULL CREATE DATABASE BDS_MienNam;
IF DB_ID('BDS_TrungTam') IS NULL CREATE DATABASE BDS_TrungTam;
GO

-- 2. TẠO BẢNG DANH MỤC & NGƯỜI DÙNG TẠI BDS_TrungTam
USE BDS_TrungTam;
GO

IF OBJECT_ID('dbo.KhuVuc', 'U') IS NULL
CREATE TABLE dbo.KhuVuc (
    MaKhuVuc VARCHAR(20) PRIMARY KEY,
    TenTinhThanh NVARCHAR(100) NOT NULL,
    QuanHuyen NVARCHAR(100) NOT NULL,
    MaVung VARCHAR(10) NOT NULL CHECK (MaVung IN ('BAC', 'TRUNG', 'NAM'))
);
GO

IF OBJECT_ID('dbo.NguoiDung', 'U') IS NULL
CREATE TABLE dbo.NguoiDung (
    MaNguoiDung VARCHAR(20) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL,
    VaiTro NVARCHAR(30) NOT NULL CHECK (VaiTro IN (N'KhachHang', N'MoiGioi', N'ChuDauTu', N'QuanTriVien')),
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'HoatDong'
);
GO

-- Nạp dữ liệu mẫu KhuVuc (nếu chưa có)
IF NOT EXISTS (SELECT 1 FROM dbo.KhuVuc)
BEGIN
    INSERT INTO dbo.KhuVuc (MaKhuVuc, TenTinhThanh, QuanHuyen, MaVung) VALUES
    ('KV_BAC_01', N'Hà Nội', N'Cầu Giấy', 'BAC'),
    ('KV_BAC_02', N'Hà Nội', N'Nam Từ Liêm', 'BAC'),
    ('KV_BAC_03', N'Hải Phòng', N'Ngô Quyền', 'BAC'),
    ('KV_BAC_04', N'Quảng Ninh', N'Hạ Long', 'BAC'),
    ('KV_TRUNG_01', N'Đà Nẵng', N'Hải Châu', 'TRUNG'),
    ('KV_TRUNG_02', N'Đà Nẵng', N'Sơn Trà', 'TRUNG'),
    ('KV_TRUNG_03', N'Khánh Hòa', N'Nha Trang', 'TRUNG'),
    ('KV_TRUNG_04', N'Thừa Thiên Huế', N'Thành phố Huế', 'TRUNG'),
    ('KV_NAM_01', N'TP. Hồ Chí Minh', N'Quận 1', 'NAM'),
    ('KV_NAM_02', N'TP. Hồ Chí Minh', N'TP. Thủ Đức', 'NAM'),
    ('KV_NAM_03', N'Bình Dương', N'Thủ Dầu Một', 'NAM'),
    ('KV_NAM_04', N'Đồng Nai', N'Biên Hòa', 'NAM');
END
GO

-- Sinh 500 người dùng mẫu (nếu chưa có)
IF NOT EXISTS (SELECT 1 FROM dbo.NguoiDung)
BEGIN
    ;WITH N AS (
        SELECT TOP (500) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
        FROM sys.all_objects a CROSS JOIN sys.all_objects b
    )
    INSERT INTO dbo.NguoiDung (MaNguoiDung, HoTen, SoDienThoai, VaiTro, TrangThai)
    SELECT
        CONCAT('ND', RIGHT('00000' + CAST(rn AS VARCHAR(5)), 5)),
        CONCAT(N'Người dùng ', rn),
        CONCAT('09', RIGHT('00000000' + CAST(10000000 + rn * 137 AS VARCHAR(8)), 8)),
        CASE rn % 4
            WHEN 0 THEN N'KhachHang'
            WHEN 1 THEN N'MoiGioi'
            WHEN 2 THEN N'ChuDauTu'
            ELSE N'QuanTriVien'
        END,
        N'HoatDong'
    FROM N;
END
GO

-- 3. TẠO BẢNG PHÂN MẢNH THEO TỪNG MIỀN
USE BDS_MienBac;
GO
IF OBJECT_ID('dbo.BatDongSan_Bac', 'U') IS NULL
CREATE TABLE dbo.BatDongSan_Bac (
    MaBDS VARCHAR(20) PRIMARY KEY,
    MaVung VARCHAR(10) NOT NULL CHECK (MaVung = 'BAC'),
    MaKhuVuc VARCHAR(20) NOT NULL,
    MaChuSoHuu VARCHAR(20) NOT NULL,
    LoaiBDS NVARCHAR(50) NOT NULL,
    DiaChi NVARCHAR(255) NOT NULL,
    DienTich DECIMAL(10,2) NOT NULL CHECK (DienTich > 0),
    GiaNiemYet DECIMAL(18,2) NOT NULL CHECK (GiaNiemYet > 0),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'DangBan',
    NgayDang DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

USE BDS_MienTrung;
GO
IF OBJECT_ID('dbo.BatDongSan_Trung', 'U') IS NULL
CREATE TABLE dbo.BatDongSan_Trung (
    MaBDS VARCHAR(20) PRIMARY KEY,
    MaVung VARCHAR(10) NOT NULL CHECK (MaVung = 'TRUNG'),
    MaKhuVuc VARCHAR(20) NOT NULL,
    MaChuSoHuu VARCHAR(20) NOT NULL,
    LoaiBDS NVARCHAR(50) NOT NULL,
    DiaChi NVARCHAR(255) NOT NULL,
    DienTich DECIMAL(10,2) NOT NULL CHECK (DienTich > 0),
    GiaNiemYet DECIMAL(18,2) NOT NULL CHECK (GiaNiemYet > 0),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'DangBan',
    NgayDang DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

USE BDS_MienNam;
GO
IF OBJECT_ID('dbo.BatDongSan_Nam', 'U') IS NULL
CREATE TABLE dbo.BatDongSan_Nam (
    MaBDS VARCHAR(20) PRIMARY KEY,
    MaVung VARCHAR(10) NOT NULL CHECK (MaVung = 'NAM'),
    MaKhuVuc VARCHAR(20) NOT NULL,
    MaChuSoHuu VARCHAR(20) NOT NULL,
    LoaiBDS NVARCHAR(50) NOT NULL,
    DiaChi NVARCHAR(255) NOT NULL,
    DienTich DECIMAL(10,2) NOT NULL CHECK (DienTich > 0),
    GiaNiemYet DECIMAL(18,2) NOT NULL CHECK (GiaNiemYet > 0),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'DangBan',
    NgayDang DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- 4. TẠO BẢNG PHÂN MẢNH DỌC (CHI TIẾT PHÁP LÝ) & BẢNG GIAO DỊCH TẠI BDS_TrungTam
USE BDS_TrungTam;
GO
IF OBJECT_ID('dbo.ChiTietPhapLy_BDS', 'U') IS NULL
CREATE TABLE dbo.ChiTietPhapLy_BDS (
    MaBDS VARCHAR(20) PRIMARY KEY,
    GiayToPhapLy NVARCHAR(100) NOT NULL,
    MoTaChiTiet NVARCHAR(500) NOT NULL,
    HuongNha NVARCHAR(30) NOT NULL,
    SoPhongNgu INT NOT NULL CHECK (SoPhongNgu >= 0)
);
GO

IF OBJECT_ID('dbo.GiaoDich', 'U') IS NULL
CREATE TABLE dbo.GiaoDich (
    MaGiaoDich VARCHAR(20) PRIMARY KEY,
    MaBDS VARCHAR(20) NOT NULL,
    MaNguoiMua VARCHAR(20) NOT NULL,
    MaNguoiBan VARCHAR(20) NOT NULL,
    LoaiGiaoDich NVARCHAR(30) NOT NULL CHECK (LoaiGiaoDich IN (N'DatCoc', N'ChuyenNhuong', N'ChoThue')),
    GiaChot DECIMAL(18,2) NOT NULL CHECK (GiaChot > 0),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'HoanTat',
    NgayTao DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- 5. SINH 10.000 BẤT ĐỘNG SẢN MẪU (PHÂN BỔ 3 MIỀN)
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
-- Nạp vào Miền Bắc
INSERT INTO BDS_MienBac.dbo.BatDongSan_Bac
    (MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang)
SELECT MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang
FROM SourceData
WHERE MaVung = 'BAC' AND NOT EXISTS (SELECT 1 FROM BDS_MienBac.dbo.BatDongSan_Bac b WHERE b.MaBDS = SourceData.MaBDS);

-- Nạp vào Miền Trung
INSERT INTO BDS_MienTrung.dbo.BatDongSan_Trung
    (MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang)
SELECT MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang
FROM SourceData
WHERE MaVung = 'TRUNG' AND NOT EXISTS (SELECT 1 FROM BDS_MienTrung.dbo.BatDongSan_Trung t WHERE t.MaBDS = SourceData.MaBDS);

-- Nạp vào Miền Nam
INSERT INTO BDS_MienNam.dbo.BatDongSan_Nam
    (MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang)
SELECT MaBDS, MaVung, MaKhuVuc, MaChuSoHuu, LoaiBDS, DiaChi, DienTich, GiaNiemYet, TrangThai, NgayDang
FROM SourceData
WHERE MaVung = 'NAM' AND NOT EXISTS (SELECT 1 FROM BDS_MienNam.dbo.BatDongSan_Nam n WHERE n.MaBDS = SourceData.MaBDS);

-- Nạp 10.000 bản ghi phân mảnh dọc ChiTietPhapLy_BDS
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
FROM SourceData s
WHERE NOT EXISTS (SELECT 1 FROM BDS_TrungTam.dbo.ChiTietPhapLy_BDS c WHERE c.MaBDS = s.MaBDS);

-- Sinh 2.000 giao dịch mẫu cho các BĐS đã đặt cọc hoặc đã giao dịch
;WITH TxSource AS (
    SELECT TOP (2000)
        ROW_NUMBER() OVER (ORDER BY MaBDS) AS tx_id,
        MaBDS,
        MaChuSoHuu,
        GiaNiemYet,
        TrangThai,
        NgayDang
    FROM SourceData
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
GO

-- 6. TẠO VIEW HỢP NHẤT TOÀN QUỐC TẠI BDS_TrungTam
USE BDS_TrungTam;
GO
CREATE OR ALTER VIEW dbo.vw_BatDongSan_ToanQuoc AS
SELECT * FROM BDS_MienBac.dbo.BatDongSan_Bac
UNION ALL
SELECT * FROM BDS_MienTrung.dbo.BatDongSan_Trung
UNION ALL
SELECT * FROM BDS_MienNam.dbo.BatDongSan_Nam;
GO
