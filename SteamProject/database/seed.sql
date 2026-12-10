-- MariaDB / XAMPP seed data for the game_store database.
-- MySQL/MariaDB sample seed for game_store.
-- Import AFTER schema.sql:   mysql -u root game_store < seed.sql
-- Existing databases need migration_support_content.sql before this seed file.
-- Import AFTER schema.sql:   mysql -u root -p game_store < database/seed.sql
-- This file seeds catalog/editorial data, not user accounts.
-- Seed editorial articles only when an active account already exists.
-- Safe to run more than once (INSERT IGNORE / ON DUPLICATE KEY).
SET NAMES utf8mb4;
USE game_store;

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

-- FAQ support articles and moderated community Q&A examples.
-- Fixed IDs and upserts keep these starter records repeatable on re-import.
INSERT INTO faq_articles (id, title, category, body_json, updated_at) VALUES
(1, 'How to request a refund', 'Purchases & Refunds', '[{"p":"You can request a refund for eligible purchases from your account purchase history."},{"h":"Before you submit a request"},{"ul":["Open the purchase details from your account.","Choose the refund option and select a reason.","Submit the request and check your email for updates."]},{"p":"Refund eligibility depends on the purchase and playtime. Check the store policy for the latest details."}]', '2026-11-20 12:00:00'),
(2, 'I forgot my account name or password', 'Account', '[{"p":"Use the account recovery option on the sign-in page to find your account or reset your password."},{"ol":["Choose the account recovery link.","Enter the email address or phone number linked to the account.","Follow the verification steps in the message you receive."]}]', '2026-11-18 12:00:00'),
(3, 'Why is my game download slow?', 'Steam Client', '[{"p":"Download speed can be affected by other network activity, your selected download region, or local storage performance."},{"h":"Things to try"},{"ul":["Pause other downloads and streaming.","Choose a nearby download region in Settings.","Restart the client and your router."]}]', '2026-11-16 12:00:00'),
(4, 'How do I report abusive content?', 'Community', '[{"p":"Use the Report option on the post or comment and choose the reason that best describes the issue. A moderator will review the report."}]', '2026-11-14 12:00:00')
ON DUPLICATE KEY UPDATE title=VALUES(title), category=VALUES(category), body_json=VALUES(body_json), updated_at=VALUES(updated_at);

INSERT INTO qa_questions (id, title, body, author, created_at, views, votes, tags_json, status) VALUES
(1, 'Game crashes on launch after the latest update', 'Since the latest patch the game closes right after the logo screen. I already restarted my PC. What should I try next?', 'safe_user', '2026-11-18 10:00:00', 312, 14, '["crash","windows"]', 'approved'),
(2, 'How do I import custom charts into the song list?', 'I exported a chart from the editor, but it does not show up in the song list. Is there another step?', 'unkindled1', '2026-11-21 09:30:00', 98, 6, '["modding","charts"]', 'approved'),
(3, 'Can I request a refund after playing for three hours?', 'I bought a game last week and played about three hours. Can I still submit a refund request?', 'gabe_fan', '2026-11-15 16:45:00', 540, 9, '["refund","purchases"]', 'approved'),
(4, 'What settings help reduce stuttering?', 'I get short freezes when entering a new area. Which settings should I check first?', 'new_user', '2026-11-24 08:15:00', 0, 0, '["performance","settings"]', 'pending')
ON DUPLICATE KEY UPDATE title=VALUES(title), body=VALUES(body), author=VALUES(author), created_at=VALUES(created_at), views=VALUES(views), votes=VALUES(votes), tags_json=VALUES(tags_json), status=VALUES(status);

