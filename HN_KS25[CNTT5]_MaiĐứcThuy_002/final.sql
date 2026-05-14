CREATE DATABASE insurance_management;
USE insurance_management;

-- Tạo bảng khách hàng (customers)
CREATE TABLE customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) UNIQUE NOT NULL,
    email VARCHAR(100) NOT NULL,
    join_date DATE DEFAULT (CURRENT_DATE)
);

-- Tạo bảng các gói bảo hiểm (insurance_packages)
CREATE TABLE insurance_packages (
    package_id VARCHAR(10) PRIMARY KEY,
    package_name VARCHAR(100) NOT NULL,
    max_limit DECIMAL(15,2) CHECK (max_limit > 0),
    base_premium DECIMAL(15,2) NOT NULL
);

-- Tạo bảng hợp đồng bảo hiểm (policies)
CREATE TABLE policies (
    policy_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10),
    package_id VARCHAR(10),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(20) CHECK (status IN ('Active', 'Expired', 'Cancelled')),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (package_id) REFERENCES insurance_packages(package_id)
);
SET SQL_SAFE_UPDATES = 0;
-- Tạo bảng yêu cầu bồi thường (claims)
CREATE TABLE claims (
    claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10),
    claim_date DATE NOT NULL,
    claim_amount DECIMAL(15,2) CHECK (claim_amount > 0),
    status VARCHAR(20) CHECK (status IN ('Pending', 'Approved', 'Rejected')),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

-- Tạo bảng lịch sử xử lý bồi thường (claim_processing_log)
CREATE TABLE claim_processing_log (
    log_id VARCHAR(50) PRIMARY KEY,
    claim_id VARCHAR(10),
    action_detail VARCHAR(255) NOT NULL,
    recorded_at DATETIME NOT NULL,
    processor VARCHAR(50) NOT NULL,
    FOREIGN KEY (claim_id) REFERENCES claims(claim_id)
);

-- Thêm dữ liệu mẫu vào bảng khách hàng
INSERT INTO customers (customer_id, full_name, phone_number, email, join_date) VALUES
('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-05-01');

-- Thêm dữ liệu mẫu vào bảng gói bảo hiểm
INSERT INTO insurance_packages (package_id, package_name, max_limit, base_premium) VALUES
('PKG01', 'Bảo hiểm Sức khỏe Gold', 500000000, 5000000),
('PKG02', 'Bảo hiểm Ô tô Liberty', 1000000000, 15000000),
('PKG03', 'Bảo hiểm Nhân thọ An Bình', 2000000000, 25000000),
('PKG04', 'Bảo hiểm Du lịch Quốc tế', 100000000, 1000000),
('PKG05', 'Bảo hiểm Tai nạn 24/7', 200000000, 2500000);

-- Thêm dữ liệu mẫu vào bảng hợp đồng
INSERT INTO policies (policy_id, customer_id, package_id, start_date, end_date, status) VALUES
('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');

