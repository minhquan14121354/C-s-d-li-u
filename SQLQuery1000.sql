USE master;
GO
IF DB_ID('QLTruongHoc') IS NOT NULL
BEGIN
    ALTER DATABASE QLTruongHoc SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QLTruongHoc;
END
GO
CREATE DATABASE QLTruongHoc;
GO

-- Chuyển sang CSDL vừa tạo để làm việc
USE QLTruongHoc;
GO

-- 1. Bảng MONHOC
CREATE TABLE MONHOC (
    MaMonHoc CHAR(5) PRIMARY KEY,
    TenMonHoc NVARCHAR(100) NOT NULL UNIQUE
);
-- 2. Bảng GIAOVIEN
CREATE TABLE GIAOVIEN (
    MaGiaoVien CHAR(5) PRIMARY KEY,
    TenGiaoVien NVARCHAR(100) NOT NULL,
    MonHoc NVARCHAR(50),
    Email VARCHAR(100) UNIQUE,
    NgaySinh DATE,
    CONSTRAINT CK_GV_NgaySinh CHECK (NgaySinh <= GETDATE())
);
-- 3. Bảng LOPHOC
CREATE TABLE LOPHOC (
    MaLopHoc CHAR(5) PRIMARY KEY,
    TenLopHoc NVARCHAR(50) NOT NULL UNIQUE,
    MaGiaoVien CHAR(5),
    SiSo INT DEFAULT 0,
    CONSTRAINT FK_LopHoc_GiaoVien FOREIGN KEY (MaGiaoVien) REFERENCES GIAOVIEN(MaGiaoVien)
);
-- 4. Bảng HOCSINH
CREATE TABLE HOCSINH (
    MaHocSinh CHAR(5) PRIMARY KEY,
    TenHocSinh NVARCHAR(100) NOT NULL,
    NgaySinh DATE,
    GioiTinh NVARCHAR(10),
    DiaChi NVARCHAR(200),
    -- Cột này sẽ được thiết lập FK sau
    MaLopHoc CHAR(5), 
    CONSTRAINT CK_HS_GioiTinh CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Khác'))
);

-- Thiết lập FK cho bảng HOCSINH (Dùng ALTER TABLE sau khi tất cả các bảng chính đã tạo)
ALTER TABLE HOCSINH
ADD CONSTRAINT FK_HocSinh_LopHoc FOREIGN KEY (MaLopHoc) REFERENCES LOPHOC(MaLopHoc);

-- 5. Bảng DIEMSO
CREATE TABLE DIEMSO (
    MaDiemSo INT PRIMARY KEY IDENTITY(1,1),
    MaHocSinh CHAR(5),
    MaMonHoc CHAR(5),
    Diem FLOAT,
    LoaiDiem NVARCHAR(50),
    CONSTRAINT FK_DiemSo_HocSinh FOREIGN KEY (MaHocSinh) REFERENCES HOCSINH(MaHocSinh),
    CONSTRAINT FK_DiemSo_MonHoc FOREIGN KEY (MaMonHoc) REFERENCES MONHOC(MaMonHoc),
    CONSTRAINT CK_DiemSo_Diem CHECK (Diem >= 0 AND Diem <= 10),
    CONSTRAINT UQ_HS_MH_LoaiDiem UNIQUE (MaHocSinh, MaMonHoc, LoaiDiem)
);
GO 

INSERT INTO MONHOC (MaMonHoc, TenMonHoc) VALUES
('MH001', N'Toán'), ('MH002', N'Vật Lý'), ('MH003', N'Ngữ Văn'), ('MH004', N'Tiếng Anh'), ('MH005', N'Lịch Sử');

INSERT INTO GIAOVIEN (MaGiaoVien, TenGiaoVien, MonHoc, Email, NgaySinh) VALUES
('GV001', N'Trần Minh Quân ', N'Toán', 'mquan@edu.vn', '1980-05-15'), ('GV002', N'Trần Thị B', N'Vật Lý', 'b.tran@edu.vn', '1985-11-20'), ('GV003', N'Lê Văn C', N'Ngữ Văn', 'c.le@edu.vn', '1975-01-01');