INSERT INTO qa_answers (id, question_id, body, author, created_at, votes, accepted, status) VALUES
(1, 1, 'Verify the game files from the game Properties window, then restart the client. That fixed the same crash for me.', 'pixel_pete', '2026-11-19 11:00:00', 22, 1, 'approved'),
(2, 1, 'Try updating your graphics driver as well. The latest patch may require a newer version.', 'modder99', '2026-11-20 13:00:00', 5, 0, 'approved'),
(3, 2, 'Check that the exported chart is in the custom charts folder the game reads, then restart the game so it rescans the folder.', 'saigon_gamer', '2026-11-22 09:00:00', 4, 0, 'approved'),
(4, 3, 'You can still submit a request and explain the situation. The store will review it against the current refund policy.', 'helpful_player', '2026-11-16 17:10:00', 11, 0, 'approved'),
(5, 1, 'You can also use the client option to repair the installation, then restart the game.', 'helper_new', '2026-11-21 12:00:00', 0, 0, 'pending')
ON DUPLICATE KEY UPDATE question_id=VALUES(question_id), body=VALUES(body), author=VALUES(author), created_at=VALUES(created_at), votes=VALUES(votes), accepted=VALUES(accepted), status=VALUES(status);

INSERT INTO about_page_content (id, stats_json, features_json, team_json) VALUES
(1,
 '[{"value":"1,000+","label":"Games"},{"value":"50,000+","label":"Players"},{"value":"24/7","label":"Community"}]',
 '[{"title":"Discover","text":"Browse a growing catalog of games with detailed pages, screenshots and system requirements."},{"title":"Play","text":"Buy a game, add it to your library and jump in with a few clicks."},{"title":"Connect","text":"Join community hubs to share guides, reviews, artwork and discussions with other players."}]',
 '[{"name":"Member One","role":"Project Lead / Backend","avatar_url":""},{"name":"Member Two","role":"Frontend","avatar_url":""},{"name":"Member Three","role":"Database","avatar_url":""},{"name":"Member Four","role":"Community / News","avatar_url":""}]'
)
ON DUPLICATE KEY UPDATE stats_json=VALUES(stats_json), features_json=VALUES(features_json), team_json=VALUES(team_json);

-- Extra support records intentionally extend beyond the 10-item list page size.
INSERT INTO faq_articles (id, title, category, body_json, updated_at) VALUES
(5, 'How can I update my account email?', 'Account', '[{"p":"Open your account details and choose the option to change your contact email. Confirm the change using the verification message sent to your current address."}]', '2026-11-13 12:00:00'),
(6, 'How do I protect my account?', 'Account', '[{"p":"Use a unique password, keep your recovery email current, and never share sign-in codes. Enable any additional sign-in protection available to your account."}]', '2026-11-12 12:00:00'),
(7, 'Where can I find my purchase history?', 'Purchases & Refunds', '[{"p":"Sign in and open your account details. Your purchase history lists recent transactions and links to their receipts and support options."}]', '2026-11-11 12:00:00'),
(8, 'How do I add a game to my wishlist?', 'Purchases & Refunds', '[{"p":"Open the game store page and select the wishlist control. You can review or remove saved games from your account wishlist."}]', '2026-11-10 12:00:00'),
(9, 'How do I change the download region?', 'Steam Client', '[{"p":"Open client Settings and find the Downloads section. Choose a nearby region, then restart the download if the change does not take effect immediately."}]', '2026-11-09 12:00:00'),
(10, 'How do I clear the download cache?', 'Steam Client', '[{"p":"Open client Settings, choose Downloads, and select the option to clear the download cache. You may need to sign in again afterward."}]', '2026-11-08 12:00:00'),
(11, 'Where can I find community guides?', 'Community', '[{"p":"Open a game community hub and choose its Guides section. You can browse guides by popularity or search for a specific topic."}]', '2026-11-07 12:00:00'),
(12, 'How do I edit a community post?', 'Community', '[{"p":"Open the post menu and choose Edit when the option is available. Follow the community rules when updating your post."}]', '2026-11-06 12:00:00')
ON DUPLICATE KEY UPDATE title=VALUES(title), category=VALUES(category), body_json=VALUES(body_json), updated_at=VALUES(updated_at);

