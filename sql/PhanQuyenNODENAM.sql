CREATE ROLE db_bds_reader;
CREATE ROLE db_bds_editor;
GO

-- Quyền đọc cho báo cáo / tra cứu
GRANT SELECT ON SCHEMA::dbo TO db_bds_reader;

-- Quyền thao tác dữ liệu cho nghiệp vụ (không cấp CONTROL/ALTER)
GRANT SELECT, INSERT, UPDATE ON SCHEMA::dbo TO db_bds_editor;
GO