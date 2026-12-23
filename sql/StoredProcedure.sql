USE BDS_TrungTam;
GO

CREATE OR ALTER PROCEDURE dbo.sp_TaoGiaoDichDatCoc
    @MaGiaoDich VARCHAR(20),
    @MaBDS VARCHAR(20),
    @MaNguoiMua VARCHAR(20),
    @GiaChot DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @MaVung VARCHAR(10);
    DECLARE @MaChuSoHuu VARCHAR(20);
    DECLARE @TrangThaiHienTai NVARCHAR(30);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Tìm BĐS trên toàn quốc thông qua view hợp nhất
        SELECT
            @MaVung = MaVung,
            @MaChuSoHuu = MaChuSoHuu,
            @TrangThaiHienTai = TrangThai
        FROM dbo.vw_BatDongSan_ToanQuoc WITH (UPDLOCK, ROWLOCK)
        WHERE MaBDS = @MaBDS;

        IF @MaVung IS NULL
        BEGIN
            THROW 50001, N'Không tìm thấy mã bất động sản.', 1;
        END

        IF @TrangThaiHienTai <> N'DangBan'
        BEGIN
            THROW 50002, N'Bất động sản hiện không ở trạng thái Đang bán (đã đặt cọc hoặc đã giao dịch).', 1;
        END

        -- Thêm bản ghi giao dịch tại trung tâm
        INSERT INTO dbo.GiaoDich
            (MaGiaoDich, MaBDS, MaNguoiMua, MaNguoiBan, LoaiGiaoDich, GiaChot, TrangThai)
        VALUES
            (@MaGiaoDich, @MaBDS, @MaNguoiMua, @MaChuSoHuu, N'DatCoc', @GiaChot, N'HoanTat');

        -- Cập nhật trạng thái về đúng phân mảnh vùng của BĐS
        IF @MaVung = 'BAC'
            UPDATE BDS_MienBac.dbo.BatDongSan_Bac SET TrangThai = N'DaCoc' WHERE MaBDS = @MaBDS;
        ELSE IF @MaVung = 'TRUNG'
            UPDATE BDS_MienTrung.dbo.BatDongSan_Trung SET TrangThai = N'DaCoc' WHERE MaBDS = @MaBDS;
        ELSE IF @MaVung = 'NAM'
            UPDATE BDS_MienNam.dbo.BatDongSan_Nam SET TrangThai = N'DaCoc' WHERE MaBDS = @MaBDS;

        COMMIT TRANSACTION;
        SELECT N'Thành công' AS KetQua, @MaGiaoDich AS MaGiaoDich, @MaBDS AS MaBDS, @MaVung AS PhanManhCapNhat;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
-- 2. Tạo Index tối ưu tìm kiếm trên cả 3 miền
CREATE NONCLUSTERED INDEX IX_BDS_Bac_Search ON BDS_MienBac.dbo.BatDongSan_Bac (MaKhuVuc, TrangThai, GiaNiemYet);
CREATE NONCLUSTERED INDEX IX_BDS_Trung_Search ON BDS_MienTrung.dbo.BatDongSan_Trung (MaKhuVuc, TrangThai, GiaNiemYet);
CREATE NONCLUSTERED INDEX IX_BDS_Nam_Search ON BDS_MienNam.dbo.BatDongSan_Nam (MaKhuVuc, TrangThai, GiaNiemYet);
GO