INSERT INTO LOPHOC (MaLopHoc, TenLopHoc, MaGiaoVien, SiSo) VALUES
('10A1', N'Lớp 10A1', 'GV001', 0), ('11B2', N'Lớp 11B2', 'GV002', 0), ('12C3', N'Lớp 12C3', 'GV003', 0);

INSERT INTO HOCSINH (MaHocSinh, TenHocSinh, NgaySinh, GioiTinh, DiaChi, MaLopHoc) VALUES
('HS001', N'Đoàn Quốc Bảo', '2008-03-10', N'LGBT', N'Thanh Hóa', '10A1'), ('HS002', N'Đinh Mạnh Tú', '2008-08-25', N'Nam', N'Hải Phòng', '10A1'), ('HS003', N'Hà Minh Quân', '2007-01-01', N'Nam', N'America ', '11B2'), ('HS004', N'Nguyễn Đăng Quang ', '2006-12-31', N'Nam', N'Phú Quốc', '12C3'), ('HS005', N'Nguyễn Trung Kiên', '2008-05-15', N'Nam', N'Quảng Ninh', '10A1');

INSERT INTO DIEMSO (MaHocSinh, MaMonHoc, Diem, LoaiDiem) VALUES
('HS001', 'MH001', 8.5, N'Giữa Kỳ'), ('HS001', 'MH002', 7.0, N'Cuối Kỳ'), ('HS002', 'MH001', 9.0, N'Giữa Kỳ'), ('HS003', 'MH003', 7.5, N'Cuối Kỳ'), ('HS004', 'MH004', 9.5, N'Giữa Kỳ'), ('HS005', 'MH001', 6.0, N'Cuối Kỳ');
GO

/************************************************************/
/* 2. TẠO CÁC ĐỐI TƯỢNG NÂNG CAO (CHƯƠNG 5)         */
/************************************************************/

-- 3. TẠO VIEWS (5.2)
IF OBJECT_ID('V_DiemToan_HS') IS NOT NULL DROP VIEW V_DiemToan_HS;
GO -- PHÂN TÁCH BATCH

CREATE VIEW V_DiemToan_HS AS
SELECT HS.MaHocSinh, HS.TenHocSinh, L.TenLopHoc, DS.Diem
FROM HOCSINH HS
JOIN LOPHOC L ON HS.MaLopHoc = L.MaLopHoc
JOIN DIEMSO DS ON HS.MaHocSinh = DS.MaHocSinh
JOIN MONHOC MH ON DS.MaMonHoc = MH.MaMonHoc
WHERE MH.TenMonHoc = N'Toán' AND DS.LoaiDiem = N'Giữa Kỳ';
GO -- KẾT THÚC BATCH

PRINT N'View V_DiemToan_HS đã được tạo.';
SELECT * FROM V_DiemToan_HS;
GO

-- 4. TẠO INDEXES (5.1)
CREATE NONCLUSTERED INDEX IX_HOCSINH_MaLopHoc ON HOCSINH (MaLopHoc);
CREATE NONCLUSTERED INDEX IX_DIEMSO_HS_MH ON DIEMSO (MaHocSinh, MaMonHoc);
PRINT N'Các chỉ mục đã được tạo.';
GO

-- 5. TẠO STORED PROCEDURE (5.3)
IF OBJECT_ID('SP_CapNhatDiem') IS NOT NULL DROP PROCEDURE SP_CapNhatDiem;
GO -- PHÂN TÁCH BATCH

CREATE PROCEDURE SP_CapNhatDiem
    @MaHocSinh CHAR(5), @MaMonHoc CHAR(5), @LoaiDiem NVARCHAR(50), @DiemMoi FLOAT
AS
BEGIN
    SET NOCOUNT ON;
    IF @DiemMoi < 0 OR @DiemMoi > 10
    BEGIN
        RAISERROR(N'Điểm phải nằm trong khoảng từ 0 đến 10.', 16, 1);
        RETURN;
    END
    UPDATE DIEMSO SET Diem = @DiemMoi
    WHERE MaHocSinh = @MaHocSinh AND MaMonHoc = @MaMonHoc AND LoaiDiem = @LoaiDiem;
    
    IF @@ROWCOUNT = 0
    BEGIN
        PRINT N'Không tìm thấy bản ghi điểm để cập nhật. Có thể phải INSERT nếu chưa có.';
    END
    ELSE
    BEGIN
        PRINT N'Cập nhật điểm thành công.';
    END
