-- MariaDB / XAMPP seed data for the game_store database.
-- Generated from storage/seeders.sql (SQLite) and adapted for MariaDB.
-- Import AFTER schema.sql:   mysql -u root game_store < seed.sql
-- Safe to run more than once (REPLACE / INSERT IGNORE / ON DUPLICATE KEY).
SET NAMES utf8mb4;
USE game_store;

-- Accounts (passwords are the same bcrypt hashes as the SQLite seed)
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status)
SELECT 1, role_id, 'admin', 'admin@steamproject.local', '$2y$12$c6ygcVPtGHedzbpZU2zWo.5qY.xukKTJIO25J6OyiPgpE0gQ3/pq2', 'Admin', 'active'
FROM roles WHERE role_key = 'admin'
ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status)
SELECT 2, role_id, 'player1', 'player1@steamproject.local', '$2y$12$eaGC4qHzaLLFZVlx0KVY3u0F5qyL.5Zl0NgkPNJJgy53DajIIf.v.', 'Player 1', 'active'
FROM roles WHERE role_key = 'user'
ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);

INSERT INTO games (game_id, steam_app_id, name, description, image_url, base_price, final_price, discount_check) VALUES (1, 730, 'Counter-Strike 2', 'Trong hai thập kỷ qua, Counter-Strike đã mang lại trải nghiệm thi đấu cao cấp, được nhào nặn bởi hàng triệu người chơi trên toàn cầu. Và giờ chương tiếp theo của câu chuyện CS chuẩn bị khởi màn. Đây là Counter-Strike 2.', 'steam_730.jpg', 0.00, 0.00, 0) ON DUPLICATE KEY UPDATE steam_app_id=VALUES(steam_app_id), name=VALUES(name), description=VALUES(description), image_url=VALUES(image_url), base_price=VALUES(base_price), final_price=VALUES(final_price), discount_check=VALUES(discount_check);
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (1, 'Hành động');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (1, 'Chơi miễn phí');
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (11, 'Counter-Strike 2 Update', 7, '2026-11-23 23:02:07', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (1, 11, 0.00);
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (12, 'Counter-Strike 2 Update', 7, '2026-11-19 00:57:59', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (1, 12, 0.00);
INSERT INTO games (game_id, steam_app_id, name, description, image_url, base_price, final_price, discount_check) VALUES (2, 570, 'Dota 2', 'Mỗi ngày, hàng triệu người chơi toàn cầu nhập vai một trong hàng trăm tướng Dota để tham chiến. Và dù là giờ chơi thứ 10 hay 10000, luôn có điều mới để khám phá. Được cập nhật thường xuyên để lối chơi, tính năng và tướng luôn tiến hóa, Dota 2 như có sức sống của riêng mình.', 'steam_570.jpg', 0.00, 0.00, 0) ON DUPLICATE KEY UPDATE steam_app_id=VALUES(steam_app_id), name=VALUES(name), description=VALUES(description), image_url=VALUES(image_url), base_price=VALUES(base_price), final_price=VALUES(final_price), discount_check=VALUES(discount_check);
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (2, 'Hành động');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (2, 'Chiến thuật');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (2, 'Chơi miễn phí');
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (21, '7.42a Gameplay Patch', 7, '2026-11-24 23:39:04', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (2, 21, 0.00);
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (22, '7.42 Gameplay Update', 7, '2026-11-18 20:00:46', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (2, 22, 0.00);
INSERT INTO games (game_id, steam_app_id, name, description, image_url, base_price, final_price, discount_check) VALUES (3, 1245620, 'ELDEN RING', 'THE CRITICALLY ACCLAIMED FANTASY ACTION RPG. Rise, Tarnished, and be guided by grace to brandish the power of the Elden Ring and become an Elden Lord in the Lands Between.', 'steam_1245620.jpg', 990000.00, 990000.00, 0) ON DUPLICATE KEY UPDATE steam_app_id=VALUES(steam_app_id), name=VALUES(name), description=VALUES(description), image_url=VALUES(image_url), base_price=VALUES(base_price), final_price=VALUES(final_price), discount_check=VALUES(discount_check);
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (3, 'Hành động');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (3, 'Nhập vai (RPG)');
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (31, 'Alexander, Warrior Jar Artisan Keycap has arrived!', 7, '2026-10-30 09:39:00', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (3, 31, 0.00);
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (32, 'STARSCOURGE RADAHN JOINS THE ELDEN RING FIGUARTS MINI SERIES', 7, '2026-10-05 10:00:24', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (3, 32, 0.00);
INSERT INTO games (game_id, steam_app_id, name, description, image_url, base_price, final_price, discount_check) VALUES (4, 413150, 'Stardew Valley', 'You''ve inherited your grandfather''s old farm plot in Stardew Valley. Armed with hand-me-down tools and a few coins, you set out to begin your new life. Can you learn to live off the land and turn these overgrown fields into a thriving home?', 'steam_413150.jpg', 165000.00, 165000.00, 0) ON DUPLICATE KEY UPDATE steam_app_id=VALUES(steam_app_id), name=VALUES(name), description=VALUES(description), image_url=VALUES(image_url), base_price=VALUES(base_price), final_price=VALUES(final_price), discount_check=VALUES(discount_check);
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (4, 'Indie');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (4, 'Nhập vai (RPG)');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (4, 'Mô phỏng');
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (41, 'Stardew Valley Merchandise Spotlight', 7, '2026-11-20 21:02:25', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (4, 41, 0.00);
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (42, 'Stardew Valley 10-year Anniversary', 7, '2026-02-26 23:40:00', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (4, 42, 0.00);
INSERT INTO games (game_id, steam_app_id, name, description, image_url, base_price, final_price, discount_check) VALUES (5, 1091500, 'Cyberpunk 2077', 'Cyberpunk 2077 is an open-world, action-adventure RPG set in the dark future of Night City — a dangerous megalopolis obsessed with power, glamor, and ceaseless body modification.', 'steam_1091500.jpg', 990000.00, 297000.00, 1) ON DUPLICATE KEY UPDATE steam_app_id=VALUES(steam_app_id), name=VALUES(name), description=VALUES(description), image_url=VALUES(image_url), base_price=VALUES(base_price), final_price=VALUES(final_price), discount_check=VALUES(discount_check);
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (5, 'Nhập vai (RPG)');
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (51, 'It’s All About You! — Cyberpunk: Edgerunners 2: The Next Edgerunners Legend', 7, '2026-11-27 14:20:26', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (5, 51, 70.00);
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (52, 'REDstreams – Cyberpunk: Edgerunners 2', 7, '2026-10-26 14:39:00', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (5, 52, 70.00);
INSERT INTO games (game_id, steam_app_id, name, description, image_url, base_price, final_price, discount_check) VALUES (6, 2868840, 'Slay the Spire 2', 'Tựa game xây dựng thẻ bài phong cách roguelike đỉnh cao nay đã có hậu bản! Xây dựng bộ bài độc đáo, chạm trán các sinh vật kỳ lạ và khám phá những cổ vật với sức mạnh vô song trong Slay the Spire 2!', 'steam_2868840.jpg', 312000.00, 312000.00, 0) ON DUPLICATE KEY UPDATE steam_app_id=VALUES(steam_app_id), name=VALUES(name), description=VALUES(description), image_url=VALUES(image_url), base_price=VALUES(base_price), final_price=VALUES(final_price), discount_check=VALUES(discount_check);
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (6, 'Indie');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (6, 'Chiến thuật');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (6, 'Truy cập sớm');
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (61, 'Slay the Spire 2: For Your Consideration', 7, '2026-11-26 22:57:22', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (6, 61, 0.00);
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (62, 'Beta Patch Notes - v0.114.0', 7, '2026-11-25 01:42:13', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (6, 62, 0.00);
INSERT INTO games (game_id, steam_app_id, name, description, image_url, base_price, final_price, discount_check) VALUES (7, 312520, 'Rain World', 'You are a nomadic slugcat, both predator and prey in a broken ecosystem. Grab your spear and brave the industrial wastes, hunting enough food to survive, but be wary— other, bigger creatures have the same plan... and slugcats look delicious.', 'steam_312520.jpg', 312500.00, 312500.00, 0) ON DUPLICATE KEY UPDATE steam_app_id=VALUES(steam_app_id), name=VALUES(name), description=VALUES(description), image_url=VALUES(image_url), base_price=VALUES(base_price), final_price=VALUES(final_price), discount_check=VALUES(discount_check);
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (7, 'Hành động');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (7, 'Phiêu lưu');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (7, 'Indie');
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (71, 'Lost in Cult Design Works Book!', 7, '2026-09-29 17:00:57', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (7, 71, 0.00);
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (72, 'New Merch! Rain World: Anthology Edition', 7, '2026-09-06 19:30:24', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (7, 72, 0.00);
INSERT INTO games (game_id, steam_app_id, name, description, image_url, base_price, final_price, discount_check) VALUES (8, 367520, 'Hollow Knight', 'Forge your own path in Hollow Knight! An epic action adventure through a vast ruined kingdom of insects and heroes. Explore twisting caverns, battle tainted creatures and befriend bizarre bugs, all in a classic, hand-drawn 2D style.', 'steam_367520.jpg', 165000.00, 165000.00, 0) ON DUPLICATE KEY UPDATE steam_app_id=VALUES(steam_app_id), name=VALUES(name), description=VALUES(description), image_url=VALUES(image_url), base_price=VALUES(base_price), final_price=VALUES(final_price), discount_check=VALUES(discount_check);
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (8, 'Hành động');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (8, 'Phiêu lưu');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (8, 'Indie');
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (81, 'Patch Version 1.5.12620 Now Live', 7, '2026-03-27 04:25:36', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (8, 81, 0.00);
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (82, 'Patch Version 1.5.12459 Now Live', 7, '2026-02-05 23:28:25', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (8, 82, 0.00);
INSERT INTO games (game_id, steam_app_id, name, description, image_url, base_price, final_price, discount_check) VALUES (9, 1030300, 'Hollow Knight: Silksong', 'Discover a vast, haunted kingdom in Hollow Knight: Silksong! Explore, fight and survive as you ascend to the peak of a land ruled by silk and song.', 'steam_1030300.jpg', 220000.00, 220000.00, 0) ON DUPLICATE KEY UPDATE steam_app_id=VALUES(steam_app_id), name=VALUES(name), description=VALUES(description), image_url=VALUES(image_url), base_price=VALUES(base_price), final_price=VALUES(final_price), discount_check=VALUES(discount_check);
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (9, 'Hành động');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (9, 'Phiêu lưu');
INSERT IGNORE INTO game_tags (game_id, tag) VALUES (9, 'Indie');
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (91, 'Hollow Knight: Silksong - Sea of Sorrow, free for all players December 11!', 7, '2026-11-27 15:12:40', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (9, 91, 0.00);
INSERT INTO news (news_id, name, duration, date_start, date_end) VALUES (92, 'Patch Version 1.0.30000 Now Live', 7, '2026-03-16 03:24:05', NULL) ON DUPLICATE KEY UPDATE name=VALUES(name), duration=VALUES(duration), date_start=VALUES(date_start), date_end=VALUES(date_end);
INSERT IGNORE INTO game_news (game_id, news_id, pct_discounted) VALUES (9, 92, 0.00);

-- Editorial articles (what /admin/news manages and /news displays)
INSERT INTO product_news (game_id, category_id, author_id, title, slug, excerpt, content, status, published_at, meta_title, meta_description, keywords)
SELECT 1, c.category_id, 1,
  'Counter-Strike 2: bản cập nhật cân bằng bản đồ',
  'counter-strike-2-can-bang-ban-do',
  'Valve tinh chỉnh bản đồ thi đấu và sửa nhiều lỗi hiển thị trong bản cập nhật mới nhất.',
  '<p>Bản cập nhật mới tinh chỉnh các điểm giao tranh trên những bản đồ thi đấu phổ biến và sửa lỗi hiển thị khói.</p><h2>Thay đổi chính</h2><ul><li>Cân bằng lại vị trí đặt bom</li><li>Sửa lỗi âm thanh bước chân</li><li>Cải thiện hiệu năng trên máy cấu hình thấp</li></ul><p>Người chơi nên khởi động lại Steam để nhận bản vá đầy đủ.</p>',
  'published', '2026-11-20 12:00:00', 'CS2 cập nhật cân bằng bản đồ', 'Tóm tắt các thay đổi mới nhất của Counter-Strike 2.', 'counter-strike 2, cập nhật, bản đồ'
FROM news_categories c WHERE c.slug = 'cap-nhat'
ON DUPLICATE KEY UPDATE title = VALUES(title);

INSERT INTO product_news (game_id, category_id, author_id, title, slug, excerpt, content, status, published_at, keywords)
SELECT 2, c.category_id, 1,
  'Dota 2: sự kiện cuối năm bắt đầu',
  'dota-2-su-kien-cuoi-nam',
  'Sự kiện cuối năm mang đến nhiệm vụ mới, phần thưởng giới hạn và chế độ chơi vui nhộn.',
  '<p>Sự kiện cuối năm đã chính thức khởi động với nhiều nhiệm vụ hằng ngày và phần thưởng giới hạn thời gian.</p><p>Hoàn thành nhiệm vụ để nhận vật phẩm trang trí độc quyền cho hồ sơ của bạn.</p>',
  'published', '2026-11-25 12:00:00', 'dota 2, sự kiện'
FROM news_categories c WHERE c.slug = 'su-kien'
ON DUPLICATE KEY UPDATE title = VALUES(title);

INSERT INTO product_news (game_id, category_id, author_id, title, slug, excerpt, content, status, keywords)
SELECT 3, c.category_id, 1,
  'Elden Ring: hướng dẫn xây dựng nhân vật đầu game',
  'elden-ring-huong-dan-nhan-vat-dau-game',
  'Bản nháp hướng dẫn chọn lớp nhân vật và chỉ số cho người mới bắt đầu.',
  '<p>Bài hướng dẫn đang được biên soạn. Nội dung sẽ giúp người chơi mới chọn lớp nhân vật phù hợp.</p>',
  'draft', 'elden ring, hướng dẫn'
FROM news_categories c WHERE c.slug = 'huong-dan'
ON DUPLICATE KEY UPDATE title = VALUES(title);

INSERT INTO product_news_comments (article_id, account_id, content, status)
SELECT a.article_id, 2, 'Cảm ơn bản tóm tắt, mong có thêm bản vá sớm!', 'approved'
FROM product_news a WHERE a.slug = 'counter-strike-2-can-bang-ban-do'
  AND NOT EXISTS (SELECT 1 FROM product_news_comments x WHERE x.article_id = a.article_id AND x.account_id = 2);