INSERT INTO qa_questions (id, title, body, author, created_at, views, votes, tags_json, status) VALUES
(5, 'What should I do if a game has no sound?', 'The game launches normally, but I cannot hear audio in game. Which settings should I check?', 'audio_player', '2026-11-23 14:10:00', 84, 3, '["audio","settings"]', 'approved'),
(6, 'Can I move an installed game to another drive?', 'I am running low on disk space and would like to move an installed game without downloading it again.', 'drive_space', '2026-11-22 13:20:00', 126, 7, '["storage","install"]', 'approved'),
(7, 'How can I find my saved screenshots?', 'I used the in-game screenshot shortcut. Where does the client store the images?', 'snap_hunter', '2026-11-21 12:30:00', 67, 2, '["screenshots","client"]', 'approved'),
(8, 'Why does my controller not work in one game?', 'The controller works in other games, but this title does not detect it. Is there a per-game setting?', 'pad_user', '2026-11-20 11:40:00', 190, 8, '["controller","settings"]', 'approved'),
(9, 'How do I check a game file integrity?', 'A game crashes after loading. I want to check whether any installed files are missing or damaged.', 'file_check', '2026-11-19 10:50:00', 154, 5, '["crash","install"]', 'approved'),
(10, 'Can I hide a game from my library?', 'I want to keep a game in my account but remove it from the main library list. Is that possible?', 'library_sorter', '2026-11-18 10:00:00', 75, 1, '["library","account"]', 'approved'),
(11, 'How do I change the language for one game?', 'The client language is correct, but I want one game to use a different supported language.', 'language_switch', '2026-11-17 09:10:00', 118, 4, '["language","settings"]', 'approved'),
(12, 'What can I try when a game will not update?', 'The update remains queued even after I restart the client. How can I get it moving again?', 'patch_waiter', '2026-11-16 08:20:00', 209, 6, '["downloads","updates"]', 'approved'),
(20, 'Pending sample question 1: game launch options', 'Which launch options are useful for troubleshooting a game that closes during startup?', 'pending_member1', '2026-11-25 08:01:00', 0, 0, '["launch","troubleshooting"]', 'pending'),
(21, 'Pending sample question 2: cloud saves', 'My save data did not appear on a second computer. What should I check before starting again?', 'pending_member2', '2026-11-25 08:02:00', 0, 0, '["cloud","saves"]', 'pending'),
(22, 'Pending sample question 3: storage space', 'How much free disk space should I leave for a large game update?', 'pending_member3', '2026-11-25 08:03:00', 0, 0, '["storage","updates"]', 'pending'),
(23, 'Pending sample question 4: multiplayer connection', 'I can browse the store but cannot join a multiplayer lobby. What connection checks should I try?', 'pending_member4', '2026-11-25 08:04:00', 0, 0, '["multiplayer","network"]', 'pending'),
(24, 'Pending sample question 5: game language', 'The language setting changed back after an update. Is there another place to set it?', 'pending_member5', '2026-11-25 08:05:00', 0, 0, '["language","settings"]', 'pending'),
(25, 'Pending sample question 6: controller layout', 'Can I save a custom controller layout and use it only for one game?', 'pending_member6', '2026-11-25 08:06:00', 0, 0, '["controller","configuration"]', 'pending'),
(26, 'Pending sample question 7: screenshots', 'Is there a way to change the folder used for game screenshots?', 'pending_member7', '2026-11-25 08:07:00', 0, 0, '["screenshots","storage"]', 'pending'),
(27, 'Pending sample question 8: download speed', 'My download speed changes a lot during the day. Which client settings can affect it?', 'pending_member8', '2026-11-25 08:08:00', 0, 0, '["downloads","network"]', 'pending'),
(28, 'Pending sample question 9: family sharing', 'Can two people in one household use the same game library at different times?', 'pending_member9', '2026-11-25 08:09:00', 0, 0, '["library","account"]', 'pending'),
(29, 'Pending sample question 10: game crashes', 'A game started crashing after I installed a graphics driver update. What should I check first?', 'pending_member10', '2026-11-25 08:10:00', 0, 0, '["crash","drivers"]', 'pending')
ON DUPLICATE KEY UPDATE title=VALUES(title), body=VALUES(body), author=VALUES(author), created_at=VALUES(created_at), views=VALUES(views), votes=VALUES(votes), tags_json=VALUES(tags_json), status=VALUES(status);

