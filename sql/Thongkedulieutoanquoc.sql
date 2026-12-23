SELECT MaVung, LoaiBDS, COUNT(*) AS SoLuongTin,
       CAST(AVG(GiaNiemYet)/1000000000.0 AS DECIMAL(10,2)) AS GiaTB_TyVND
FROM BDS_TrungTam.dbo.vw_BatDongSan_ToanQuoc
GROUP BY MaVung, LoaiBDS
ORDER BY MaVung;