-- Thêm dữ liệu mẫu vào bảng yêu cầu bồi thường
INSERT INTO claims (claim_id, policy_id, claim_date, claim_amount, status) VALUES
('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
('CLM904', 'POL105', '2026-01-15', 2000000, 'Rejected'),
('CLM905', 'POL102', '2025-02-10', 120000000, 'Approved');

-- Thêm dữ liệu mẫu vào bảng lịch sử xử lý bồi thường
INSERT INTO claim_processing_log (log_id, claim_id, action_detail, recorded_at, processor) VALUES
('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00:00', 'Admin_01'),
('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30:00', 'Admin_01'),
('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00:00', 'Admin_02'),
('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00:00', 'Admin_03'),
('L005', 'CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30:00', 'Accountant_01');

-- Câu 1: Tăng phí bảo hiểm cơ bản thêm 15% cho các gói có hạn mức > 500.000.000 VNĐ
UPDATE insurance_packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;

-- Câu 2: Xóa nhật ký xử lý bồi thường ghi nhận trước ngày 17/6/2025
DELETE FROM claim_processing_log
WHERE recorded_at < '2025-06-17 00:00:00';

-- Câu 1: Liệt kê hợp đồng có trạng thái 'Active' và kết thúc trong năm 2026
SELECT * 
FROM policies 
WHERE status = 'Active' 
  AND YEAR(end_date) = 2026;

-- Câu 2: Lấy thông tin khách hàng có tên chứa 'Hoang' tham gia từ năm 2025
SELECT full_name, email 
FROM customers 
WHERE full_name LIKE '%Hoang%' 
  AND YEAR(join_date) >= 2025;

-- Câu 3: Top 3 yêu cầu bồi thường cao nhất, bỏ qua yêu cầu cao nhất (vị trí 2 đến 4)
SELECT * 
FROM claims 
ORDER BY claim_amount DESC 
LIMIT 3 OFFSET 1;

-- Câu 1: Hiển thị tên KH, tên gói BH, ngày bắt đầu HĐ và số tiền bồi thường
SELECT 
    c.full_name, 
    ip.package_name, 
    p.start_date, 
    cl.claim_amount
FROM customers c
JOIN policies p ON c.customer_id = p.customer_id
JOIN insurance_packages ip ON p.package_id = ip.package_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id;

-- Câu 2: Thống kê tổng tiền bồi thường 'Approved' của từng KH (chỉ hiển thị > 50.000.000 VNĐ)
SELECT 
    c.customer_id, 
    c.full_name, 
    SUM(cl.claim_amount) AS total_approved_amount
FROM customers c
JOIN policies p ON c.customer_id = p.customer_id
JOIN claims cl ON p.policy_id = cl.policy_id
WHERE cl.status = 'Approved'
GROUP BY c.customer_id, c.full_name
HAVING SUM(cl.claim_amount) > 50000000;

-- Câu 3: Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất
SELECT 
    ip.package_id, 
    ip.package_name, 
    COUNT(p.customer_id) AS total_customers
FROM insurance_packages ip
JOIN policies p ON ip.package_id = p.package_id
GROUP BY ip.package_id, ip.package_name
ORDER BY total_customers DESC
LIMIT 1;

-- Câu 1: Tạo Composite Index cho cột status và start_date trên bảng policies
CREATE INDEX idx_policy_status_date 
ON policies (status, start_date);

-- Câu 2: Tạo View tóm tắt thông tin khách hàng, số hợp đồng, tổng phí bảo hiểm
CREATE VIEW vw_customer_summary AS
SELECT 
    c.full_name, 
    COUNT(p.policy_id) AS total_policies, 
    SUM(ip.base_premium) AS total_premium
FROM customers c
LEFT JOIN policies p ON c.customer_id = p.customer_id
LEFT JOIN insurance_packages ip ON p.package_id = ip.package_id
GROUP BY c.customer_id, c.full_name;

DELIMITER $$



-- Câu 1: Procedure kiểm tra giới hạn bồi thường
CREATE PROCEDURE sp_check_claim_limit (
    IN p_claim_id VARCHAR(10),
    OUT p_message VARCHAR(20)
)
BEGIN
    DECLARE v_claim_amount DECIMAL(15,2);
    DECLARE v_max_limit DECIMAL(15,2);

    -- Lấy số tiền yêu cầu và hạn mức chi trả của gói bảo hiểm
    SELECT c.claim_amount, ip.max_limit
    INTO v_claim_amount, v_max_limit
    FROM claims c
    JOIN policies p ON c.policy_id = p.policy_id
    JOIN insurance_packages ip ON p.package_id = ip.package_id
    WHERE c.claim_id = p_claim_id;

    -- So sánh và gán giá trị đầu ra
    IF v_claim_amount > v_max_limit THEN
        SET p_message = 'Exceeded';
    ELSE
        SET p_message = 'Valid';
    END IF;
END$$

-- Câu 2: Procedure hủy hợp đồng có sử dụng Transaction
CREATE PROCEDURE sp_cancel_policy (
    IN p_policy_id VARCHAR(10)
)
BEGIN
    -- Bắt lỗi (Exception Handler): Tự động Rollback nếu có bất kỳ lỗi nào xảy ra
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    -- Bắt đầu giao dịch
    START TRANSACTION;

    -- Cập nhật trạng thái hợp đồng thành 'Cancelled'
    UPDATE policies
    SET status = 'Cancelled'
    WHERE policy_id = p_policy_id;

    -- Ghi nhật ký vào bảng log
    INSERT INTO claim_processing_log (log_id, claim_id, action_detail, recorded_at, processor)
    VALUES (UUID(), NULL, 'Customer requested cancellation', NOW(), 'System');

    -- Xác nhận giao dịch nếu thành công
    COMMIT;
END$$

DELIMITER ;