END
GO -- KẾT THÚC BATCH

PRINT N'Stored Procedure SP_CapNhatDiem đã được tạo.';
PRINT N'--- Thực thi SP_CapNhatDiem ---';
EXEC SP_CapNhatDiem 'HS001', 'MH001', N'Giữa Kỳ', 9.5; 
SELECT * FROM DIEMSO WHERE MaHocSinh = 'HS001' AND MaMonHoc = 'MH001';
GO

-- 6. TẠO USER DEFINED FUNCTION (5.4)
IF OBJECT_ID('fn_TinhDiemTrungBinh') IS NOT NULL DROP FUNCTION fn_TinhDiemTrungBinh;
GO -- PHÂN TÁCH BATCH

CREATE FUNCTION fn_TinhDiemTrungBinh 
(
    @MaHocSinh CHAR(5)
)
RETURNS DECIMAL(4, 2)
AS
BEGIN
    DECLARE @DiemTrungBinh DECIMAL(4, 2);
    SELECT @DiemTrungBinh = AVG(Diem) FROM DIEMSO WHERE MaHocSinh = @MaHocSinh;
    RETURN ISNULL(@DiemTrungBinh, 0);
END
GO -- KẾT THÚC BATCH

PRINT N'Function fn_TinhDiemTrungBinh đã được tạo.';
PRINT N'--- Kết quả của fn_TinhDiemTrungBinh (HS001) ---';
SELECT dbo.fn_TinhDiemTrungBinh('HS001') AS DiemTB_HS001;
GO

-- 7. TẠO TRIGGER (5.5)
IF OBJECT_ID('tr_UpdateSiSoLop') IS NOT NULL DROP TRIGGER tr_UpdateSiSoLop;
GO -- PHÂN TÁCH BATCH

CREATE TRIGGER tr_UpdateSiSoLop
ON HOCSINH
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE LOPHOC SET SiSo = SiSo + 1
    FROM LOPHOC LH
    JOIN inserted I ON LH.MaLopHoc = I.MaLopHoc; 
END
GO -- KẾT THÚC BATCH

PRINT N'Trigger tr_UpdateSiSoLop đã được tạo.';
PRINT N'--- Kiểm tra Trigger ---';
PRINT N'SiSo lớp 10A1 trước khi INSERT HS006:';
SELECT MaLopHoc, SiSo FROM LOPHOC WHERE MaLopHoc = '10A1'; 
-- Lệnh kích hoạt Trigger (INSERT)
INSERT INTO HOCSINH (MaHocSinh, TenHocSinh, NgaySinh, GioiTinh, DiaChi, MaLopHoc) 
VALUES ('HS006', N'Nguyễn Thanh Tùng', '2008-04-05', N'Nam', N'Hà Nội', '10A1');
-- Kiểm tra sĩ số lớp 10A1 sau (Sẽ tăng lên 4)
PRINT N'SiSo lớp 10A1 sau khi INSERT HS006:';
SELECT MaLopHoc, SiSo FROM LOPHOC WHERE MaLopHoc = '10A1'; 
DELETE FROM HOCSINH WHERE MaHocSinh = 'HS006'; 
GO
USE master;
GO

CREATE LOGIN GiaoVien_Login WITH PASSWORD = 'YourSecurePassword123';
GO
USE QLTruongHoc;
GO

CREATE USER GiaoVien_User FOR LOGIN GiaoVien_Login;
CREATE ROLE DiemGiaoVien;
GRANT SELECT ON HOCSINH TO DiemGiaoVien;
GRANT SELECT, INSERT, UPDATE ON DIEMSO TO DiemGiaoVien;
EXEC sp_addrolemember 'DiemGiaoVien', 'GiaoVien_User';
PRINT N'Đã tạo User GiaoVien_User và gán quyền thông qua Role DiemGiaoVien.';
GO
USE QLTruongHoc;
GO
/* 6.1 QUẢN LÝ NGƯỜI DÙNG VÀ QUYỀN TRUY CẬP                         */
-- 1. Tạo các Login (Tài khoản đăng nhập vào Server)
-- Lưu ý: Trong thực tế, mật khẩu phải phức tạp hơn.
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_Admin')
    CREATE LOGIN Login_Admin WITH PASSWORD = 'AdminPassword123';

IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_GiaoVien')
    CREATE LOGIN Login_GiaoVien WITH PASSWORD = 'GiaoVienPassword123';

IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_HocSinh')
    CREATE LOGIN Login_HocSinh WITH PASSWORD = 'HocSinhPassword123';
GO

-- 2. Tạo các User (Người dùng trong Database QLTruongHoc liên kết với Login)
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'User_Admin')
    CREATE USER User_Admin FOR LOGIN Login_Admin;

IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'User_GiaoVien')
    CREATE USER User_GiaoVien FOR LOGIN Login_GiaoVien;

IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'User_HocSinh')
    CREATE USER User_HocSinh FOR LOGIN Login_HocSinh;
GO

-- 3. Tạo Roles (Nhóm vai trò) để dễ quản lý quyền
-- Role Quản trị viên: Toàn quyền
CREATE ROLE Role_QuanTriVien;
-- Role Giáo viên: Xem dữ liệu, Nhập điểm, Gọi thủ tục
CREATE ROLE Role_GiaoVien;
-- Role Học sinh: Chỉ xem điểm của mình (thông qua View)
CREATE ROLE Role_HocSinh;
GO

-- 4. Gán User vào Role
ALTER ROLE db_owner ADD MEMBER User_Admin; -- Admin có toàn quyền (db_owner)
ALTER ROLE Role_GiaoVien ADD MEMBER User_GiaoVien;
ALTER ROLE Role_HocSinh ADD MEMBER User_HocSinh;
GO

-- 5. Phân quyền (GRANT/DENY/REVOKE) cho các Role
-- A. Quyền cho Giáo Viên
-- Cho phép xem danh sách lớp, môn học, học sinh
GRANT SELECT ON LOPHOC TO Role_GiaoVien;
GRANT SELECT ON MONHOC TO Role_GiaoVien;
GRANT SELECT ON HOCSINH TO Role_GiaoVien;
-- Cho phép Xem, Thêm, Sửa bảng DIEMSO (nhưng không cho Xóa để bảo đảm an toàn)
GRANT SELECT, INSERT, UPDATE ON DIEMSO TO Role_GiaoVien;
DENY DELETE ON DIEMSO TO Role_GiaoVien; 
-- Cho phép thực thi Stored Procedure cập nhật điểm (đã tạo ở Chương 5)
GRANT EXECUTE ON OBJECT::dbo.SP_CapNhatDiem TO Role_GiaoVien;
-- Cho phép sử dụng Function tính điểm TB
GRANT EXECUTE ON OBJECT::dbo.fn_TinhDiemTrungBinh TO Role_GiaoVien;

-- B. Quyền cho Học Sinh
-- Chỉ cho phép xem View điểm số (Không cho xem bảng gốc DIEMSO để tránh nhìn thấy điểm người khác - giả định View đã lọc)
GRANT SELECT ON OBJECT::dbo.V_DiemToan_HS TO Role_HocSinh;
-- Ngăn chặn truy cập trực tiếp vào các bảng quan trọng
DENY SELECT ON GIAOVIEN TO Role_HocSinh; -- Học sinh không được xem thông tin cá nhân GV

PRINT N'Đã hoàn tất thiết lập Người dùng, Role và Phân quyền.';
GO

USE QLTruongHoc;
GO

/********************************************************************/
/* 6.2 BẢO MẬT CƠ SỞ DỮ LIỆU (NÂNG CAO)                             */
/* Mục đích:                                                        */
/* 1. Dynamic Data Masking: Che giấu thông tin nhạy cảm (Email)     */
/* 2. Encryption: Mã hóa dữ liệu quan trọng (Địa chỉ HS)            */
/********************************************************************/

/* ================================================================ */
/* PHẦN 1: DYNAMIC DATA MASKING (CHE GIẤU DỮ LIỆU ĐỘNG)             */
/* Giải thích: Người dùng thường (như Giáo viên) vẫn xem được dòng  */
/* dữ liệu nhưng nội dung Email sẽ bị che đi (ví dụ: aXXX@XXXX.com) */
/* Chỉ Quản trị viên có quyền UNMASK mới thấy nội dung thật.        */
/* ================================================================ */

