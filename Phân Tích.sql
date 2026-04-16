-- 2 giải pháp thao tác dữ liệu để xử lý bài toán:
-- 	+ Sử dụng lệnh delete để tạm thời xóa đi dữ liệu của những người có đơn với trạng thái khác với đã hoàn thành và tạo một bảng lưu chữ để về sau ta có thể backup lại dữ liệu để rà soát nếu cần.
--  + Sử dụng lệnh select để lọc ra dữ liệu của những khách hàng có đơn hoàn thành thông qua trạng thái(StatusOrder) và tùy thuộc vào ý kiến của quản lý, ta cũng có thể quét qua những mục đã bị hủy.
--  Để tối ưu giải pháp ta nên sử dụng lệnh delete để có thể vừa giải phóng dung lượng cũng như tăng tốc độ truy vấn, vừa bảo đảm tính vẹn toàn lịch sử kế toán.

CREATE DATABASE listna;
USE listna;

-- 1. Cấu trúc bảng đơn hàng hiện tại
CREATE TABLE ORDERS (
    OrderID INT PRIMARY KEY auto_increment,
    CustomerName VARCHAR(100),
    OrderDate DATETIME,
    TotalAmount DECIMAL(18, 2),
    StatusOrder ENUM('Completed', 'Canceled', 'Pending'),
    -- Giải pháp Soft Delete thường yêu cầu thêm cột này:
    IsDeleted BIT DEFAULT 0
);

-- 2. Dữ liệu thực tế: Hỗn hợp đơn hàng thành công và đơn hàng bị hủy
INSERT INTO ORDERS (CustomerName, OrderDate, TotalAmount, StatusOrder)
VALUES
	('Nguyễn Văn A', '2023-01-10', 500000, 'Completed'),
	('Khách hàng vãng lai', '2023-02-15', 1200000, 'Canceled'), -- "Rác" cần xử lý
	('Trần Thị B', '2023-05-20', 300000, 'Canceled'),           -- "Rác" cần xử lý
	('Lê Văn C', '2024-01-05', 850000, 'Completed');

-- 3. Vấn đề truy vấn chậm(Giải pháp):
CREATE TABLE ORDERS_HISTORY
SELECT * FROM ORDERS 
WHERE StatusOrder = 'Canceled';

DELETE FROM ORDERS
WHERE StatusOrder = 'Canceled';

SELECT CustomerName, OrderDate, TotalAmount 
FROM ORDERS;
-- Hiển thị đơn hàng hoàn thành.

SELECT * FROM ORDERS_HISTORY;
-- Khi Kế toán cần đối soát thì dữ liệu xóa vẫn còn nguyên ở đây.