INSERT INTO qa_answers (id, question_id, body, author, created_at, votes, accepted, status) VALUES
(6, 4, 'Pending sample answer 1: Try lowering the shadow quality and checking whether the game is installed on a healthy drive.', 'answer_member1', '2026-11-25 09:01:00', 0, 0, 'pending'),
(7, 20, 'Pending sample answer 2: Start with the default launch settings, then add one troubleshooting option at a time.', 'answer_member2', '2026-11-25 09:02:00', 0, 0, 'pending'),
(8, 21, 'Pending sample answer 3: Check that cloud sync finished on the first computer before opening the game on the second.', 'answer_member3', '2026-11-25 09:03:00', 0, 0, 'pending'),
(9, 22, 'Pending sample answer 4: Leave enough room for both the downloaded update and temporary installation files.', 'answer_member4', '2026-11-25 09:04:00', 0, 0, 'pending'),
(10, 23, 'Pending sample answer 5: Restart the router and check that the game is allowed through your firewall.', 'answer_member5', '2026-11-25 09:05:00', 0, 0, 'pending'),
(11, 24, 'Pending sample answer 6: Check the game properties for its own language selection after changing the client setting.', 'answer_member6', '2026-11-25 09:06:00', 0, 0, 'pending'),
(12, 25, 'Pending sample answer 7: Save the layout from the game controller settings page and select it for that title.', 'answer_member7', '2026-11-25 09:07:00', 0, 0, 'pending'),
(13, 26, 'Pending sample answer 8: Check the screenshot manager settings for the current folder and storage location.', 'answer_member8', '2026-11-25 09:08:00', 0, 0, 'pending'),
(14, 27, 'Pending sample answer 9: Compare the selected download region and any bandwidth limit in client settings.', 'answer_member9', '2026-11-25 09:09:00', 0, 0, 'pending'),
(15, 28, 'Pending sample answer 10: Review the sharing settings and check whether another device is currently using the library.', 'answer_member10', '2026-11-25 09:10:00', 0, 0, 'pending')
ON DUPLICATE KEY UPDATE question_id=VALUES(question_id), body=VALUES(body), author=VALUES(author), created_at=VALUES(created_at), votes=VALUES(votes), accepted=VALUES(accepted), status=VALUES(status);

-- Editorial articles (what /admin/news manages and /news displays)
INSERT INTO product_news (game_id, category_id, author_id, title, slug, excerpt, content, status, published_at, meta_title, meta_description, keywords)
SELECT 1, c.category_id, u.account_id,
  'Counter-Strike 2: bản cập nhật cân bằng bản đồ',
  'counter-strike-2-can-bang-ban-do',
  'Valve tinh chỉnh bản đồ thi đấu và sửa nhiều lỗi hiển thị trong bản cập nhật mới nhất.',
  '<p>Bản cập nhật mới tinh chỉnh các điểm giao tranh trên những bản đồ thi đấu phổ biến và sửa lỗi hiển thị khói.</p><h2>Thay đổi chính</h2><ul><li>Cân bằng lại vị trí đặt bom</li><li>Sửa lỗi âm thanh bước chân</li><li>Cải thiện hiệu năng trên máy cấu hình thấp</li></ul><p>Người chơi nên khởi động lại Steam để nhận bản vá đầy đủ.</p>',
  'published', '2026-11-20 12:00:00', 'CS2 cập nhật cân bằng bản đồ', 'Tóm tắt các thay đổi mới nhất của Counter-Strike 2.', 'counter-strike 2, cập nhật, bản đồ'
FROM news_categories c
JOIN users u ON u.status = 'active'
WHERE c.slug = 'cap-nhat'
ORDER BY u.account_id
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title);

INSERT INTO product_news (game_id, category_id, author_id, title, slug, excerpt, content, status, published_at, keywords)
SELECT 2, c.category_id, u.account_id,
  'Dota 2: sự kiện cuối năm bắt đầu',
  'dota-2-su-kien-cuoi-nam',
  'Sự kiện cuối năm mang đến nhiệm vụ mới, phần thưởng giới hạn và chế độ chơi vui nhộn.',
  '<p>Sự kiện cuối năm đã chính thức khởi động với nhiều nhiệm vụ hằng ngày và phần thưởng giới hạn thời gian.</p><p>Hoàn thành nhiệm vụ để nhận vật phẩm trang trí độc quyền cho hồ sơ của bạn.</p>',
  'published', '2026-11-25 12:00:00', 'dota 2, sự kiện'