-- 1. Áp dụng mặt nạ che dữ liệu cho cột Email của Giáo Viên
-- Sử dụng hàm có sẵn 'email()' để che giấu định dạng email
ALTER TABLE GIAOVIEN
ALTER COLUMN Email ADD MASKED WITH (FUNCTION = 'email()');
GO

-- 2. Tạo một tài khoản thử nghiệm (User thường) để kiểm tra
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'User_TestMasking')
    CREATE USER User_TestMasking WITHOUT LOGIN;

-- Cấp quyền xem bảng GIAOVIEN cho User này
GRANT SELECT ON GIAOVIEN TO User_TestMasking;
GO

-- 3. DEMO KIỂM TRA KẾT QUẢ
PRINT N'--- 1. Kết quả khi Admin (có quyền cao nhất) xem dữ liệu: ---';
SELECT MaGiaoVien, TenGiaoVien, Email FROM GIAOVIEN;

PRINT N'--- 2. Kết quả khi User thường (bị che giấu) xem dữ liệu: ---';
EXECUTE AS USER = 'User_TestMasking'; -- Giả mạo đăng nhập thành User thường
    SELECT MaGiaoVien, TenGiaoVien, Email FROM GIAOVIEN;
REVERT; -- Quay lại quyền Admin
GO

/* ================================================================ */
/* PHẦN 2: MÃ HÓA DỮ LIỆU CẤP CỘT (COLUMN LEVEL ENCRYPTION)         */
/* Kỹ thuật: Master Key -> Certificate -> Symmetric Key             */
/* Giải thích: Mã hóa địa chỉ học sinh để nếu hacker lấy được file  */
/* database cũng không đọc được nội dung.                           */
/* ================================================================ */

-- 1. Tạo Database Master Key (Chìa khóa chủ của CSDL)
-- Lưu ý: Cần sao lưu Master Key này ở nơi an toàn
IF NOT EXISTS (SELECT * FROM sys.symmetric_keys WHERE name = '##MS_DatabaseMasterKey##')
    CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'Password_MasterKey_2025@Strong';
GO
-- 2. Tạo Chứng chỉ (Certificate) để bảo vệ khóa đối xứng
IF NOT EXISTS (SELECT * FROM sys.certificates WHERE name = 'Cert_BaoMatHS')
    CREATE CERTIFICATE Cert_BaoMatHS WITH SUBJECT = 'Chung chi bao mat du lieu Hoc Sinh';
GO
-- 3. Tạo Khóa đối xứng (Symmetric Key) - Đây là khóa dùng để mã hóa dữ liệu
IF NOT EXISTS (SELECT * FROM sys.symmetric_keys WHERE name = 'Key_MaHoa_DiaChi')
    CREATE SYMMETRIC KEY Key_MaHoa_DiaChi
    WITH ALGORITHM = AES_256 -- Sử dụng thuật toán mã hóa mạnh AES 256bit
    ENCRYPTION BY CERTIFICATE Cert_BaoMatHS;
GO
-- 4. Chuẩn bị bảng để lưu dữ liệu mã hóa
-- Thêm cột DiaChi_Mat (dạng nhị phân) vào bảng HOCSINH
ALTER TABLE HOCSINH ADD DiaChi_Mat VARBINARY(MAX);
GO

-- 5. Thực hiện Mã hóa dữ liệu (Encrypt)
-- Mở khóa đối xứng trước khi dùng
OPEN SYMMETRIC KEY Key_MaHoa_DiaChi DECRYPTION BY CERTIFICATE Cert_BaoMatHS;

-- Cập nhật dữ liệu mã hóa từ địa chỉ gốc
UPDATE HOCSINH
SET DiaChi_Mat = EncryptByKey(Key_GUID('Key_MaHoa_DiaChi'), DiaChi);

-- Đóng khóa sau khi dùng
CLOSE SYMMETRIC KEY Key_MaHoa_DiaChi;
GO

-- 6. DEMO GIẢI MÃ (DECRYPT) ĐỂ XEM LẠI DỮ LIỆU
PRINT N'--- 3. Dữ liệu đã được mã hóa (Hacker chỉ thấy chuỗi nhị phân): ---';
SELECT MaHocSinh, TenHocSinh, DiaChi_Mat FROM HOCSINH;

