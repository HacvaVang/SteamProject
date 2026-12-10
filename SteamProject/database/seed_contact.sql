-- SteamProject: fictional contact messages for development/testing.
-- Run after site_content.sql. Re-import skips existing seed email addresses.
SET NAMES utf8mb4;
USE game_store;
START TRANSACTION;

INSERT INTO site_contact_messages (name, email, phone, subject, message, status, created_at)
SELECT 'Nguyễn Minh Anh', 'contact.seed01@example.com', '', 'Không tải được game', 'Tôi đã mua game nhưng quá trình tải xuống liên tục bị gián đoạn.', 'unread', '2026-12-01 09:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed01@example.com')
UNION ALL
SELECT 'Trần Quốc Huy', 'contact.seed02@example.com', '', 'Lỗi thanh toán', 'Tôi đã thanh toán nhưng đơn hàng vẫn chưa được xác nhận.', 'read', '2026-12-01 10:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed02@example.com')
UNION ALL
SELECT 'Lê Hoàng Nam', 'contact.seed03@example.com', '', 'Yêu cầu hoàn tiền', 'Tôi muốn hỏi về điều kiện hoàn tiền cho game vừa mua.', 'replied', '2026-12-01 11:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed03@example.com')
UNION ALL
SELECT 'Phạm Thu Hà', 'contact.seed04@example.com', '', 'Quên mật khẩu', 'Tôi không nhận được email đặt lại mật khẩu.', 'unread', '2026-12-02 12:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed04@example.com')
UNION ALL
SELECT 'Võ Đức Long', 'contact.seed05@example.com', '', 'Góp ý giao diện', 'Mong cửa hàng bổ sung bộ lọc game theo mức giá.', 'read', '2026-12-02 13:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed05@example.com')
UNION ALL
SELECT 'Đặng Gia Bảo', 'contact.seed06@example.com', '', 'Lỗi giỏ hàng', 'Sản phẩm biến mất khi tôi tải lại trang giỏ hàng.', 'replied', '2026-12-02 14:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed06@example.com')
UNION ALL
SELECT 'Bùi Thanh Trúc', 'contact.seed07@example.com', '', 'Hỏi về khuyến mãi', 'Khi nào cửa hàng có đợt giảm giá tiếp theo?', 'unread', '2026-12-03 15:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed07@example.com')
UNION ALL
SELECT 'Đỗ Minh Khang', 'contact.seed08@example.com', '', 'Cấu hình game', 'Tôi muốn biết cấu hình tối thiểu trước khi mua game.', 'read', '2026-12-03 16:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed08@example.com')
UNION ALL
SELECT 'Hồ Ngọc Linh', 'contact.seed09@example.com', '', 'Bảo mật tài khoản', 'Tôi nhận thấy hoạt động đăng nhập bất thường.', 'replied', '2026-12-03 09:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed09@example.com')
UNION ALL
SELECT 'Ngô Tuấn Kiệt', 'contact.seed10@example.com', '', 'Hỗ trợ đơn hàng', 'Tôi cần kiểm tra lại thông tin đơn hàng đã mua.', 'unread', '2026-12-04 10:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed10@example.com')
UNION ALL
SELECT 'Nguyễn Minh Anh', 'contact.seed11@example.com', '', 'Không tải được game', 'Tôi đã mua game nhưng quá trình tải xuống liên tục bị gián đoạn.', 'read', '2026-12-04 11:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed11@example.com')
UNION ALL
SELECT 'Trần Quốc Huy', 'contact.seed12@example.com', '', 'Lỗi thanh toán', 'Tôi đã thanh toán nhưng đơn hàng vẫn chưa được xác nhận.', 'replied', '2026-12-04 12:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed12@example.com')
UNION ALL
SELECT 'Lê Hoàng Nam', 'contact.seed13@example.com', '', 'Yêu cầu hoàn tiền', 'Tôi muốn hỏi về điều kiện hoàn tiền cho game vừa mua.', 'unread', '2026-12-05 13:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed13@example.com')
UNION ALL
SELECT 'Phạm Thu Hà', 'contact.seed14@example.com', '', 'Quên mật khẩu', 'Tôi không nhận được email đặt lại mật khẩu.', 'read', '2026-12-05 14:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed14@example.com')
UNION ALL
SELECT 'Võ Đức Long', 'contact.seed15@example.com', '', 'Góp ý giao diện', 'Mong cửa hàng bổ sung bộ lọc game theo mức giá.', 'replied', '2026-12-05 15:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed15@example.com')
UNION ALL
SELECT 'Đặng Gia Bảo', 'contact.seed16@example.com', '', 'Lỗi giỏ hàng', 'Sản phẩm biến mất khi tôi tải lại trang giỏ hàng.', 'unread', '2026-12-06 16:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed16@example.com')
UNION ALL
SELECT 'Bùi Thanh Trúc', 'contact.seed17@example.com', '', 'Hỏi về khuyến mãi', 'Khi nào cửa hàng có đợt giảm giá tiếp theo?', 'read', '2026-12-06 09:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed17@example.com')
UNION ALL
SELECT 'Đỗ Minh Khang', 'contact.seed18@example.com', '', 'Cấu hình game', 'Tôi muốn biết cấu hình tối thiểu trước khi mua game.', 'replied', '2026-12-06 10:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed18@example.com')
UNION ALL
SELECT 'Hồ Ngọc Linh', 'contact.seed19@example.com', '', 'Bảo mật tài khoản', 'Tôi nhận thấy hoạt động đăng nhập bất thường.', 'unread', '2026-12-07 11:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed19@example.com')
UNION ALL
SELECT 'Ngô Tuấn Kiệt', 'contact.seed20@example.com', '', 'Hỗ trợ đơn hàng', 'Tôi cần kiểm tra lại thông tin đơn hàng đã mua.', 'read', '2026-12-07 12:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed20@example.com')
UNION ALL
SELECT 'Nguyễn Minh Anh', 'contact.seed21@example.com', '', 'Không tải được game', 'Tôi đã mua game nhưng quá trình tải xuống liên tục bị gián đoạn.', 'replied', '2026-12-07 13:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed21@example.com')
UNION ALL
SELECT 'Trần Quốc Huy', 'contact.seed22@example.com', '', 'Lỗi thanh toán', 'Tôi đã thanh toán nhưng đơn hàng vẫn chưa được xác nhận.', 'unread', '2026-12-08 14:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed22@example.com')
UNION ALL
SELECT 'Lê Hoàng Nam', 'contact.seed23@example.com', '', 'Yêu cầu hoàn tiền', 'Tôi muốn hỏi về điều kiện hoàn tiền cho game vừa mua.', 'read', '2026-12-08 15:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed23@example.com')
UNION ALL
SELECT 'Phạm Thu Hà', 'contact.seed24@example.com', '', 'Quên mật khẩu', 'Tôi không nhận được email đặt lại mật khẩu.', 'replied', '2026-12-08 16:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed24@example.com')
UNION ALL
SELECT 'Võ Đức Long', 'contact.seed25@example.com', '', 'Góp ý giao diện', 'Mong cửa hàng bổ sung bộ lọc game theo mức giá.', 'unread', '2026-12-09 09:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed25@example.com')
UNION ALL
SELECT 'Đặng Gia Bảo', 'contact.seed26@example.com', '', 'Lỗi giỏ hàng', 'Sản phẩm biến mất khi tôi tải lại trang giỏ hàng.', 'read', '2026-12-09 10:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed26@example.com')
UNION ALL
SELECT 'Bùi Thanh Trúc', 'contact.seed27@example.com', '', 'Hỏi về khuyến mãi', 'Khi nào cửa hàng có đợt giảm giá tiếp theo?', 'replied', '2026-12-09 11:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed27@example.com')
UNION ALL
SELECT 'Đỗ Minh Khang', 'contact.seed28@example.com', '', 'Cấu hình game', 'Tôi muốn biết cấu hình tối thiểu trước khi mua game.', 'unread', '2026-12-10 12:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed28@example.com')
UNION ALL
SELECT 'Hồ Ngọc Linh', 'contact.seed29@example.com', '', 'Bảo mật tài khoản', 'Tôi nhận thấy hoạt động đăng nhập bất thường.', 'read', '2026-12-10 13:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed29@example.com')
UNION ALL
SELECT 'Ngô Tuấn Kiệt', 'contact.seed30@example.com', '', 'Hỗ trợ đơn hàng', 'Tôi cần kiểm tra lại thông tin đơn hàng đã mua.', 'replied', '2026-12-10 14:00:00' WHERE NOT EXISTS (SELECT 1 FROM site_contact_messages WHERE email = 'contact.seed30@example.com');

COMMIT;