FROM news_categories c
JOIN users u ON u.status = 'active'
WHERE c.slug = 'su-kien'
ORDER BY u.account_id
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title);

INSERT INTO product_news (game_id, category_id, author_id, title, slug, excerpt, content, status, keywords)
SELECT 3, c.category_id, u.account_id,
  'Elden Ring: hướng dẫn xây dựng nhân vật đầu game',
  'elden-ring-huong-dan-nhan-vat-dau-game',
  'Bản nháp hướng dẫn chọn lớp nhân vật và chỉ số cho người mới bắt đầu.',
  '<p>Bài hướng dẫn đang được biên soạn. Nội dung sẽ giúp người chơi mới chọn lớp nhân vật phù hợp.</p>',
  'draft', 'elden ring, hướng dẫn'
FROM news_categories c
JOIN users u ON u.status = 'active'
WHERE c.slug = 'huong-dan'
ORDER BY u.account_id
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title);

INSERT INTO product_news_comments (article_id, account_id, content, status)
SELECT a.article_id, u.account_id, 'Cảm ơn bản tóm tắt, mong có thêm bản vá sớm!', 'approved'
FROM product_news a
JOIN users u ON u.status = 'active'
WHERE a.slug = 'counter-strike-2-can-bang-ban-do'
  AND NOT EXISTS (
    SELECT 1 FROM product_news_comments x
    WHERE x.article_id = a.article_id AND x.account_id = u.account_id
  )
ORDER BY u.account_id
LIMIT 1;

-- Sample product reviews use the first active account, when one exists.
-- INSERT IGNORE preserves any review that account has already written.
INSERT IGNORE INTO reviews
  (account_id, game_id, rating_score, comment, is_recommended, hours_played, status, date_posted)
SELECT u.account_id, sample.game_id, sample.rating_score, sample.comment,
       sample.is_recommended, sample.hours_played, 'published', sample.date_posted
FROM (
  SELECT 1 AS game_id, 5 AS rating_score,
         'Fast rounds, great gunplay, and a high skill ceiling. Easy to keep coming back for one more match.' AS comment,
         1 AS is_recommended, 126.5 AS hours_played, '2026-11-18 14:20:00' AS date_posted
  UNION ALL SELECT 2, 4,
         'A huge amount to learn, with satisfying team fights once everyone gets into the match.',
         1, 84.0, '2026-11-19 09:15:00'
  UNION ALL SELECT 3, 5,
         'A memorable world to explore and challenging fights that feel rewarding when they finally click.',
         1, 92.3, '2026-11-20 21:05:00'
  UNION ALL SELECT 4, 5,
         'A cozy game with surprising depth. There is always another farm project or villager story to enjoy.',
         1, 57.8, '2026-11-21 17:40:00'
  UNION ALL SELECT 5, 4,
         'Night City is dense and full of memorable characters. The story and side quests are the highlights.',
         1, 63.2, '2026-11-22 11:30:00'
  UNION ALL SELECT 6, 4,
         'Great deck-building runs and plenty of decisions to make. Early access still has rough edges.',
         1, 18.6, '2026-11-23 16:10:00'
  UNION ALL SELECT 7, 4,
         'A strange and demanding survival adventure. It takes patience, but its world feels unlike anything else.',
         1, 31.4, '2026-11-24 20:55:00'
  UNION ALL SELECT 8, 5,
         'Beautiful art, tight controls, and a world full of secrets. Exploring every corner is a joy.',
         1, 44.7, '2026-11-25 13:25:00'
  UNION ALL SELECT 9, 5,
         'The movement and combat feel excellent, and the new kingdom is packed with things to discover.',
         1, 22.1, '2026-11-26 18:00:00'
) AS sample
JOIN games g ON g.game_id = sample.game_id
JOIN (SELECT account_id FROM users WHERE status = 'active' ORDER BY account_id LIMIT 1) AS u;