PRINT N'--- 4. Dữ liệu sau khi giải mã hợp lệ: ---';
-- Mở khóa để giải mã
OPEN SYMMETRIC KEY Key_MaHoa_DiaChi DECRYPTION BY CERTIFICATE Cert_BaoMatHS;

SELECT 
    MaHocSinh, 
    TenHocSinh, 
    -- Hàm DecryptByKey trả về varbinary, cần convert sang nvarchar để đọc
    CONVERT(NVARCHAR(200), DecryptByKey(DiaChi_Mat)) AS DiaChi_GiaiMa
FROM HOCSINH;

CLOSE SYMMETRIC KEY Key_MaHoa_DiaChi;
GO
/* ================================================================ */
/* 6.3 QUẢN LÝ SAO LƯU VÀ PHỤC HỒI (BACKUP & RESTORE)               */
/* ================================================================ */

-- Lưu ý: Bạn cần tạo thư mục 'C:\SQLBackups\' trong máy tính hoặc đổi đường dẫn phù hợp.
-- Nếu không có quyền ghi vào ổ C, hãy đổi sang ổ D hoặc thư mục khác.

-- 1. Sao lưu toàn bộ (Full Backup)
BACKUP DATABASE QLTruongHoc
TO DISK = 'C:\Backup_SQL\QLTruongHoc_Full.bak'
WITH FORMAT, MEDIANAME = 'QLTruongHoc_Backup', NAME = 'Full Backup QLTruongHoc';

PRINT N'Đã sao lưu Full Database.';
GO

-- 2. Giả lập thay đổi dữ liệu (Thêm 1 học sinh mới)
INSERT INTO HOCSINH (MaHocSinh, TenHocSinh, NgaySinh, GioiTinh, DiaChi, MaLopHoc)
VALUES ('HS999', N'Test Backup', GETDATE(), N'Nam', N'Nơi đâu đó', '10A1');
GO

-- 3. Sao lưu khác biệt (Differential Backup) - Chỉ lưu sự thay đổi so với lần Full gần nhất
BACKUP DATABASE QLTruongHoc
TO DISK = 'C:\Backup_SQL\QLTruongHoc_Diff.bak'
WITH DIFFERENTIAL, NAME = 'Differential Backup QLTruongHoc';

PRINT N'Đã sao lưu Differential.';
GO

-- 4. Sao lưu Nhật ký giao dịch (Transaction Log Backup)
BACKUP LOG QLTruongHoc
TO DISK = 'C:\Backup_SQL\QLTruongHoc_Log.trn'
WITH NAME = 'Transaction Log Backup';

PRINT N'Đã sao lưu Log.';
GO

-- 5. Code Phục hồi (RESTORE) - Để dạng Comment (Bỏ comment để chạy khi cần)
/*
USE master;
GO
-- Đưa database về chế độ đơn người dùng để ngắt kết nối hiện tại
ALTER DATABASE QLTruongHoc SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

-- Phục hồi bản Full
RESTORE DATABASE QLTruongHoc
FROM DISK = 'C:\Backup_SQL\QLTruongHoc_Full.bak'
WITH NORECOVERY, REPLACE;

-- Phục hồi bản Diff
RESTORE DATABASE QLTruongHoc
FROM DISK = 'C:\Backup_SQL\QLTruongHoc_Diff.bak'
WITH RECOVERY; -- Kết thúc quá trình phục hồi

ALTER DATABASE QLTruongHoc SET MULTI_USER;
GO
*/

/* ================================================================ */
/* 6.4 BẢO TRÌ VÀ TỐI ƯU HÓA HIỆU SUẤT                              */
/* ================================================================ */

-- 1. Kiểm tra lỗi nhất quán dữ liệu (Check Integrity)
DBCC CHECKDB (QLTruongHoc);
GO

-- 2. Cập nhật thống kê (Statistics) giúp SQL Server chọn kế hoạch truy vấn tốt nhất
EXEC sp_updatestats;
GO

-- 3. Tái cấu trúc chỉ mục (Rebuild Index) nếu chỉ mục bị phân mảnh
-- Ví dụ: Rebuild index trên bảng DIEMSO
ALTER INDEX ALL ON DIEMSO REBUILD;
GO

PRINT N'Hoàn tất các tác vụ bảo trì hệ thống.';