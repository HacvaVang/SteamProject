-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Máy chủ: localhost
-- Thời gian đã tạo: Th12 11, 2026 lúc 01:51 AM
-- Phiên bản máy phục vụ: 10.4.28-MariaDB
-- Phiên bản PHP: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Cơ sở dữ liệu: `game_store`
--

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `about_page_content`
--

CREATE TABLE `about_page_content` (
  `id` tinyint(3) UNSIGNED NOT NULL,
  `stats_json` longtext NOT NULL,
  `features_json` longtext NOT NULL,
  `team_json` longtext NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Đang đổ dữ liệu cho bảng `about_page_content`
--

INSERT INTO `about_page_content` (`id`, `stats_json`, `features_json`, `team_json`, `updated_at`) VALUES
(1, '[{\"value\":\"1,000+\",\"label\":\"Games\"},{\"value\":\"50,000+\",\"label\":\"Players\"},{\"value\":\"24/7\",\"label\":\"Community\"},{\"value\":\"ahhaah\",\"label\":\"hhaha\"}]', '[{\"title\":\"Discover\",\"text\":\"Browse a growing catalog of games with detailed pages, screenshots and system requirements.\"},{\"title\":\"Play\",\"text\":\"Buy a game, add it to your library and jump in with a few clicks.\"},{\"title\":\"Connect\",\"text\":\"Join community hubs to share guides, reviews, artwork and discussions with other players.\"}]', '[{\"name\":\"Member One\",\"role\":\"Project Lead / Backend\",\"avatar_url\":\"\"},{\"name\":\"Member Two\",\"role\":\"Frontend\",\"avatar_url\":\"\"},{\"name\":\"Member Three\",\"role\":\"Database\",\"avatar_url\":\"\"},{\"name\":\"Member Four\",\"role\":\"Community / News\",\"avatar_url\":\"\"}]', '2026-12-11 07:41:56');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `carts`
--

CREATE TABLE `carts` (
  `cart_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `status` enum('active','converted','abandoned') NOT NULL DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `cart_items`
--

CREATE TABLE `cart_items` (
  `cart_item_id` bigint(20) UNSIGNED NOT NULL,
  `cart_id` bigint(20) UNSIGNED NOT NULL,
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `quantity` smallint(5) UNSIGNED NOT NULL DEFAULT 1,
  `unit_price` bigint(20) UNSIGNED NOT NULL,
  `added_at` timestamp NOT NULL DEFAULT current_timestamp()
) ;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `categories`
--

CREATE TABLE `categories` (
  `category_id` int(10) UNSIGNED NOT NULL,
  `parent_id` int(10) UNSIGNED DEFAULT NULL,
  `name` varchar(100) NOT NULL,
  `slug` varchar(120) NOT NULL,
  `description` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `comment_reports`
--

CREATE TABLE `comment_reports` (
  `report_id` bigint(20) UNSIGNED NOT NULL,
  `comment_type` enum('article','community') NOT NULL,
  `comment_id` bigint(20) UNSIGNED NOT NULL,
  `reporter_id` bigint(20) UNSIGNED NOT NULL,
  `reason` varchar(500) NOT NULL,
  `status` enum('open','reviewed','dismissed','actioned') NOT NULL DEFAULT 'open',
  `reviewed_by` bigint(20) UNSIGNED DEFAULT NULL,
  `reviewed_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `community_posts`
--

CREATE TABLE `community_posts` (
  `post_id` bigint(20) UNSIGNED NOT NULL,
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `post_type` enum('Discussion','Artwork','Screenshot','Video','Guide') NOT NULL,
  `title` varchar(150) NOT NULL,
  `body` longtext NOT NULL,
  `guide_category` varchar(80) DEFAULT NULL,
  `sub_category` varchar(80) DEFAULT NULL,
  `media_id` bigint(20) UNSIGNED DEFAULT NULL,
  `external_video_url` varchar(500) DEFAULT NULL,
  `is_pinned` tinyint(1) NOT NULL DEFAULT 0,
  `status` enum('published','pending','hidden','removed') NOT NULL DEFAULT 'published',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `community_posts`
--

INSERT INTO `community_posts` (`post_id`, `game_id`, `account_id`, `post_type`, `title`, `body`, `guide_category`, `sub_category`, `media_id`, `external_video_url`, `is_pinned`, `status`, `created_at`, `updated_at`) VALUES
(1001, 1, 106, 'Discussion', 'New to Counter-Strike 2? Ask your questions here', 'Welcome to the Counter-Strike 2 hub. Ask anything about getting started, controls or progression.\n\nBe kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', NULL, NULL, 1, 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1002, 1, 110, 'Discussion', 'What do you enjoy most about Counter-Strike 2?', 'Tell us what keeps you coming back to Counter-Strike 2.\n\nFavourite moments, features or small details all count.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1004, 1, 101, 'Discussion', 'Looking for people to play Counter-Strike 2 with', 'Looking for friendly players to play with in the evenings.\n\nDrop your region and playstyle below.', NULL, 'Looking for Group', NULL, NULL, 0, 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1005, 1, 102, 'Discussion', 'Performance and technical issues in Counter-Strike 2', 'Use this thread for crashes, stutter and other technical problems.\n\nPlease include your system and what you already tried.', NULL, 'Help & Troubleshooting', NULL, NULL, 0, 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1006, 1, 102, 'Discussion', 'Suggestions for future updates to Counter-Strike 2', 'What would you like to see added or changed in Counter-Strike 2?\n\nConstructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', NULL, NULL, 0, 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1007, 1, 107, 'Screenshot', 'My favourite moment in Counter-Strike 2', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1008, 1, 104, 'Screenshot', 'Progress after a long weekend', 'Quick capture from my last session.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1009, 1, 108, 'Screenshot', 'Found this by accident', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1010, 1, 104, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1011, 1, 106, 'Artwork', 'Fan art of Counter-Strike 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1012, 1, 108, 'Artwork', 'Pixel art tribute to Counter-Strike 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1013, 1, 109, 'Artwork', 'Concept sketch inspired by Counter-Strike 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1014, 1, 108, 'Video', 'Counter-Strike 2: first impressions', 'Unedited run with a short intro.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1015, 1, 101, 'Video', 'Counter-Strike 2 challenge run, no commentary', 'Recorded over a few sessions.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1016, 1, 106, 'Video', 'Counter-Strike 2 tips in five minutes', 'Quick overview for newcomers.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1017, 1, 110, 'Guide', 'Co-op guide: playing Counter-Strike 2 together', 'How to team up and get the most out of Counter-Strike 2 with a partner or a squad.\n\nSplit up roles early and talk through objectives before you start.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Counter-Strike 2.', 'Co-op', NULL, NULL, NULL, 0, 'published', '2026-10-31 14:32:04', '2026-10-31 14:32:04'),
(1018, 1, 103, 'Guide', 'Multiplayer guide: playing Counter-Strike 2 online', 'How to communicate and coordinate when playing Counter-Strike 2 with others.\n\nAgree on roles before you start and keep communication short and clear.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Counter-Strike 2.', 'Multiplayer', NULL, NULL, NULL, 0, 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1019, 1, 107, 'Guide', 'Gameplay basics: how Counter-Strike 2 really plays', 'A walkthrough of the core loop and systems in Counter-Strike 2.\n\nUnderstanding the core loop early makes every later decision easier.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Counter-Strike 2.', 'Gameplay Basics', NULL, NULL, NULL, 0, 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1020, 1, 102, 'Guide', 'Best settings, config and mods for Counter-Strike 2', 'How to set up graphics, audio, controls and mods for Counter-Strike 2.\n\nStart from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1021, 1, 106, 'Guide', 'Secrets and hidden content in Counter-Strike 2', 'Where to look for the things most players miss in Counter-Strike 2.\n\nCheck the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, NULL, NULL, 0, 'published', '2026-11-07 14:32:04', '2026-11-07 14:32:04'),
(1022, 1, 103, 'Guide', 'Full walkthrough for Counter-Strike 2', 'A start-to-finish route through Counter-Strike 2 with notes on the tricky parts.\n\nFollow the route once, then replay it your own way.', 'Walkthroughs', NULL, NULL, NULL, 0, 'published', '2026-10-29 14:32:04', '2026-10-29 14:32:04'),
(1023, 1, 106, 'Guide', 'Every game mode in Counter-Strike 2 explained', 'What each mode in Counter-Strike 2 offers and who it is best for.\n\nTry each mode at least once before settling on a favourite.', 'Game Modes', NULL, NULL, NULL, 0, 'published', '2026-10-29 14:32:04', '2026-10-29 14:32:04'),
(1024, 1, 109, 'Guide', 'Achievement checklist for Counter-Strike 2', 'A checklist of achievements in Counter-Strike 2 with tips for the hard ones.\n\nWork through the story-related ones first, then the long-term goals.', 'Achievements', NULL, NULL, NULL, 0, 'published', '2026-10-27 14:32:04', '2026-10-27 14:32:04'),
(1025, 1, 104, 'Guide', 'Character guide: who to play in Counter-Strike 2', 'Strengths, weaknesses and playstyles of the characters in Counter-Strike 2.\n\nPick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, NULL, NULL, 0, 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1026, 1, 103, 'Guide', 'Weapons guide for Counter-Strike 2', 'A comparison of the weapons in Counter-Strike 2 and when to use each.\n\nLearn a few weapons well rather than swapping constantly.', 'Weapons', NULL, NULL, NULL, 0, 'published', '2026-10-26 14:32:04', '2026-10-26 14:32:04'),
(1027, 1, 105, 'Guide', 'Best Workshop content for Counter-Strike 2', 'A curated list of community Workshop items worth trying in Counter-Strike 2.\n\nCheck the ratings and recent comments before subscribing.', 'Workshop', NULL, NULL, NULL, 0, 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1028, 1, 109, 'Guide', 'Maps and levels guide for Counter-Strike 2', 'Routes, landmarks and key locations across the maps in Counter-Strike 2.\n\nLearn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, NULL, NULL, 0, 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1029, 1, 103, 'Guide', 'Story and lore explained: Counter-Strike 2', 'The plot, world and background of Counter-Strike 2, with spoilers marked.\n\nRead item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, NULL, NULL, 0, 'published', '2026-10-18 14:32:04', '2026-10-18 14:32:04'),
(1030, 1, 103, 'Guide', 'Class guide: choosing your role in Counter-Strike 2', 'How the classes in Counter-Strike 2 differ and which one fits your playstyle.\n\nPick a class for its role in the team, then tune it to taste.', 'Classes', NULL, NULL, NULL, 0, 'published', '2026-11-15 14:32:04', '2026-11-15 14:32:04'),
(1031, 1, 110, 'Guide', 'Loot guide: where to find the best gear in Counter-Strike 2', 'Where the best rewards come from in Counter-Strike 2 and how to farm them efficiently.\n\nDo not hoard everything, decide early what you actually need.', 'Loot', NULL, NULL, NULL, 0, 'published', '2026-10-20 14:32:04', '2026-10-20 14:32:04'),
(1032, 1, 109, 'Guide', 'Crafting guide for Counter-Strike 2', 'Recipes, materials and the crafting priorities in Counter-Strike 2.\n\nCraft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, NULL, NULL, 0, 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1033, 1, 103, 'Guide', 'Trading guide for Counter-Strike 2', 'How trading and the economy work in Counter-Strike 2, and how to avoid bad deals.\n\nCompare prices across several listings and never rush a trade.', 'Trading', NULL, NULL, NULL, 0, 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1034, 2, 106, 'Discussion', 'New to Dota 2? Ask your questions here', 'Welcome to the Dota 2 hub. Ask anything about getting started, controls or progression.\n\nBe kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', NULL, NULL, 1, 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1035, 2, 101, 'Discussion', 'What do you enjoy most about Dota 2?', 'Tell us what keeps you coming back to Dota 2.\n\nFavourite moments, features or small details all count.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1036, 2, 109, 'Discussion', 'What is your go-to strategy right now?', 'Curious what everyone is playing at the moment.\n\nShare your approach and what you would change about it.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1037, 2, 106, 'Discussion', 'Looking for people to play Dota 2 with', 'Looking for friendly players to play with in the evenings.\n\nDrop your region and playstyle below.', NULL, 'Looking for Group', NULL, NULL, 0, 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1038, 2, 102, 'Discussion', 'Performance and technical issues in Dota 2', 'Use this thread for crashes, stutter and other technical problems.\n\nPlease include your system and what you already tried.', NULL, 'Help & Troubleshooting', NULL, NULL, 0, 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1039, 2, 101, 'Discussion', 'Suggestions for future updates to Dota 2', 'What would you like to see added or changed in Dota 2?\n\nConstructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', NULL, NULL, 0, 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1040, 2, 102, 'Screenshot', 'My favourite moment in Dota 2', 'Quick capture from my last session.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1041, 2, 109, 'Screenshot', 'Progress after a long weekend', 'Quick capture from my last session.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1042, 2, 107, 'Screenshot', 'Found this by accident', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1043, 2, 109, 'Screenshot', 'My settings and layout', 'Quick capture from my last session.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1044, 2, 109, 'Artwork', 'Fan art of Dota 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1045, 2, 110, 'Artwork', 'Pixel art tribute to Dota 2', 'Digital painting, about six hours.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1046, 2, 101, 'Artwork', 'Concept sketch inspired by Dota 2', 'Made over a couple of evenings.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1047, 2, 103, 'Video', 'Dota 2: first impressions', 'Quick overview for newcomers.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1048, 2, 108, 'Video', 'Dota 2 challenge run, no commentary', 'Unedited run with a short intro.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1049, 2, 103, 'Video', 'Dota 2 tips in five minutes', 'Recorded over a few sessions.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1050, 2, 106, 'Guide', 'Co-op guide: playing Dota 2 together', 'How to team up and get the most out of Dota 2 with a partner or a squad.\n\nSplit up roles early and talk through objectives before you start.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Dota 2.', 'Co-op', NULL, NULL, NULL, 0, 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1051, 2, 109, 'Guide', 'Multiplayer guide: playing Dota 2 online', 'How to communicate and coordinate when playing Dota 2 with others.\n\nAgree on roles before you start and keep communication short and clear.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Dota 2.', 'Multiplayer', NULL, NULL, NULL, 0, 'published', '2026-11-03 14:32:04', '2026-11-03 14:32:04'),
(1052, 2, 107, 'Guide', 'Gameplay basics: how Dota 2 really plays', 'A walkthrough of the core loop and systems in Dota 2.\n\nUnderstanding the core loop early makes every later decision easier.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Dota 2.', 'Gameplay Basics', NULL, NULL, NULL, 0, 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1053, 2, 105, 'Guide', 'Best settings, config and mods for Dota 2', 'How to set up graphics, audio, controls and mods for Dota 2.\n\nStart from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, NULL, NULL, 0, 'published', '2026-10-11 14:32:04', '2026-10-11 14:32:04'),
(1054, 2, 101, 'Guide', 'Secrets and hidden content in Dota 2', 'Where to look for the things most players miss in Dota 2.\n\nCheck the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, NULL, NULL, 0, 'published', '2026-10-21 14:32:04', '2026-10-21 14:32:04'),
(1055, 2, 102, 'Guide', 'Full walkthrough for Dota 2', 'A start-to-finish route through Dota 2 with notes on the tricky parts.\n\nFollow the route once, then replay it your own way.', 'Walkthroughs', NULL, NULL, NULL, 0, 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1056, 2, 106, 'Guide', 'Every game mode in Dota 2 explained', 'What each mode in Dota 2 offers and who it is best for.\n\nTry each mode at least once before settling on a favourite.', 'Game Modes', NULL, NULL, NULL, 0, 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1057, 2, 102, 'Guide', 'Achievement checklist for Dota 2', 'A checklist of achievements in Dota 2 with tips for the hard ones.\n\nWork through the story-related ones first, then the long-term goals.', 'Achievements', NULL, NULL, NULL, 0, 'published', '2026-11-06 14:32:04', '2026-11-06 14:32:04'),
(1058, 2, 105, 'Guide', 'Character guide: who to play in Dota 2', 'Strengths, weaknesses and playstyles of the characters in Dota 2.\n\nPick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, NULL, NULL, 0, 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1059, 2, 109, 'Guide', 'Weapons guide for Dota 2', 'A comparison of the weapons in Dota 2 and when to use each.\n\nLearn a few weapons well rather than swapping constantly.', 'Weapons', NULL, NULL, NULL, 0, 'published', '2026-11-05 14:32:04', '2026-11-05 14:32:04'),
(1060, 2, 108, 'Guide', 'Best Workshop content for Dota 2', 'A curated list of community Workshop items worth trying in Dota 2.\n\nCheck the ratings and recent comments before subscribing.', 'Workshop', NULL, NULL, NULL, 0, 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1061, 2, 110, 'Guide', 'Maps and levels guide for Dota 2', 'Routes, landmarks and key locations across the maps in Dota 2.\n\nLearn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, NULL, NULL, 0, 'published', '2026-10-15 14:32:04', '2026-10-15 14:32:04'),
(1062, 2, 106, 'Guide', 'Story and lore explained: Dota 2', 'The plot, world and background of Dota 2, with spoilers marked.\n\nRead item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, NULL, NULL, 0, 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1063, 2, 103, 'Guide', 'Class guide: choosing your role in Dota 2', 'How the classes in Dota 2 differ and which one fits your playstyle.\n\nPick a class for its role in the team, then tune it to taste.', 'Classes', NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1064, 2, 106, 'Guide', 'Loot guide: where to find the best gear in Dota 2', 'Where the best rewards come from in Dota 2 and how to farm them efficiently.\n\nDo not hoard everything, decide early what you actually need.', 'Loot', NULL, NULL, NULL, 0, 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1065, 2, 108, 'Guide', 'Crafting guide for Dota 2', 'Recipes, materials and the crafting priorities in Dota 2.\n\nCraft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, NULL, NULL, 0, 'published', '2026-10-25 14:32:04', '2026-10-25 14:32:04'),
(1066, 2, 110, 'Guide', 'Trading guide for Dota 2', 'How trading and the economy work in Dota 2, and how to avoid bad deals.\n\nCompare prices across several listings and never rush a trade.', 'Trading', NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1067, 3, 104, 'Discussion', 'New to ELDEN RING? Ask your questions here', 'Welcome to the ELDEN RING hub. Ask anything about getting started, controls or progression.\n\nBe kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', NULL, NULL, 1, 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1068, 3, 104, 'Discussion', 'What do you enjoy most about ELDEN RING?', 'Tell us what keeps you coming back to ELDEN RING.\n\nFavourite moments, features or small details all count.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1069, 3, 103, 'Discussion', 'Which build are you running right now?', 'Curious what everyone is playing at the moment.\n\nShare your build and what you would change about it.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1070, 3, 101, 'Discussion', 'Looking for people to play ELDEN RING with', 'Looking for friendly players to play with in the evenings.\n\nDrop your region and playstyle below.', NULL, 'Looking for Group', NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1071, 3, 109, 'Discussion', 'Performance and technical issues in ELDEN RING', 'Use this thread for crashes, stutter and other technical problems.\n\nPlease include your system and what you already tried.', NULL, 'Help & Troubleshooting', NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1072, 3, 109, 'Discussion', 'Suggestions for future updates to ELDEN RING', 'What would you like to see added or changed in ELDEN RING?\n\nConstructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', NULL, NULL, 0, 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1073, 3, 107, 'Screenshot', 'My favourite moment in ELDEN RING', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1074, 3, 101, 'Screenshot', 'Progress after a long weekend', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1075, 3, 103, 'Screenshot', 'Found this by accident', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1076, 3, 101, 'Screenshot', 'My settings and layout', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1077, 3, 105, 'Artwork', 'Fan art of ELDEN RING', 'Digital painting, about six hours.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1078, 3, 103, 'Artwork', 'Pixel art tribute to ELDEN RING', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1079, 3, 109, 'Artwork', 'Concept sketch inspired by ELDEN RING', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1080, 3, 109, 'Video', 'ELDEN RING: first impressions', 'Unedited run with a short intro.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1081, 3, 109, 'Video', 'ELDEN RING challenge run, no commentary', 'Recorded over a few sessions.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1082, 3, 101, 'Video', 'ELDEN RING tips in five minutes', 'Unedited run with a short intro.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1083, 3, 110, 'Guide', 'Co-op guide: playing ELDEN RING together', 'How to team up and get the most out of ELDEN RING with a partner or a squad.\n\nSplit up roles early and talk through objectives before you start.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in ELDEN RING.', 'Co-op', NULL, NULL, NULL, 0, 'published', '2026-11-15 14:32:04', '2026-11-15 14:32:04'),
(1084, 3, 102, 'Guide', 'Multiplayer guide: playing ELDEN RING online', 'How to communicate and coordinate when playing ELDEN RING with others.\n\nAgree on roles before you start and keep communication short and clear.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in ELDEN RING.', 'Multiplayer', NULL, NULL, NULL, 0, 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1085, 3, 109, 'Guide', 'Gameplay basics: how ELDEN RING really plays', 'A walkthrough of the core loop and systems in ELDEN RING.\n\nUnderstanding the core loop early makes every later decision easier.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in ELDEN RING.', 'Gameplay Basics', NULL, NULL, NULL, 0, 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1086, 3, 104, 'Guide', 'Best settings, config and mods for ELDEN RING', 'How to set up graphics, audio, controls and mods for ELDEN RING.\n\nStart from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, NULL, NULL, 0, 'published', '2026-10-12 14:32:04', '2026-10-12 14:32:04'),
(1087, 3, 110, 'Guide', 'Secrets and hidden content in ELDEN RING', 'Where to look for the things most players miss in ELDEN RING.\n\nCheck the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, NULL, NULL, 0, 'published', '2026-10-23 14:32:04', '2026-10-23 14:32:04'),
(1088, 3, 107, 'Guide', 'Full walkthrough for ELDEN RING', 'A start-to-finish route through ELDEN RING with notes on the tricky parts.\n\nFollow the route once, then replay it your own way.', 'Walkthroughs', NULL, NULL, NULL, 0, 'published', '2026-10-27 14:32:04', '2026-10-27 14:32:04'),
(1089, 3, 105, 'Guide', 'Every game mode in ELDEN RING explained', 'What each mode in ELDEN RING offers and who it is best for.\n\nTry each mode at least once before settling on a favourite.', 'Game Modes', NULL, NULL, NULL, 0, 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1090, 3, 106, 'Guide', 'Achievement checklist for ELDEN RING', 'A checklist of achievements in ELDEN RING with tips for the hard ones.\n\nWork through the story-related ones first, then the long-term goals.', 'Achievements', NULL, NULL, NULL, 0, 'published', '2026-10-15 14:32:04', '2026-10-15 14:32:04'),
(1091, 3, 110, 'Guide', 'Character guide: who to play in ELDEN RING', 'Strengths, weaknesses and playstyles of the characters in ELDEN RING.\n\nPick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, NULL, NULL, 0, 'published', '2026-10-28 14:32:04', '2026-10-28 14:32:04'),
(1092, 3, 109, 'Guide', 'Weapons guide for ELDEN RING', 'A comparison of the weapons in ELDEN RING and when to use each.\n\nLearn a few weapons well rather than swapping constantly.', 'Weapons', NULL, NULL, NULL, 0, 'published', '2026-10-24 14:32:04', '2026-10-24 14:32:04'),
(1093, 3, 109, 'Guide', 'Best Workshop content for ELDEN RING', 'A curated list of community Workshop items worth trying in ELDEN RING.\n\nCheck the ratings and recent comments before subscribing.', 'Workshop', NULL, NULL, NULL, 0, 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1094, 3, 110, 'Guide', 'Maps and levels guide for ELDEN RING', 'Routes, landmarks and key locations across the maps in ELDEN RING.\n\nLearn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, NULL, NULL, 0, 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1095, 3, 102, 'Guide', 'Story and lore explained: ELDEN RING', 'The plot, world and background of ELDEN RING, with spoilers marked.\n\nRead item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, NULL, NULL, 0, 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1096, 3, 102, 'Guide', 'Class guide: choosing your role in ELDEN RING', 'How the classes in ELDEN RING differ and which one fits your playstyle.\n\nPick a class for its role in the team, then tune it to taste.', 'Classes', NULL, NULL, NULL, 0, 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1097, 3, 109, 'Guide', 'Loot guide: where to find the best gear in ELDEN RING', 'Where the best rewards come from in ELDEN RING and how to farm them efficiently.\n\nDo not hoard everything, decide early what you actually need.', 'Loot', NULL, NULL, NULL, 0, 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1098, 3, 102, 'Guide', 'Crafting guide for ELDEN RING', 'Recipes, materials and the crafting priorities in ELDEN RING.\n\nCraft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, NULL, NULL, 0, 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1099, 3, 105, 'Guide', 'Trading guide for ELDEN RING', 'How trading and the economy work in ELDEN RING, and how to avoid bad deals.\n\nCompare prices across several listings and never rush a trade.', 'Trading', NULL, NULL, NULL, 0, 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1100, 4, 110, 'Discussion', 'New to Stardew Valley? Ask your questions here', 'Welcome to the Stardew Valley hub. Ask anything about getting started, controls or progression.\n\nBe kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', NULL, NULL, 1, 'published', '2026-11-07 14:32:04', '2026-11-07 14:32:04'),
(1101, 4, 108, 'Discussion', 'What do you enjoy most about Stardew Valley?', 'Tell us what keeps you coming back to Stardew Valley.\n\nFavourite moments, features or small details all count.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1102, 4, 103, 'Discussion', 'Show us your setup and daily routine', 'Post your layout, your schedule and what you are working on right now.\n\nAlways happy to steal good ideas.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1103, 4, 108, 'Discussion', 'Looking for people to play Stardew Valley with', 'Looking for friendly players to play with in the evenings.\n\nDrop your region and playstyle below.', NULL, 'Looking for Group', NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1104, 4, 105, 'Discussion', 'Performance and technical issues in Stardew Valley', 'Use this thread for crashes, stutter and other technical problems.\n\nPlease include your system and what you already tried.', NULL, 'Help & Troubleshooting', NULL, NULL, 0, 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1105, 4, 108, 'Discussion', 'Suggestions for future updates to Stardew Valley', 'What would you like to see added or changed in Stardew Valley?\n\nConstructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', NULL, NULL, 0, 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1106, 4, 104, 'Screenshot', 'My favourite moment in Stardew Valley', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1107, 4, 103, 'Screenshot', 'Progress after a long weekend', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1108, 4, 105, 'Screenshot', 'Found this by accident', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1109, 4, 103, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1110, 4, 107, 'Artwork', 'Fan art of Stardew Valley', 'Made over a couple of evenings.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1111, 4, 107, 'Artwork', 'Pixel art tribute to Stardew Valley', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1112, 4, 110, 'Artwork', 'Concept sketch inspired by Stardew Valley', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1113, 4, 103, 'Video', 'Stardew Valley: first impressions', 'Quick overview for newcomers.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1114, 4, 105, 'Video', 'Stardew Valley challenge run, no commentary', 'Unedited run with a short intro.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1115, 4, 102, 'Video', 'Stardew Valley tips in five minutes', 'Quick overview for newcomers.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1116, 4, 107, 'Guide', 'Co-op guide: playing Stardew Valley together', 'How to team up and get the most out of Stardew Valley with a partner or a squad.\n\nSplit up roles early and talk through objectives before you start.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Stardew Valley.', 'Co-op', NULL, NULL, NULL, 0, 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1117, 4, 110, 'Guide', 'Multiplayer guide: playing Stardew Valley online', 'How to communicate and coordinate when playing Stardew Valley with others.\n\nAgree on roles before you start and keep communication short and clear.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Stardew Valley.', 'Multiplayer', NULL, NULL, NULL, 0, 'published', '2026-10-21 14:32:04', '2026-10-21 14:32:04'),
(1118, 4, 105, 'Guide', 'Gameplay basics: how Stardew Valley really plays', 'A walkthrough of the core loop and systems in Stardew Valley.\n\nUnderstanding the core loop early makes every later decision easier.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Stardew Valley.', 'Gameplay Basics', NULL, NULL, NULL, 0, 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1119, 4, 107, 'Guide', 'Best settings, config and mods for Stardew Valley', 'How to set up graphics, audio, controls and mods for Stardew Valley.\n\nStart from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, NULL, NULL, 0, 'published', '2026-11-03 14:32:04', '2026-11-03 14:32:04'),
(1120, 4, 107, 'Guide', 'Secrets and hidden content in Stardew Valley', 'Where to look for the things most players miss in Stardew Valley.\n\nCheck the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, NULL, NULL, 0, 'published', '2026-11-03 14:32:04', '2026-11-03 14:32:04'),
(1121, 4, 110, 'Guide', 'Full walkthrough for Stardew Valley', 'A start-to-finish route through Stardew Valley with notes on the tricky parts.\n\nFollow the route once, then replay it your own way.', 'Walkthroughs', NULL, NULL, NULL, 0, 'published', '2026-10-21 14:32:04', '2026-10-21 14:32:04'),
(1122, 4, 110, 'Guide', 'Every game mode in Stardew Valley explained', 'What each mode in Stardew Valley offers and who it is best for.\n\nTry each mode at least once before settling on a favourite.', 'Game Modes', NULL, NULL, NULL, 0, 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1123, 4, 101, 'Guide', 'Achievement checklist for Stardew Valley', 'A checklist of achievements in Stardew Valley with tips for the hard ones.\n\nWork through the story-related ones first, then the long-term goals.', 'Achievements', NULL, NULL, NULL, 0, 'published', '2026-11-06 14:32:04', '2026-11-06 14:32:04'),
(1124, 4, 110, 'Guide', 'Character guide: who to play in Stardew Valley', 'Strengths, weaknesses and playstyles of the characters in Stardew Valley.\n\nPick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, NULL, NULL, 0, 'published', '2026-10-26 14:32:04', '2026-10-26 14:32:04'),
(1125, 4, 104, 'Guide', 'Weapons guide for Stardew Valley', 'A comparison of the weapons in Stardew Valley and when to use each.\n\nLearn a few weapons well rather than swapping constantly.', 'Weapons', NULL, NULL, NULL, 0, 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1126, 4, 103, 'Guide', 'Best Workshop content for Stardew Valley', 'A curated list of community Workshop items worth trying in Stardew Valley.\n\nCheck the ratings and recent comments before subscribing.', 'Workshop', NULL, NULL, NULL, 0, 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1127, 4, 108, 'Guide', 'Maps and levels guide for Stardew Valley', 'Routes, landmarks and key locations across the maps in Stardew Valley.\n\nLearn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, NULL, NULL, 0, 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1128, 4, 107, 'Guide', 'Story and lore explained: Stardew Valley', 'The plot, world and background of Stardew Valley, with spoilers marked.\n\nRead item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, NULL, NULL, 0, 'published', '2026-10-28 14:32:04', '2026-10-28 14:32:04'),
(1129, 4, 102, 'Guide', 'Class guide: choosing your role in Stardew Valley', 'How the classes in Stardew Valley differ and which one fits your playstyle.\n\nPick a class for its role in the team, then tune it to taste.', 'Classes', NULL, NULL, NULL, 0, 'published', '2026-10-27 14:32:04', '2026-10-27 14:32:04'),
(1130, 4, 103, 'Guide', 'Loot guide: where to find the best gear in Stardew Valley', 'Where the best rewards come from in Stardew Valley and how to farm them efficiently.\n\nDo not hoard everything, decide early what you actually need.', 'Loot', NULL, NULL, NULL, 0, 'published', '2026-10-30 14:32:04', '2026-10-30 14:32:04'),
(1131, 4, 106, 'Guide', 'Crafting guide for Stardew Valley', 'Recipes, materials and the crafting priorities in Stardew Valley.\n\nCraft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, NULL, NULL, 0, 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1132, 4, 102, 'Guide', 'Trading guide for Stardew Valley', 'How trading and the economy work in Stardew Valley, and how to avoid bad deals.\n\nCompare prices across several listings and never rush a trade.', 'Trading', NULL, NULL, NULL, 0, 'published', '2026-10-14 14:32:04', '2026-10-14 14:32:04'),
(1133, 5, 102, 'Discussion', 'New to Cyberpunk 2077? Ask your questions here', 'Welcome to the Cyberpunk 2077 hub. Ask anything about getting started, controls or progression.\n\nBe kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', NULL, NULL, 1, 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1134, 5, 103, 'Discussion', 'What do you enjoy most about Cyberpunk 2077?', 'Tell us what keeps you coming back to Cyberpunk 2077.\n\nFavourite moments, features or small details all count.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1135, 5, 110, 'Discussion', 'Which build are you running right now?', 'Curious what everyone is playing at the moment.\n\nShare your build and what you would change about it.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1136, 5, 110, 'Discussion', 'Looking for people to play Cyberpunk 2077 with', 'Looking for friendly players to play with in the evenings.\n\nDrop your region and playstyle below.', NULL, 'Looking for Group', NULL, NULL, 0, 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1137, 5, 110, 'Discussion', 'Performance and technical issues in Cyberpunk 2077', 'Use this thread for crashes, stutter and other technical problems.\n\nPlease include your system and what you already tried.', NULL, 'Help & Troubleshooting', NULL, NULL, 0, 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1138, 5, 101, 'Discussion', 'Suggestions for future updates to Cyberpunk 2077', 'What would you like to see added or changed in Cyberpunk 2077?\n\nConstructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', NULL, NULL, 0, 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1139, 5, 102, 'Screenshot', 'My favourite moment in Cyberpunk 2077', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1140, 5, 107, 'Screenshot', 'Progress after a long weekend', 'Quick capture from my last session.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1141, 5, 108, 'Screenshot', 'Found this by accident', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1142, 5, 108, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1143, 5, 105, 'Artwork', 'Fan art of Cyberpunk 2077', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1144, 5, 102, 'Artwork', 'Pixel art tribute to Cyberpunk 2077', 'Made over a couple of evenings.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1145, 5, 110, 'Artwork', 'Concept sketch inspired by Cyberpunk 2077', 'Digital painting, about six hours.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1146, 5, 102, 'Video', 'Cyberpunk 2077: first impressions', 'Quick overview for newcomers.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1147, 5, 107, 'Video', 'Cyberpunk 2077 challenge run, no commentary', 'Quick overview for newcomers.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1148, 5, 109, 'Video', 'Cyberpunk 2077 tips in five minutes', 'Recorded over a few sessions.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1149, 5, 105, 'Guide', 'Co-op guide: playing Cyberpunk 2077 together', 'How to team up and get the most out of Cyberpunk 2077 with a partner or a squad.\n\nSplit up roles early and talk through objectives before you start.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Cyberpunk 2077.', 'Co-op', NULL, NULL, NULL, 0, 'published', '2026-10-20 14:32:04', '2026-10-20 14:32:04'),
(1150, 5, 103, 'Guide', 'Multiplayer guide: playing Cyberpunk 2077 online', 'How to communicate and coordinate when playing Cyberpunk 2077 with others.\n\nAgree on roles before you start and keep communication short and clear.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Cyberpunk 2077.', 'Multiplayer', NULL, NULL, NULL, 0, 'published', '2026-11-03 14:32:04', '2026-11-03 14:32:04'),
(1151, 5, 102, 'Guide', 'Gameplay basics: how Cyberpunk 2077 really plays', 'A walkthrough of the core loop and systems in Cyberpunk 2077.\n\nUnderstanding the core loop early makes every later decision easier.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Cyberpunk 2077.', 'Gameplay Basics', NULL, NULL, NULL, 0, 'published', '2026-10-19 14:32:04', '2026-10-19 14:32:04'),
(1152, 5, 108, 'Guide', 'Best settings, config and mods for Cyberpunk 2077', 'How to set up graphics, audio, controls and mods for Cyberpunk 2077.\n\nStart from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, NULL, NULL, 0, 'published', '2026-10-21 14:32:04', '2026-10-21 14:32:04'),
(1153, 5, 106, 'Guide', 'Secrets and hidden content in Cyberpunk 2077', 'Where to look for the things most players miss in Cyberpunk 2077.\n\nCheck the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, NULL, NULL, 0, 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1154, 5, 105, 'Guide', 'Full walkthrough for Cyberpunk 2077', 'A start-to-finish route through Cyberpunk 2077 with notes on the tricky parts.\n\nFollow the route once, then replay it your own way.', 'Walkthroughs', NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1155, 5, 109, 'Guide', 'Every game mode in Cyberpunk 2077 explained', 'What each mode in Cyberpunk 2077 offers and who it is best for.\n\nTry each mode at least once before settling on a favourite.', 'Game Modes', NULL, NULL, NULL, 0, 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1156, 5, 102, 'Guide', 'Achievement checklist for Cyberpunk 2077', 'A checklist of achievements in Cyberpunk 2077 with tips for the hard ones.\n\nWork through the story-related ones first, then the long-term goals.', 'Achievements', NULL, NULL, NULL, 0, 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1157, 5, 110, 'Guide', 'Character guide: who to play in Cyberpunk 2077', 'Strengths, weaknesses and playstyles of the characters in Cyberpunk 2077.\n\nPick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, NULL, NULL, 0, 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1158, 5, 109, 'Guide', 'Weapons guide for Cyberpunk 2077', 'A comparison of the weapons in Cyberpunk 2077 and when to use each.\n\nLearn a few weapons well rather than swapping constantly.', 'Weapons', NULL, NULL, NULL, 0, 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1159, 5, 106, 'Guide', 'Best Workshop content for Cyberpunk 2077', 'A curated list of community Workshop items worth trying in Cyberpunk 2077.\n\nCheck the ratings and recent comments before subscribing.', 'Workshop', NULL, NULL, NULL, 0, 'published', '2026-11-02 14:32:04', '2026-11-02 14:32:04'),
(1160, 5, 105, 'Guide', 'Maps and levels guide for Cyberpunk 2077', 'Routes, landmarks and key locations across the maps in Cyberpunk 2077.\n\nLearn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, NULL, NULL, 0, 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1161, 5, 102, 'Guide', 'Story and lore explained: Cyberpunk 2077', 'The plot, world and background of Cyberpunk 2077, with spoilers marked.\n\nRead item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, NULL, NULL, 0, 'published', '2026-10-12 14:32:04', '2026-10-12 14:32:04'),
(1162, 5, 107, 'Guide', 'Class guide: choosing your role in Cyberpunk 2077', 'How the classes in Cyberpunk 2077 differ and which one fits your playstyle.\n\nPick a class for its role in the team, then tune it to taste.', 'Classes', NULL, NULL, NULL, 0, 'published', '2026-10-25 14:32:04', '2026-10-25 14:32:04'),
(1163, 5, 106, 'Guide', 'Loot guide: where to find the best gear in Cyberpunk 2077', 'Where the best rewards come from in Cyberpunk 2077 and how to farm them efficiently.\n\nDo not hoard everything, decide early what you actually need.', 'Loot', NULL, NULL, NULL, 0, 'published', '2026-11-07 14:32:04', '2026-11-07 14:32:04'),
(1164, 5, 107, 'Guide', 'Crafting guide for Cyberpunk 2077', 'Recipes, materials and the crafting priorities in Cyberpunk 2077.\n\nCraft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, NULL, NULL, 0, 'published', '2026-10-20 14:32:04', '2026-10-20 14:32:04'),
(1165, 5, 104, 'Guide', 'Trading guide for Cyberpunk 2077', 'How trading and the economy work in Cyberpunk 2077, and how to avoid bad deals.\n\nCompare prices across several listings and never rush a trade.', 'Trading', NULL, NULL, NULL, 0, 'published', '2026-10-12 14:32:04', '2026-10-12 14:32:04'),
(1166, 6, 104, 'Discussion', 'New to Slay the Spire 2? Ask your questions here', 'Welcome to the Slay the Spire 2 hub. Ask anything about getting started, controls or progression.\n\nBe kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', NULL, NULL, 1, 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1167, 6, 110, 'Discussion', 'What do you enjoy most about Slay the Spire 2?', 'Tell us what keeps you coming back to Slay the Spire 2.\n\nFavourite moments, features or small details all count.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1168, 6, 109, 'Discussion', 'What is your go-to strategy right now?', 'Curious what everyone is playing at the moment.\n\nShare your approach and what you would change about it.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04');
INSERT INTO `community_posts` (`post_id`, `game_id`, `account_id`, `post_type`, `title`, `body`, `guide_category`, `sub_category`, `media_id`, `external_video_url`, `is_pinned`, `status`, `created_at`, `updated_at`) VALUES
(1169, 6, 101, 'Discussion', 'Looking for people to play Slay the Spire 2 with', 'Looking for friendly players to play with in the evenings.\n\nDrop your region and playstyle below.', NULL, 'Looking for Group', NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1170, 6, 104, 'Discussion', 'Performance and technical issues in Slay the Spire 2', 'Use this thread for crashes, stutter and other technical problems.\n\nPlease include your system and what you already tried.', NULL, 'Help & Troubleshooting', NULL, NULL, 0, 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1171, 6, 108, 'Discussion', 'Suggestions for future updates to Slay the Spire 2', 'What would you like to see added or changed in Slay the Spire 2?\n\nConstructive ideas only please, and upvote the ones you agree with.', NULL, 'Early Access Feedback', NULL, NULL, 0, 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1172, 6, 103, 'Screenshot', 'My favourite moment in Slay the Spire 2', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1173, 6, 107, 'Screenshot', 'Progress after a long weekend', 'Quick capture from my last session.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1174, 6, 109, 'Screenshot', 'Found this by accident', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1175, 6, 105, 'Screenshot', 'My settings and layout', 'Quick capture from my last session.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1176, 6, 104, 'Artwork', 'Fan art of Slay the Spire 2', 'Made over a couple of evenings.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-15 14:32:04', '2026-11-15 14:32:04'),
(1177, 6, 105, 'Artwork', 'Pixel art tribute to Slay the Spire 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1178, 6, 105, 'Artwork', 'Concept sketch inspired by Slay the Spire 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1179, 6, 105, 'Video', 'Slay the Spire 2: first impressions', 'Recorded over a few sessions.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1180, 6, 109, 'Video', 'Slay the Spire 2 challenge run, no commentary', 'Quick overview for newcomers.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1181, 6, 104, 'Video', 'Slay the Spire 2 tips in five minutes', 'Quick overview for newcomers.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1182, 6, 108, 'Guide', 'Co-op guide: playing Slay the Spire 2 together', 'How to team up and get the most out of Slay the Spire 2 with a partner or a squad.\n\nSplit up roles early and talk through objectives before you start.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Slay the Spire 2.', 'Co-op', NULL, NULL, NULL, 0, 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1183, 6, 105, 'Guide', 'Multiplayer guide: playing Slay the Spire 2 online', 'How to communicate and coordinate when playing Slay the Spire 2 with others.\n\nAgree on roles before you start and keep communication short and clear.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Slay the Spire 2.', 'Multiplayer', NULL, NULL, NULL, 0, 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1184, 6, 101, 'Guide', 'Gameplay basics: how Slay the Spire 2 really plays', 'A walkthrough of the core loop and systems in Slay the Spire 2.\n\nUnderstanding the core loop early makes every later decision easier.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Slay the Spire 2.', 'Gameplay Basics', NULL, NULL, NULL, 0, 'published', '2026-11-02 14:32:04', '2026-11-02 14:32:04'),
(1185, 6, 101, 'Guide', 'Best settings, config and mods for Slay the Spire 2', 'How to set up graphics, audio, controls and mods for Slay the Spire 2.\n\nStart from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1186, 6, 106, 'Guide', 'Secrets and hidden content in Slay the Spire 2', 'Where to look for the things most players miss in Slay the Spire 2.\n\nCheck the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, NULL, NULL, 0, 'published', '2026-10-28 14:32:04', '2026-10-28 14:32:04'),
(1187, 6, 101, 'Guide', 'Full walkthrough for Slay the Spire 2', 'A start-to-finish route through Slay the Spire 2 with notes on the tricky parts.\n\nFollow the route once, then replay it your own way.', 'Walkthroughs', NULL, NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1188, 6, 108, 'Guide', 'Every game mode in Slay the Spire 2 explained', 'What each mode in Slay the Spire 2 offers and who it is best for.\n\nTry each mode at least once before settling on a favourite.', 'Game Modes', NULL, NULL, NULL, 0, 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1189, 6, 101, 'Guide', 'Achievement checklist for Slay the Spire 2', 'A checklist of achievements in Slay the Spire 2 with tips for the hard ones.\n\nWork through the story-related ones first, then the long-term goals.', 'Achievements', NULL, NULL, NULL, 0, 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1190, 6, 107, 'Guide', 'Character guide: who to play in Slay the Spire 2', 'Strengths, weaknesses and playstyles of the characters in Slay the Spire 2.\n\nPick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, NULL, NULL, 0, 'published', '2026-10-23 14:32:04', '2026-10-23 14:32:04'),
(1191, 6, 102, 'Guide', 'Weapons guide for Slay the Spire 2', 'A comparison of the weapons in Slay the Spire 2 and when to use each.\n\nLearn a few weapons well rather than swapping constantly.', 'Weapons', NULL, NULL, NULL, 0, 'published', '2026-10-11 14:32:04', '2026-10-11 14:32:04'),
(1192, 6, 101, 'Guide', 'Best Workshop content for Slay the Spire 2', 'A curated list of community Workshop items worth trying in Slay the Spire 2.\n\nCheck the ratings and recent comments before subscribing.', 'Workshop', NULL, NULL, NULL, 0, 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1193, 6, 105, 'Guide', 'Maps and levels guide for Slay the Spire 2', 'Routes, landmarks and key locations across the maps in Slay the Spire 2.\n\nLearn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1194, 6, 104, 'Guide', 'Story and lore explained: Slay the Spire 2', 'The plot, world and background of Slay the Spire 2, with spoilers marked.\n\nRead item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, NULL, NULL, 0, 'published', '2026-10-28 14:32:04', '2026-10-28 14:32:04'),
(1195, 6, 105, 'Guide', 'Class guide: choosing your role in Slay the Spire 2', 'How the classes in Slay the Spire 2 differ and which one fits your playstyle.\n\nPick a class for its role in the team, then tune it to taste.', 'Classes', NULL, NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1196, 6, 102, 'Guide', 'Loot guide: where to find the best gear in Slay the Spire 2', 'Where the best rewards come from in Slay the Spire 2 and how to farm them efficiently.\n\nDo not hoard everything, decide early what you actually need.', 'Loot', NULL, NULL, NULL, 0, 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1197, 6, 103, 'Guide', 'Crafting guide for Slay the Spire 2', 'Recipes, materials and the crafting priorities in Slay the Spire 2.\n\nCraft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, NULL, NULL, 0, 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1198, 6, 106, 'Guide', 'Trading guide for Slay the Spire 2', 'How trading and the economy work in Slay the Spire 2, and how to avoid bad deals.\n\nCompare prices across several listings and never rush a trade.', 'Trading', NULL, NULL, NULL, 0, 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1199, 7, 104, 'Discussion', 'New to Rain World? Ask your questions here', 'Welcome to the Rain World hub. Ask anything about getting started, controls or progression.\n\nBe kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', NULL, NULL, 1, 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1200, 7, 110, 'Discussion', 'What do you enjoy most about Rain World?', 'Tell us what keeps you coming back to Rain World.\n\nFavourite moments, features or small details all count.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1201, 7, 107, 'Discussion', 'What is the hardest challenge you have beaten?', 'Tell us how long it took and what finally worked.\n\nBonus points for the strangest strategy that still got the job done.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1202, 7, 107, 'Discussion', 'Looking for people to play Rain World with', 'Looking for friendly players to play with in the evenings.\n\nDrop your region and playstyle below.', NULL, 'Looking for Group', NULL, NULL, 0, 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1203, 7, 103, 'Discussion', 'Performance and technical issues in Rain World', 'Use this thread for crashes, stutter and other technical problems.\n\nPlease include your system and what you already tried.', NULL, 'Help & Troubleshooting', NULL, NULL, 0, 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1204, 7, 110, 'Discussion', 'Suggestions for future updates to Rain World', 'What would you like to see added or changed in Rain World?\n\nConstructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1205, 7, 103, 'Screenshot', 'My favourite moment in Rain World', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1206, 7, 109, 'Screenshot', 'Progress after a long weekend', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1207, 7, 106, 'Screenshot', 'Found this by accident', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1208, 7, 102, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1209, 7, 102, 'Artwork', 'Fan art of Rain World', 'Made over a couple of evenings.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1210, 7, 110, 'Artwork', 'Pixel art tribute to Rain World', 'Made over a couple of evenings.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1211, 7, 101, 'Artwork', 'Concept sketch inspired by Rain World', 'Digital painting, about six hours.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1212, 7, 101, 'Video', 'Rain World: first impressions', 'Recorded over a few sessions.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1213, 7, 104, 'Video', 'Rain World challenge run, no commentary', 'Recorded over a few sessions.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1214, 7, 106, 'Video', 'Rain World tips in five minutes', 'Unedited run with a short intro.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1215, 7, 104, 'Guide', 'Co-op guide: playing Rain World together', 'How to team up and get the most out of Rain World with a partner or a squad.\n\nSplit up roles early and talk through objectives before you start.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Rain World.', 'Co-op', NULL, NULL, NULL, 0, 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1216, 7, 108, 'Guide', 'Multiplayer guide: playing Rain World online', 'How to communicate and coordinate when playing Rain World with others.\n\nAgree on roles before you start and keep communication short and clear.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Rain World.', 'Multiplayer', NULL, NULL, NULL, 0, 'published', '2026-10-12 14:32:04', '2026-10-12 14:32:04'),
(1217, 7, 108, 'Guide', 'Gameplay basics: how Rain World really plays', 'A walkthrough of the core loop and systems in Rain World.\n\nUnderstanding the core loop early makes every later decision easier.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Rain World.', 'Gameplay Basics', NULL, NULL, NULL, 0, 'published', '2026-10-22 14:32:04', '2026-10-22 14:32:04'),
(1218, 7, 102, 'Guide', 'Best settings, config and mods for Rain World', 'How to set up graphics, audio, controls and mods for Rain World.\n\nStart from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, NULL, NULL, 0, 'published', '2026-10-27 14:32:04', '2026-10-27 14:32:04'),
(1219, 7, 106, 'Guide', 'Secrets and hidden content in Rain World', 'Where to look for the things most players miss in Rain World.\n\nCheck the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, NULL, NULL, 0, 'published', '2026-10-28 14:32:04', '2026-10-28 14:32:04'),
(1220, 7, 106, 'Guide', 'Full walkthrough for Rain World', 'A start-to-finish route through Rain World with notes on the tricky parts.\n\nFollow the route once, then replay it your own way.', 'Walkthroughs', NULL, NULL, NULL, 0, 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1221, 7, 102, 'Guide', 'Every game mode in Rain World explained', 'What each mode in Rain World offers and who it is best for.\n\nTry each mode at least once before settling on a favourite.', 'Game Modes', NULL, NULL, NULL, 0, 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1222, 7, 101, 'Guide', 'Achievement checklist for Rain World', 'A checklist of achievements in Rain World with tips for the hard ones.\n\nWork through the story-related ones first, then the long-term goals.', 'Achievements', NULL, NULL, NULL, 0, 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1223, 7, 102, 'Guide', 'Character guide: who to play in Rain World', 'Strengths, weaknesses and playstyles of the characters in Rain World.\n\nPick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, NULL, NULL, 0, 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1224, 7, 103, 'Guide', 'Weapons guide for Rain World', 'A comparison of the weapons in Rain World and when to use each.\n\nLearn a few weapons well rather than swapping constantly.', 'Weapons', NULL, NULL, NULL, 0, 'published', '2026-11-03 14:32:04', '2026-11-03 14:32:04'),
(1225, 7, 109, 'Guide', 'Best Workshop content for Rain World', 'A curated list of community Workshop items worth trying in Rain World.\n\nCheck the ratings and recent comments before subscribing.', 'Workshop', NULL, NULL, NULL, 0, 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1226, 7, 109, 'Guide', 'Maps and levels guide for Rain World', 'Routes, landmarks and key locations across the maps in Rain World.\n\nLearn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, NULL, NULL, 0, 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1227, 7, 101, 'Guide', 'Story and lore explained: Rain World', 'The plot, world and background of Rain World, with spoilers marked.\n\nRead item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, NULL, NULL, 0, 'published', '2026-10-23 14:32:04', '2026-10-23 14:32:04'),
(1228, 7, 103, 'Guide', 'Class guide: choosing your role in Rain World', 'How the classes in Rain World differ and which one fits your playstyle.\n\nPick a class for its role in the team, then tune it to taste.', 'Classes', NULL, NULL, NULL, 0, 'published', '2026-10-25 14:32:04', '2026-10-25 14:32:04'),
(1229, 7, 103, 'Guide', 'Loot guide: where to find the best gear in Rain World', 'Where the best rewards come from in Rain World and how to farm them efficiently.\n\nDo not hoard everything, decide early what you actually need.', 'Loot', NULL, NULL, NULL, 0, 'published', '2026-10-23 14:32:04', '2026-10-23 14:32:04'),
(1230, 7, 104, 'Guide', 'Crafting guide for Rain World', 'Recipes, materials and the crafting priorities in Rain World.\n\nCraft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, NULL, NULL, 0, 'published', '2026-10-29 14:32:04', '2026-10-29 14:32:04'),
(1231, 7, 110, 'Guide', 'Trading guide for Rain World', 'How trading and the economy work in Rain World, and how to avoid bad deals.\n\nCompare prices across several listings and never rush a trade.', 'Trading', NULL, NULL, NULL, 0, 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1232, 8, 103, 'Discussion', 'New to Hollow Knight? Ask your questions here', 'Welcome to the Hollow Knight hub. Ask anything about getting started, controls or progression.\n\nBe kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', NULL, NULL, 1, 'published', '2026-11-01 14:32:04', '2026-11-01 14:32:04'),
(1233, 8, 105, 'Discussion', 'What do you enjoy most about Hollow Knight?', 'Tell us what keeps you coming back to Hollow Knight.\n\nFavourite moments, features or small details all count.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1234, 8, 108, 'Discussion', 'What is the hardest challenge you have beaten?', 'Tell us how long it took and what finally worked.\n\nBonus points for the strangest strategy that still got the job done.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1235, 8, 104, 'Discussion', 'Looking for people to play Hollow Knight with', 'Looking for friendly players to play with in the evenings.\n\nDrop your region and playstyle below.', NULL, 'Looking for Group', NULL, NULL, 0, 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1236, 8, 108, 'Discussion', 'Performance and technical issues in Hollow Knight', 'Use this thread for crashes, stutter and other technical problems.\n\nPlease include your system and what you already tried.', NULL, 'Help & Troubleshooting', NULL, NULL, 0, 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1237, 8, 105, 'Discussion', 'Suggestions for future updates to Hollow Knight', 'What would you like to see added or changed in Hollow Knight?\n\nConstructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', NULL, NULL, 0, 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1238, 8, 108, 'Screenshot', 'My favourite moment in Hollow Knight', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1239, 8, 110, 'Screenshot', 'Progress after a long weekend', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1240, 8, 107, 'Screenshot', 'Found this by accident', 'Quick capture from my last session.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1241, 8, 102, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1242, 8, 108, 'Artwork', 'Fan art of Hollow Knight', 'Digital painting, about six hours.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1243, 8, 108, 'Artwork', 'Pixel art tribute to Hollow Knight', 'Digital painting, about six hours.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1244, 8, 107, 'Artwork', 'Concept sketch inspired by Hollow Knight', 'Made over a couple of evenings.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1245, 8, 102, 'Video', 'Hollow Knight: first impressions', 'Recorded over a few sessions.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1246, 8, 106, 'Video', 'Hollow Knight challenge run, no commentary', 'Unedited run with a short intro.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1247, 8, 110, 'Video', 'Hollow Knight tips in five minutes', 'Quick overview for newcomers.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1248, 8, 107, 'Guide', 'Co-op guide: playing Hollow Knight together', 'How to team up and get the most out of Hollow Knight with a partner or a squad.\n\nSplit up roles early and talk through objectives before you start.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight.', 'Co-op', NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1249, 8, 104, 'Guide', 'Multiplayer guide: playing Hollow Knight online', 'How to communicate and coordinate when playing Hollow Knight with others.\n\nAgree on roles before you start and keep communication short and clear.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight.', 'Multiplayer', NULL, NULL, NULL, 0, 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1250, 8, 106, 'Guide', 'Gameplay basics: how Hollow Knight really plays', 'A walkthrough of the core loop and systems in Hollow Knight.\n\nUnderstanding the core loop early makes every later decision easier.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight.', 'Gameplay Basics', NULL, NULL, NULL, 0, 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1251, 8, 102, 'Guide', 'Best settings, config and mods for Hollow Knight', 'How to set up graphics, audio, controls and mods for Hollow Knight.\n\nStart from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, NULL, NULL, 0, 'published', '2026-10-14 14:32:04', '2026-10-14 14:32:04'),
(1252, 8, 106, 'Guide', 'Secrets and hidden content in Hollow Knight', 'Where to look for the things most players miss in Hollow Knight.\n\nCheck the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, NULL, NULL, 0, 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1253, 8, 105, 'Guide', 'Full walkthrough for Hollow Knight', 'A start-to-finish route through Hollow Knight with notes on the tricky parts.\n\nFollow the route once, then replay it your own way.', 'Walkthroughs', NULL, NULL, NULL, 0, 'published', '2026-10-28 14:32:04', '2026-10-28 14:32:04'),
(1254, 8, 106, 'Guide', 'Every game mode in Hollow Knight explained', 'What each mode in Hollow Knight offers and who it is best for.\n\nTry each mode at least once before settling on a favourite.', 'Game Modes', NULL, NULL, NULL, 0, 'published', '2026-10-18 14:32:04', '2026-10-18 14:32:04'),
(1255, 8, 110, 'Guide', 'Achievement checklist for Hollow Knight', 'A checklist of achievements in Hollow Knight with tips for the hard ones.\n\nWork through the story-related ones first, then the long-term goals.', 'Achievements', NULL, NULL, NULL, 0, 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1256, 8, 107, 'Guide', 'Character guide: who to play in Hollow Knight', 'Strengths, weaknesses and playstyles of the characters in Hollow Knight.\n\nPick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, NULL, NULL, 0, 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1257, 8, 102, 'Guide', 'Weapons guide for Hollow Knight', 'A comparison of the weapons in Hollow Knight and when to use each.\n\nLearn a few weapons well rather than swapping constantly.', 'Weapons', NULL, NULL, NULL, 0, 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1258, 8, 101, 'Guide', 'Best Workshop content for Hollow Knight', 'A curated list of community Workshop items worth trying in Hollow Knight.\n\nCheck the ratings and recent comments before subscribing.', 'Workshop', NULL, NULL, NULL, 0, 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1259, 8, 101, 'Guide', 'Maps and levels guide for Hollow Knight', 'Routes, landmarks and key locations across the maps in Hollow Knight.\n\nLearn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, NULL, NULL, 0, 'published', '2026-10-14 14:32:04', '2026-10-14 14:32:04'),
(1260, 8, 108, 'Guide', 'Story and lore explained: Hollow Knight', 'The plot, world and background of Hollow Knight, with spoilers marked.\n\nRead item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, NULL, NULL, 0, 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1261, 8, 108, 'Guide', 'Class guide: choosing your role in Hollow Knight', 'How the classes in Hollow Knight differ and which one fits your playstyle.\n\nPick a class for its role in the team, then tune it to taste.', 'Classes', NULL, NULL, NULL, 0, 'published', '2026-11-01 14:32:04', '2026-11-01 14:32:04'),
(1262, 8, 101, 'Guide', 'Loot guide: where to find the best gear in Hollow Knight', 'Where the best rewards come from in Hollow Knight and how to farm them efficiently.\n\nDo not hoard everything, decide early what you actually need.', 'Loot', NULL, NULL, NULL, 0, 'published', '2026-11-05 14:32:04', '2026-11-05 14:32:04'),
(1263, 8, 106, 'Guide', 'Crafting guide for Hollow Knight', 'Recipes, materials and the crafting priorities in Hollow Knight.\n\nCraft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, NULL, NULL, 0, 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1264, 8, 105, 'Guide', 'Trading guide for Hollow Knight', 'How trading and the economy work in Hollow Knight, and how to avoid bad deals.\n\nCompare prices across several listings and never rush a trade.', 'Trading', NULL, NULL, NULL, 0, 'published', '2026-11-03 14:32:04', '2026-11-03 14:32:04'),
(1265, 9, 106, 'Discussion', 'New to Hollow Knight: Silksong? Ask your questions here', 'Welcome to the Hollow Knight: Silksong hub. Ask anything about getting started, controls or progression.\n\nBe kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', NULL, NULL, 1, 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1266, 9, 107, 'Discussion', 'What do you enjoy most about Hollow Knight: Silksong?', 'Tell us what keeps you coming back to Hollow Knight: Silksong.\n\nFavourite moments, features or small details all count.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1267, 9, 101, 'Discussion', 'What is the hardest challenge you have beaten?', 'Tell us how long it took and what finally worked.\n\nBonus points for the strangest strategy that still got the job done.', NULL, 'General Discussions', NULL, NULL, 0, 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1268, 9, 102, 'Discussion', 'Looking for people to play Hollow Knight: Silksong with', 'Looking for friendly players to play with in the evenings.\n\nDrop your region and playstyle below.', NULL, 'Looking for Group', NULL, NULL, 0, 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1269, 9, 107, 'Discussion', 'Performance and technical issues in Hollow Knight: Silksong', 'Use this thread for crashes, stutter and other technical problems.\n\nPlease include your system and what you already tried.', NULL, 'Help & Troubleshooting', NULL, NULL, 0, 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1270, 9, 108, 'Discussion', 'Suggestions for future updates to Hollow Knight: Silksong', 'What would you like to see added or changed in Hollow Knight: Silksong?\n\nConstructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', NULL, NULL, 0, 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1271, 9, 107, 'Screenshot', 'My favourite moment in Hollow Knight: Silksong', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1272, 9, 106, 'Screenshot', 'Progress after a long weekend', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1273, 9, 108, 'Screenshot', 'Found this by accident', 'Still cannot believe this happened.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1274, 9, 106, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, NULL, NULL, 0, 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1275, 9, 108, 'Artwork', 'Fan art of Hollow Knight: Silksong', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1276, 9, 104, 'Artwork', 'Pixel art tribute to Hollow Knight: Silksong', 'Traditional ink, scanned and cleaned up.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1277, 9, 103, 'Artwork', 'Concept sketch inspired by Hollow Knight: Silksong', 'Made over a couple of evenings.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1278, 9, 109, 'Video', 'Hollow Knight: Silksong: first impressions', 'Unedited run with a short intro.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1279, 9, 107, 'Video', 'Hollow Knight: Silksong challenge run, no commentary', 'Recorded over a few sessions.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1280, 9, 105, 'Video', 'Hollow Knight: Silksong tips in five minutes', 'Recorded over a few sessions.', NULL, NULL, NULL, NULL, 0, 'published', '2026-11-15 14:32:04', '2026-11-15 14:32:04'),
(1281, 9, 110, 'Guide', 'Co-op guide: playing Hollow Knight: Silksong together', 'How to team up and get the most out of Hollow Knight: Silksong with a partner or a squad.\n\nSplit up roles early and talk through objectives before you start.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight: Silksong.', 'Co-op', NULL, NULL, NULL, 0, 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1282, 9, 107, 'Guide', 'Multiplayer guide: playing Hollow Knight: Silksong online', 'How to communicate and coordinate when playing Hollow Knight: Silksong with others.\n\nAgree on roles before you start and keep communication short and clear.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight: Silksong.', 'Multiplayer', NULL, NULL, NULL, 0, 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1283, 9, 105, 'Guide', 'Gameplay basics: how Hollow Knight: Silksong really plays', 'A walkthrough of the core loop and systems in Hollow Knight: Silksong.\n\nUnderstanding the core loop early makes every later decision easier.\n\n## Step by step\n\nWork through it in small steps and check your progress as you go.\n- Start with the basics\n- Change one thing at a time\n- Come back to it once you have more experience\n\n## Common mistakes\n\nRushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight: Silksong.', 'Gameplay Basics', NULL, NULL, NULL, 0, 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1284, 9, 108, 'Guide', 'Best settings, config and mods for Hollow Knight: Silksong', 'How to set up graphics, audio, controls and mods for Hollow Knight: Silksong.\n\nStart from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, NULL, NULL, 0, 'published', '2026-10-22 14:32:04', '2026-10-22 14:32:04'),
(1285, 9, 107, 'Guide', 'Secrets and hidden content in Hollow Knight: Silksong', 'Where to look for the things most players miss in Hollow Knight: Silksong.\n\nCheck the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, NULL, NULL, 0, 'published', '2026-10-19 14:32:04', '2026-10-19 14:32:04'),
(1286, 9, 104, 'Guide', 'Full walkthrough for Hollow Knight: Silksong', 'A start-to-finish route through Hollow Knight: Silksong with notes on the tricky parts.\n\nFollow the route once, then replay it your own way.', 'Walkthroughs', NULL, NULL, NULL, 0, 'published', '2026-10-15 14:32:04', '2026-10-15 14:32:04'),
(1287, 9, 104, 'Guide', 'Every game mode in Hollow Knight: Silksong explained', 'What each mode in Hollow Knight: Silksong offers and who it is best for.\n\nTry each mode at least once before settling on a favourite.', 'Game Modes', NULL, NULL, NULL, 0, 'published', '2026-11-05 14:32:04', '2026-11-05 14:32:04'),
(1288, 9, 106, 'Guide', 'Achievement checklist for Hollow Knight: Silksong', 'A checklist of achievements in Hollow Knight: Silksong with tips for the hard ones.\n\nWork through the story-related ones first, then the long-term goals.', 'Achievements', NULL, NULL, NULL, 0, 'published', '2026-10-18 14:32:04', '2026-10-18 14:32:04'),
(1289, 9, 102, 'Guide', 'Character guide: who to play in Hollow Knight: Silksong', 'Strengths, weaknesses and playstyles of the characters in Hollow Knight: Silksong.\n\nPick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, NULL, NULL, 0, 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1290, 9, 107, 'Guide', 'Weapons guide for Hollow Knight: Silksong', 'A comparison of the weapons in Hollow Knight: Silksong and when to use each.\n\nLearn a few weapons well rather than swapping constantly.', 'Weapons', NULL, NULL, NULL, 0, 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1291, 9, 106, 'Guide', 'Best Workshop content for Hollow Knight: Silksong', 'A curated list of community Workshop items worth trying in Hollow Knight: Silksong.\n\nCheck the ratings and recent comments before subscribing.', 'Workshop', NULL, NULL, NULL, 0, 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1292, 9, 105, 'Guide', 'Maps and levels guide for Hollow Knight: Silksong', 'Routes, landmarks and key locations across the maps in Hollow Knight: Silksong.\n\nLearn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, NULL, NULL, 0, 'published', '2026-10-31 14:32:04', '2026-10-31 14:32:04'),
(1293, 9, 105, 'Guide', 'Story and lore explained: Hollow Knight: Silksong', 'The plot, world and background of Hollow Knight: Silksong, with spoilers marked.\n\nRead item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, NULL, NULL, 0, 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1294, 9, 109, 'Guide', 'Class guide: choosing your role in Hollow Knight: Silksong', 'How the classes in Hollow Knight: Silksong differ and which one fits your playstyle.\n\nPick a class for its role in the team, then tune it to taste.', 'Classes', NULL, NULL, NULL, 0, 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1295, 9, 109, 'Guide', 'Loot guide: where to find the best gear in Hollow Knight: Silksong', 'Where the best rewards come from in Hollow Knight: Silksong and how to farm them efficiently.\n\nDo not hoard everything, decide early what you actually need.', 'Loot', NULL, NULL, NULL, 0, 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1296, 9, 102, 'Guide', 'Crafting guide for Hollow Knight: Silksong', 'Recipes, materials and the crafting priorities in Hollow Knight: Silksong.\n\nCraft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, NULL, NULL, 0, 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1297, 9, 105, 'Guide', 'Trading guide for Hollow Knight: Silksong', 'How trading and the economy work in Hollow Knight: Silksong, and how to avoid bad deals.\n\nCompare prices across several listings and never rush a trade.', 'Trading', NULL, NULL, NULL, 0, 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `community_post_comments`
--

CREATE TABLE `community_post_comments` (
  `comment_id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `parent_comment_id` bigint(20) UNSIGNED DEFAULT NULL,
  `content` varchar(2000) NOT NULL,
  `status` enum('published','pending','hidden','removed') NOT NULL DEFAULT 'published',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `community_post_comments`
--

INSERT INTO `community_post_comments` (`comment_id`, `post_id`, `account_id`, `parent_comment_id`, `content`, `status`, `created_at`, `updated_at`) VALUES
(1001, 1001, 109, NULL, 'Looking forward to more of this.', 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1002, 1001, 110, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1003, 1001, 110, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1004, 1001, 110, NULL, 'Looking forward to more of this.', 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1005, 1004, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1006, 1004, 105, NULL, 'This helped a lot, thank you.', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1007, 1004, 107, NULL, 'Nicely written!', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1008, 1005, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1009, 1005, 108, NULL, 'Nicely written!', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1010, 1005, 110, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1011, 1005, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1012, 1006, 110, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1013, 1006, 102, NULL, 'Bookmarked for later.', 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1014, 1006, 110, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1015, 1007, 108, NULL, 'Bookmarked for later.', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1016, 1007, 104, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1017, 1007, 101, NULL, 'Nicely written!', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1018, 1007, 110, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1019, 1009, 109, NULL, 'Bookmarked for later.', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1020, 1009, 107, NULL, 'Bookmarked for later.', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1021, 1009, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1022, 1010, 105, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1023, 1010, 103, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1024, 1011, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1025, 1012, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1026, 1012, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1027, 1012, 102, NULL, 'Nicely written!', 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1028, 1013, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1029, 1013, 108, NULL, 'Nicely written!', 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1030, 1014, 102, NULL, 'Nicely written!', 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1031, 1014, 107, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1032, 1015, 110, NULL, 'Bookmarked for later.', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1033, 1015, 104, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1034, 1015, 110, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1035, 1016, 101, NULL, 'Nicely written!', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1036, 1017, 103, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-01 14:32:04', '2026-11-01 14:32:04'),
(1037, 1017, 110, NULL, 'Bookmarked for later.', 'published', '2026-11-01 14:32:04', '2026-11-01 14:32:04'),
(1038, 1017, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-02 14:32:04', '2026-11-02 14:32:04'),
(1039, 1018, 110, NULL, 'Bookmarked for later.', 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1040, 1019, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1041, 1020, 102, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1042, 1020, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1043, 1020, 101, NULL, 'Bookmarked for later.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1044, 1021, 108, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1045, 1021, 108, NULL, 'Bookmarked for later.', 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1046, 1022, 110, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-30 14:32:04', '2026-10-30 14:32:04'),
(1047, 1023, 110, NULL, 'Nicely written!', 'published', '2026-10-30 14:32:04', '2026-10-30 14:32:04'),
(1048, 1023, 102, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-01 14:32:04', '2026-11-01 14:32:04'),
(1049, 1023, 104, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-30 14:32:04', '2026-10-30 14:32:04'),
(1050, 1025, 101, NULL, 'Nicely written!', 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1051, 1025, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1052, 1025, 109, NULL, 'Looking forward to more of this.', 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1053, 1026, 105, NULL, 'Bookmarked for later.', 'published', '2026-10-29 14:32:04', '2026-10-29 14:32:04'),
(1054, 1026, 107, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-26 14:32:04', '2026-10-26 14:32:04'),
(1055, 1026, 105, NULL, 'This helped a lot, thank you.', 'published', '2026-10-27 14:32:04', '2026-10-27 14:32:04'),
(1056, 1027, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1057, 1027, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1058, 1027, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1059, 1028, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1060, 1028, 104, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1061, 1028, 102, NULL, 'Nicely written!', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1062, 1028, 106, NULL, 'Bookmarked for later.', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1063, 1030, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1064, 1030, 110, NULL, 'Bookmarked for later.', 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1065, 1031, 110, NULL, 'Bookmarked for later.', 'published', '2026-10-22 14:32:04', '2026-10-22 14:32:04'),
(1066, 1032, 102, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1067, 1034, 103, NULL, 'Bookmarked for later.', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1068, 1034, 106, NULL, 'Bookmarked for later.', 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1069, 1034, 102, NULL, 'This helped a lot, thank you.', 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1070, 1034, 103, NULL, 'This helped a lot, thank you.', 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1071, 1035, 105, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1072, 1035, 101, NULL, 'Looking forward to more of this.', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1073, 1035, 101, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1074, 1036, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1075, 1036, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1076, 1036, 106, NULL, 'Bookmarked for later.', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1077, 1036, 108, NULL, 'Nicely written!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1078, 1037, 105, NULL, 'This helped a lot, thank you.', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1079, 1037, 106, NULL, 'Nicely written!', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1080, 1037, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1081, 1037, 106, NULL, 'Nicely written!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1082, 1038, 107, NULL, 'Bookmarked for later.', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1083, 1038, 101, NULL, 'Looking forward to more of this.', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1084, 1041, 110, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1085, 1041, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1086, 1042, 107, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1087, 1044, 107, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1088, 1044, 103, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1089, 1044, 101, NULL, 'Bookmarked for later.', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1090, 1044, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1091, 1046, 105, NULL, 'Nicely written!', 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1092, 1046, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1093, 1046, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1094, 1046, 101, NULL, 'Nicely written!', 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1095, 1047, 106, NULL, 'Bookmarked for later.', 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1096, 1047, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1097, 1047, 104, NULL, 'This helped a lot, thank you.', 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1098, 1048, 108, NULL, 'Looking forward to more of this.', 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1099, 1048, 103, NULL, 'Looking forward to more of this.', 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1100, 1048, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1101, 1048, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1102, 1050, 105, NULL, 'Nicely written!', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1103, 1050, 102, NULL, 'Bookmarked for later.', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1104, 1050, 104, NULL, 'Bookmarked for later.', 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1105, 1050, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1106, 1051, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-03 14:32:04', '2026-11-03 14:32:04'),
(1107, 1052, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1108, 1052, 101, NULL, 'Looking forward to more of this.', 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1109, 1053, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-10-13 14:32:04', '2026-10-13 14:32:04'),
(1110, 1053, 103, NULL, 'Looking forward to more of this.', 'published', '2026-10-14 14:32:04', '2026-10-14 14:32:04'),
(1111, 1054, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-10-24 14:32:04', '2026-10-24 14:32:04'),
(1112, 1054, 109, NULL, 'Nicely written!', 'published', '2026-10-22 14:32:04', '2026-10-22 14:32:04'),
(1113, 1054, 109, NULL, 'Looking forward to more of this.', 'published', '2026-10-21 14:32:04', '2026-10-21 14:32:04'),
(1114, 1054, 106, NULL, 'Looking forward to more of this.', 'published', '2026-10-22 14:32:04', '2026-10-22 14:32:04'),
(1115, 1055, 101, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1116, 1055, 106, NULL, 'Looking forward to more of this.', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1117, 1055, 109, NULL, 'Bookmarked for later.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1118, 1055, 110, NULL, 'Looking forward to more of this.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1119, 1056, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1120, 1056, 105, NULL, 'Nicely written!', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1121, 1056, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1122, 1057, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-07 14:32:04', '2026-11-07 14:32:04'),
(1123, 1057, 106, NULL, 'Bookmarked for later.', 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1124, 1057, 106, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-06 14:32:04', '2026-11-06 14:32:04'),
(1125, 1057, 102, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1126, 1058, 103, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1127, 1059, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-08 14:32:04', '2026-11-08 14:32:04'),
(1128, 1059, 106, NULL, 'Looking forward to more of this.', 'published', '2026-11-06 14:32:04', '2026-11-06 14:32:04'),
(1129, 1060, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-19 14:32:04', '2026-10-19 14:32:04'),
(1130, 1061, 104, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1131, 1061, 110, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1132, 1061, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1133, 1062, 108, NULL, 'Looking forward to more of this.', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1134, 1062, 109, NULL, 'Looking forward to more of this.', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1135, 1063, 102, NULL, 'This helped a lot, thank you.', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1136, 1063, 110, NULL, 'Nicely written!', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1137, 1063, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1138, 1063, 109, NULL, 'Nicely written!', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1139, 1065, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-26 14:32:04', '2026-10-26 14:32:04'),
(1140, 1065, 106, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-27 14:32:04', '2026-10-27 14:32:04'),
(1141, 1065, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-26 14:32:04', '2026-10-26 14:32:04'),
(1142, 1065, 105, NULL, 'Looking forward to more of this.', 'published', '2026-10-27 14:32:04', '2026-10-27 14:32:04'),
(1143, 1066, 107, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1144, 1066, 108, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1145, 1066, 101, NULL, 'Nicely written!', 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1146, 1066, 102, NULL, 'This helped a lot, thank you.', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1147, 1067, 108, NULL, 'Bookmarked for later.', 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1148, 1067, 106, NULL, 'Bookmarked for later.', 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1149, 1067, 104, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1150, 1067, 103, NULL, 'Looking forward to more of this.', 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1151, 1068, 103, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1152, 1068, 110, NULL, 'Nicely written!', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1153, 1068, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1154, 1068, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1155, 1069, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1156, 1069, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1157, 1069, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1158, 1069, 108, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1159, 1070, 103, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1160, 1070, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1161, 1070, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1162, 1071, 105, NULL, 'Bookmarked for later.', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1163, 1071, 101, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1164, 1071, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1165, 1072, 110, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1166, 1072, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1167, 1072, 103, NULL, 'Bookmarked for later.', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1168, 1072, 103, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1169, 1074, 104, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1170, 1074, 109, NULL, 'Bookmarked for later.', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1171, 1074, 104, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1172, 1075, 106, NULL, 'Nicely written!', 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1173, 1075, 107, NULL, 'Looking forward to more of this.', 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1174, 1075, 110, NULL, 'Nicely written!', 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1175, 1075, 103, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1176, 1077, 103, NULL, 'Bookmarked for later.', 'published', '2026-11-15 14:32:04', '2026-11-15 14:32:04'),
(1177, 1078, 103, NULL, 'Nicely written!', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1178, 1078, 101, NULL, 'Nicely written!', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1179, 1078, 103, NULL, 'Nicely written!', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1180, 1080, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1181, 1080, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1182, 1083, 106, NULL, 'Looking forward to more of this.', 'published', '2026-11-15 14:32:04', '2026-11-15 14:32:04'),
(1183, 1083, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1184, 1084, 107, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1185, 1084, 103, NULL, 'Looking forward to more of this.', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1186, 1084, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1187, 1085, 107, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1188, 1085, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1189, 1085, 108, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1190, 1086, 102, NULL, 'This helped a lot, thank you.', 'published', '2026-10-12 14:32:04', '2026-10-12 14:32:04'),
(1191, 1087, 102, NULL, 'Looking forward to more of this.', 'published', '2026-10-24 14:32:04', '2026-10-24 14:32:04'),
(1192, 1088, 107, NULL, 'Bookmarked for later.', 'published', '2026-10-27 14:32:04', '2026-10-27 14:32:04'),
(1193, 1089, 106, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1194, 1089, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1195, 1090, 103, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-15 14:32:04', '2026-10-15 14:32:04'),
(1196, 1090, 103, NULL, 'This helped a lot, thank you.', 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1197, 1090, 108, NULL, 'Bookmarked for later.', 'published', '2026-10-18 14:32:04', '2026-10-18 14:32:04'),
(1198, 1092, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-24 14:32:04', '2026-10-24 14:32:04'),
(1199, 1092, 108, NULL, 'Bookmarked for later.', 'published', '2026-10-26 14:32:04', '2026-10-26 14:32:04'),
(1200, 1093, 102, NULL, 'This helped a lot, thank you.', 'published', '2026-10-18 14:32:04', '2026-10-18 14:32:04'),
(1201, 1093, 101, NULL, 'Bookmarked for later.', 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1202, 1093, 101, NULL, 'Bookmarked for later.', 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1203, 1093, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1204, 1094, 110, NULL, 'Bookmarked for later.', 'published', '2026-10-20 14:32:04', '2026-10-20 14:32:04'),
(1205, 1094, 101, NULL, 'This helped a lot, thank you.', 'published', '2026-10-18 14:32:04', '2026-10-18 14:32:04'),
(1206, 1094, 103, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1207, 1095, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1208, 1096, 109, NULL, 'Nicely written!', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1209, 1096, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1210, 1096, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1211, 1096, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1212, 1097, 107, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1213, 1097, 104, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1214, 1098, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1215, 1098, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1216, 1098, 104, NULL, 'Nicely written!', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1217, 1098, 101, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1218, 1099, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1219, 1100, 101, NULL, 'Bookmarked for later.', 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1220, 1100, 109, NULL, 'Bookmarked for later.', 'published', '2026-11-08 14:32:04', '2026-11-08 14:32:04'),
(1221, 1100, 102, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1222, 1100, 104, NULL, 'Bookmarked for later.', 'published', '2026-11-07 14:32:04', '2026-11-07 14:32:04'),
(1223, 1101, 102, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1224, 1101, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1225, 1101, 104, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1226, 1102, 105, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1227, 1102, 105, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1228, 1102, 104, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1229, 1102, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1230, 1103, 101, NULL, 'Nicely written!', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1231, 1103, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1232, 1103, 102, NULL, 'Nicely written!', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1233, 1103, 102, NULL, 'Looking forward to more of this.', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1234, 1104, 101, NULL, 'This helped a lot, thank you.', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1235, 1104, 102, NULL, 'Nicely written!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1236, 1104, 109, NULL, 'Bookmarked for later.', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1237, 1104, 109, NULL, 'Bookmarked for later.', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1238, 1106, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1239, 1106, 104, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1240, 1106, 107, NULL, 'Bookmarked for later.', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1241, 1106, 102, NULL, 'Nicely written!', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1242, 1107, 103, NULL, 'Bookmarked for later.', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1243, 1108, 108, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1244, 1109, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1245, 1109, 108, NULL, 'Nicely written!', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1246, 1109, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1247, 1109, 109, NULL, 'Looking forward to more of this.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1248, 1111, 106, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1249, 1111, 110, NULL, 'Nicely written!', 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1250, 1111, 105, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1251, 1111, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1252, 1112, 103, NULL, 'Nicely written!', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1253, 1112, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1254, 1112, 106, NULL, 'Nicely written!', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1255, 1112, 108, NULL, 'Looking forward to more of this.', 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1256, 1113, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1257, 1113, 102, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1258, 1113, 110, NULL, 'Looking forward to more of this.', 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1259, 1113, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1260, 1114, 107, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1261, 1115, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1262, 1116, 108, NULL, 'Nicely written!', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1263, 1116, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1264, 1117, 108, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-23 14:32:04', '2026-10-23 14:32:04'),
(1265, 1117, 106, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-22 14:32:04', '2026-10-22 14:32:04'),
(1266, 1117, 110, NULL, 'Looking forward to more of this.', 'published', '2026-10-21 14:32:04', '2026-10-21 14:32:04'),
(1267, 1118, 104, NULL, 'Looking forward to more of this.', 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1268, 1118, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1269, 1118, 103, NULL, 'Nicely written!', 'published', '2026-11-26 14:32:04', '2026-11-26 14:32:04'),
(1270, 1119, 110, NULL, 'Bookmarked for later.', 'published', '2026-11-05 14:32:04', '2026-11-05 14:32:04'),
(1271, 1120, 106, NULL, 'Looking forward to more of this.', 'published', '2026-11-06 14:32:04', '2026-11-06 14:32:04'),
(1272, 1120, 103, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-05 14:32:04', '2026-11-05 14:32:04'),
(1273, 1121, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-22 14:32:04', '2026-10-22 14:32:04'),
(1274, 1122, 108, NULL, 'Nicely written!', 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1275, 1123, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-06 14:32:04', '2026-11-06 14:32:04'),
(1276, 1123, 110, NULL, 'Bookmarked for later.', 'published', '2026-11-08 14:32:04', '2026-11-08 14:32:04'),
(1277, 1123, 105, NULL, 'Looking forward to more of this.', 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1278, 1123, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-08 14:32:04', '2026-11-08 14:32:04'),
(1279, 1124, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-28 14:32:04', '2026-10-28 14:32:04'),
(1280, 1124, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-27 14:32:04', '2026-10-27 14:32:04'),
(1281, 1124, 107, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-29 14:32:04', '2026-10-29 14:32:04'),
(1282, 1124, 110, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-28 14:32:04', '2026-10-28 14:32:04'),
(1283, 1125, 110, NULL, 'This helped a lot, thank you.', 'published', '2026-10-20 14:32:04', '2026-10-20 14:32:04'),
(1284, 1125, 101, NULL, 'Looking forward to more of this.', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1285, 1125, 104, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-18 14:32:04', '2026-10-18 14:32:04'),
(1286, 1125, 110, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-20 14:32:04', '2026-10-20 14:32:04'),
(1287, 1126, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1288, 1126, 101, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-16 14:32:04', '2026-10-16 14:32:04'),
(1289, 1126, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1290, 1127, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1291, 1127, 104, NULL, 'This helped a lot, thank you.', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1292, 1127, 101, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1293, 1127, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1294, 1129, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-10-30 14:32:04', '2026-10-30 14:32:04'),
(1295, 1131, 103, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1296, 1132, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-15 14:32:04', '2026-10-15 14:32:04'),
(1297, 1132, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1298, 1132, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1299, 1132, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1300, 1133, 101, NULL, 'Looking forward to more of this.', 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1301, 1133, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1302, 1133, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1303, 1133, 102, NULL, 'Looking forward to more of this.', 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1304, 1134, 110, NULL, 'This helped a lot, thank you.', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1305, 1134, 107, NULL, 'Nicely written!', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1306, 1134, 104, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1307, 1134, 102, NULL, 'Nicely written!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1308, 1135, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1309, 1135, 110, NULL, 'Looking forward to more of this.', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1310, 1135, 110, NULL, 'Bookmarked for later.', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1311, 1135, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1312, 1136, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1313, 1136, 107, NULL, 'Looking forward to more of this.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1314, 1137, 103, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1315, 1137, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1316, 1137, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1317, 1138, 110, NULL, 'Nicely written!', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1318, 1139, 107, NULL, 'Bookmarked for later.', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1319, 1139, 108, NULL, 'Nicely written!', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1320, 1140, 110, NULL, 'Bookmarked for later.', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1321, 1140, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1322, 1140, 106, NULL, 'Nicely written!', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04'),
(1323, 1143, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1324, 1143, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1325, 1143, 107, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1326, 1143, 105, NULL, 'Looking forward to more of this.', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1327, 1144, 103, NULL, 'Nicely written!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1328, 1145, 108, NULL, 'Nicely written!', 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1329, 1145, 110, NULL, 'This helped a lot, thank you.', 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1330, 1145, 103, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1331, 1145, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1332, 1149, 106, NULL, 'Looking forward to more of this.', 'published', '2026-10-23 14:32:04', '2026-10-23 14:32:04'),
(1333, 1149, 101, NULL, 'This helped a lot, thank you.', 'published', '2026-10-23 14:32:04', '2026-10-23 14:32:04'),
(1334, 1149, 103, NULL, 'Nicely written!', 'published', '2026-10-22 14:32:04', '2026-10-22 14:32:04'),
(1335, 1150, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-03 14:32:04', '2026-11-03 14:32:04'),
(1336, 1150, 108, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-06 14:32:04', '2026-11-06 14:32:04'),
(1337, 1150, 108, NULL, 'Nicely written!', 'published', '2026-11-06 14:32:04', '2026-11-06 14:32:04'),
(1338, 1150, 103, NULL, 'This helped a lot, thank you.', 'published', '2026-11-03 14:32:04', '2026-11-03 14:32:04'),
(1339, 1151, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-10-20 14:32:04', '2026-10-20 14:32:04'),
(1340, 1152, 110, NULL, 'Looking forward to more of this.', 'published', '2026-10-22 14:32:04', '2026-10-22 14:32:04'),
(1341, 1152, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-22 14:32:04', '2026-10-22 14:32:04'),
(1342, 1152, 105, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-21 14:32:04', '2026-10-21 14:32:04'),
(1343, 1152, 104, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-24 14:32:04', '2026-10-24 14:32:04'),
(1344, 1153, 102, NULL, 'This helped a lot, thank you.', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1345, 1153, 110, NULL, 'This helped a lot, thank you.', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1346, 1153, 109, NULL, 'Looking forward to more of this.', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1347, 1155, 102, NULL, 'Nicely written!', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1348, 1155, 104, NULL, 'Bookmarked for later.', 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1349, 1155, 106, NULL, 'Looking forward to more of this.', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1350, 1155, 103, NULL, 'Bookmarked for later.', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1351, 1156, 105, NULL, 'This helped a lot, thank you.', 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1352, 1156, 104, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1353, 1156, 103, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-23 14:32:04', '2026-11-23 14:32:04'),
(1354, 1157, 110, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1355, 1159, 105, NULL, 'Nicely written!', 'published', '2026-11-05 14:32:04', '2026-11-05 14:32:04'),
(1356, 1160, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1357, 1161, 105, NULL, 'This helped a lot, thank you.', 'published', '2026-10-12 14:32:04', '2026-10-12 14:32:04'),
(1358, 1163, 105, NULL, 'Nicely written!', 'published', '2026-11-08 14:32:04', '2026-11-08 14:32:04'),
(1359, 1163, 101, NULL, 'This helped a lot, thank you.', 'published', '2026-11-07 14:32:04', '2026-11-07 14:32:04'),
(1360, 1165, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-12 14:32:04', '2026-10-12 14:32:04'),
(1361, 1166, 101, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1362, 1166, 105, NULL, 'Bookmarked for later.', 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1363, 1166, 107, NULL, 'Bookmarked for later.', 'published', '2026-11-12 14:32:04', '2026-11-12 14:32:04'),
(1364, 1166, 110, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-11 14:32:04', '2026-11-11 14:32:04'),
(1365, 1167, 108, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1366, 1167, 106, NULL, 'Looking forward to more of this.', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1367, 1167, 109, NULL, 'Bookmarked for later.', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1368, 1168, 107, NULL, 'Nicely written!', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1369, 1168, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1370, 1169, 101, NULL, 'Looking forward to more of this.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1371, 1169, 108, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1372, 1169, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1373, 1169, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1374, 1170, 104, NULL, 'Nicely written!', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1375, 1170, 101, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1376, 1171, 103, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-24 14:32:04', '2026-11-24 14:32:04'),
(1377, 1171, 103, NULL, 'Nicely written!', 'published', '2026-11-22 14:32:04', '2026-11-22 14:32:04'),
(1378, 1172, 107, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1379, 1172, 107, NULL, 'Looking forward to more of this.', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1380, 1173, 104, NULL, 'This helped a lot, thank you.', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1381, 1173, 106, NULL, 'Nicely written!', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1382, 1175, 102, NULL, 'Looking forward to more of this.', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1383, 1176, 110, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1384, 1176, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-11-15 14:32:04', '2026-11-15 14:32:04'),
(1385, 1178, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1386, 1178, 107, NULL, 'Nicely written!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1387, 1178, 106, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1388, 1180, 104, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1389, 1181, 110, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-30 14:32:04', '2026-11-30 14:32:04'),
(1390, 1181, 105, NULL, 'Bookmarked for later.', 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1391, 1182, 108, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-20 14:32:04', '2026-11-20 14:32:04'),
(1392, 1182, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-11-21 14:32:04', '2026-11-21 14:32:04'),
(1393, 1183, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-18 14:32:04', '2026-10-18 14:32:04'),
(1394, 1183, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-19 14:32:04', '2026-10-19 14:32:04'),
(1395, 1183, 109, NULL, 'Nicely written!', 'published', '2026-10-17 14:32:04', '2026-10-17 14:32:04'),
(1396, 1186, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-28 14:32:04', '2026-10-28 14:32:04'),
(1397, 1187, 102, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1398, 1187, 101, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1399, 1187, 110, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1400, 1187, 104, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1401, 1189, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-28 14:32:04', '2026-11-28 14:32:04'),
(1402, 1189, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-25 14:32:04', '2026-11-25 14:32:04'),
(1403, 1191, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-10-12 14:32:04', '2026-10-12 14:32:04'),
(1404, 1191, 102, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-11 14:32:04', '2026-10-11 14:32:04'),
(1405, 1192, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1406, 1195, 107, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1407, 1196, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-11-09 14:32:04', '2026-11-09 14:32:04'),
(1408, 1196, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1409, 1196, 110, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-10 14:32:04', '2026-11-10 14:32:04'),
(1410, 1197, 108, NULL, 'Bookmarked for later.', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1411, 1197, 102, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1412, 1197, 110, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1413, 1198, 110, NULL, 'Bookmarked for later.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1414, 1198, 110, NULL, 'Looking forward to more of this.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1415, 1198, 110, NULL, 'Nicely written!', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1416, 1199, 108, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1417, 1199, 103, NULL, 'Nicely written!', 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1418, 1199, 102, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1419, 1199, 106, NULL, 'Looking forward to more of this.', 'published', '2026-11-14 14:32:04', '2026-11-14 14:32:04'),
(1420, 1200, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1421, 1200, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1422, 1200, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1423, 1200, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1424, 1201, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1425, 1202, 103, NULL, 'Bookmarked for later.', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1426, 1202, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1427, 1202, 109, NULL, 'Looking forward to more of this.', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1428, 1202, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-06 14:32:04', '2026-12-06 14:32:04'),
(1429, 1203, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1430, 1203, 107, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-01 14:32:04', '2026-12-01 14:32:04');
INSERT INTO `community_post_comments` (`comment_id`, `post_id`, `account_id`, `parent_comment_id`, `content`, `status`, `created_at`, `updated_at`) VALUES
(1431, 1203, 103, NULL, 'Bookmarked for later.', 'published', '2026-11-29 14:32:04', '2026-11-29 14:32:04'),
(1432, 1204, 101, NULL, 'Nicely written!', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1433, 1205, 101, NULL, 'Looking forward to more of this.', 'published', '2026-12-02 14:32:04', '2026-12-02 14:32:04'),
(1434, 1206, 108, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-04 14:32:04', '2026-12-04 14:32:04'),
(1435, 1208, 109, NULL, 'Nicely written!', 'published', '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(1436, 1208, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1437, 1208, 105, NULL, 'This helped a lot, thank you.', 'published', '2026-12-08 14:32:04', '2026-12-08 14:32:04'),
(1438, 1208, 102, NULL, 'Bookmarked for later.', 'published', '2026-12-09 14:32:04', '2026-12-09 14:32:04'),
(1439, 1209, 104, NULL, 'This helped a lot, thank you.', 'published', '2026-11-13 14:32:04', '2026-11-13 14:32:04'),
(1440, 1210, 107, NULL, 'Nicely written!', 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1441, 1210, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-27 14:32:04', '2026-11-27 14:32:04'),
(1442, 1211, 103, NULL, 'Nicely written!', 'published', '2026-11-16 14:32:04', '2026-11-16 14:32:04'),
(1443, 1211, 110, NULL, 'Nicely written!', 'published', '2026-11-19 14:32:04', '2026-11-19 14:32:04'),
(1444, 1211, 102, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-17 14:32:04', '2026-11-17 14:32:04'),
(1445, 1211, 104, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-18 14:32:04', '2026-11-18 14:32:04'),
(1446, 1213, 107, NULL, 'Bookmarked for later.', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1447, 1213, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1448, 1213, 104, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-05 14:32:04', '2026-12-05 14:32:04'),
(1449, 1213, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-07 14:32:04', '2026-12-07 14:32:04'),
(1450, 1215, 102, NULL, 'Nicely written!', 'published', '2026-12-03 14:32:04', '2026-12-03 14:32:04'),
(1451, 1215, 101, NULL, 'Looking forward to more of this.', 'published', '2026-12-06 14:32:05', '2026-12-06 14:32:05'),
(1452, 1218, 105, NULL, 'Looking forward to more of this.', 'published', '2026-10-28 14:32:05', '2026-10-28 14:32:05'),
(1453, 1220, 106, NULL, 'Bookmarked for later.', 'published', '2026-11-11 14:32:05', '2026-11-11 14:32:05'),
(1454, 1220, 109, NULL, 'Bookmarked for later.', 'published', '2026-11-14 14:32:05', '2026-11-14 14:32:05'),
(1455, 1220, 101, NULL, 'This helped a lot, thank you.', 'published', '2026-11-11 14:32:05', '2026-11-11 14:32:05'),
(1456, 1220, 105, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-12 14:32:05', '2026-11-12 14:32:05'),
(1457, 1222, 103, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-27 14:32:05', '2026-11-27 14:32:05'),
(1458, 1223, 103, NULL, 'This helped a lot, thank you.', 'published', '2026-11-27 14:32:05', '2026-11-27 14:32:05'),
(1459, 1223, 102, NULL, 'This helped a lot, thank you.', 'published', '2026-11-27 14:32:05', '2026-11-27 14:32:05'),
(1460, 1224, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-03 14:32:05', '2026-11-03 14:32:05'),
(1461, 1224, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-11-04 14:32:05', '2026-11-04 14:32:05'),
(1462, 1224, 102, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-03 14:32:05', '2026-11-03 14:32:05'),
(1463, 1224, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-04 14:32:05', '2026-11-04 14:32:05'),
(1464, 1225, 102, NULL, 'This helped a lot, thank you.', 'published', '2026-11-25 14:32:05', '2026-11-25 14:32:05'),
(1465, 1225, 103, NULL, 'Nicely written!', 'published', '2026-11-24 14:32:05', '2026-11-24 14:32:05'),
(1466, 1225, 103, NULL, 'Looking forward to more of this.', 'published', '2026-11-25 14:32:05', '2026-11-25 14:32:05'),
(1467, 1226, 104, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-27 14:32:05', '2026-11-27 14:32:05'),
(1468, 1226, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-27 14:32:05', '2026-11-27 14:32:05'),
(1469, 1226, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-11-24 14:32:05', '2026-11-24 14:32:05'),
(1470, 1227, 105, NULL, 'This helped a lot, thank you.', 'published', '2026-10-24 14:32:05', '2026-10-24 14:32:05'),
(1471, 1227, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-10-25 14:32:05', '2026-10-25 14:32:05'),
(1472, 1228, 103, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-28 14:32:05', '2026-10-28 14:32:05'),
(1473, 1228, 105, NULL, 'Nicely written!', 'published', '2026-10-25 14:32:05', '2026-10-25 14:32:05'),
(1474, 1229, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-10-25 14:32:05', '2026-10-25 14:32:05'),
(1475, 1229, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-26 14:32:05', '2026-10-26 14:32:05'),
(1476, 1229, 101, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-25 14:32:05', '2026-10-25 14:32:05'),
(1477, 1229, 108, NULL, 'Looking forward to more of this.', 'published', '2026-10-23 14:32:05', '2026-10-23 14:32:05'),
(1478, 1230, 101, NULL, 'This helped a lot, thank you.', 'published', '2026-10-31 14:32:05', '2026-10-31 14:32:05'),
(1479, 1230, 101, NULL, 'Bookmarked for later.', 'published', '2026-10-31 14:32:05', '2026-10-31 14:32:05'),
(1480, 1230, 107, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-31 14:32:05', '2026-10-31 14:32:05'),
(1481, 1231, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-09 14:32:05', '2026-12-09 14:32:05'),
(1482, 1231, 105, NULL, 'Looking forward to more of this.', 'published', '2026-12-08 14:32:05', '2026-12-08 14:32:05'),
(1483, 1231, 104, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-10 14:32:05', '2026-12-10 14:32:05'),
(1484, 1232, 107, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-04 14:32:05', '2026-11-04 14:32:05'),
(1485, 1232, 102, NULL, 'Bookmarked for later.', 'published', '2026-11-01 14:32:05', '2026-11-01 14:32:05'),
(1486, 1232, 110, NULL, 'This helped a lot, thank you.', 'published', '2026-11-04 14:32:05', '2026-11-04 14:32:05'),
(1487, 1232, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-03 14:32:05', '2026-11-03 14:32:05'),
(1488, 1234, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-09 14:32:05', '2026-12-09 14:32:05'),
(1489, 1235, 107, NULL, 'Nicely written!', 'published', '2026-12-08 14:32:05', '2026-12-08 14:32:05'),
(1490, 1236, 107, NULL, 'Bookmarked for later.', 'published', '2026-12-10 14:32:05', '2026-12-10 14:32:05'),
(1491, 1236, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-09 14:32:05', '2026-12-09 14:32:05'),
(1492, 1237, 101, NULL, 'Bookmarked for later.', 'published', '2026-11-27 14:32:05', '2026-11-27 14:32:05'),
(1493, 1237, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-25 14:32:05', '2026-11-25 14:32:05'),
(1494, 1237, 104, NULL, 'Looking forward to more of this.', 'published', '2026-11-27 14:32:05', '2026-11-27 14:32:05'),
(1495, 1237, 103, NULL, 'Bookmarked for later.', 'published', '2026-11-24 14:32:05', '2026-11-24 14:32:05'),
(1496, 1238, 110, NULL, 'Looking forward to more of this.', 'published', '2026-11-24 14:32:05', '2026-11-24 14:32:05'),
(1497, 1238, 110, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-25 14:32:05', '2026-11-25 14:32:05'),
(1498, 1238, 102, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1499, 1239, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-23 14:32:05', '2026-11-23 14:32:05'),
(1500, 1239, 103, NULL, 'Looking forward to more of this.', 'published', '2026-11-24 14:32:05', '2026-11-24 14:32:05'),
(1501, 1239, 101, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-26 14:32:05', '2026-11-26 14:32:05'),
(1502, 1240, 103, NULL, 'This helped a lot, thank you.', 'published', '2026-11-21 14:32:05', '2026-11-21 14:32:05'),
(1503, 1240, 103, NULL, 'Bookmarked for later.', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1504, 1240, 103, NULL, 'Nicely written!', 'published', '2026-11-19 14:32:05', '2026-11-19 14:32:05'),
(1505, 1240, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-11-20 14:32:05', '2026-11-20 14:32:05'),
(1506, 1241, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-05 14:32:05', '2026-12-05 14:32:05'),
(1507, 1241, 107, NULL, 'Looking forward to more of this.', 'published', '2026-12-05 14:32:05', '2026-12-05 14:32:05'),
(1508, 1241, 103, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-04 14:32:05', '2026-12-04 14:32:05'),
(1509, 1242, 108, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-17 14:32:05', '2026-11-17 14:32:05'),
(1510, 1242, 105, NULL, 'Nicely written!', 'published', '2026-11-16 14:32:05', '2026-11-16 14:32:05'),
(1511, 1242, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-17 14:32:05', '2026-11-17 14:32:05'),
(1512, 1243, 107, NULL, 'Looking forward to more of this.', 'published', '2026-12-02 14:32:05', '2026-12-02 14:32:05'),
(1513, 1243, 106, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-30 14:32:05', '2026-11-30 14:32:05'),
(1514, 1243, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-29 14:32:05', '2026-11-29 14:32:05'),
(1515, 1243, 104, NULL, 'Looking forward to more of this.', 'published', '2026-11-30 14:32:05', '2026-11-30 14:32:05'),
(1516, 1244, 109, NULL, 'Bookmarked for later.', 'published', '2026-12-07 14:32:05', '2026-12-07 14:32:05'),
(1517, 1244, 103, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-05 14:32:05', '2026-12-05 14:32:05'),
(1518, 1244, 102, NULL, 'Bookmarked for later.', 'published', '2026-12-05 14:32:05', '2026-12-05 14:32:05'),
(1519, 1245, 110, NULL, 'Nicely written!', 'published', '2026-11-16 14:32:05', '2026-11-16 14:32:05'),
(1520, 1247, 103, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-05 14:32:05', '2026-12-05 14:32:05'),
(1521, 1247, 108, NULL, 'Looking forward to more of this.', 'published', '2026-12-06 14:32:05', '2026-12-06 14:32:05'),
(1522, 1248, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-17 14:32:05', '2026-11-17 14:32:05'),
(1523, 1248, 102, NULL, 'Nicely written!', 'published', '2026-11-19 14:32:05', '2026-11-19 14:32:05'),
(1524, 1249, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-13 14:32:05', '2026-11-13 14:32:05'),
(1525, 1249, 101, NULL, 'Nicely written!', 'published', '2026-11-15 14:32:05', '2026-11-15 14:32:05'),
(1526, 1252, 105, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1527, 1252, 110, NULL, 'This helped a lot, thank you.', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1528, 1252, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-11-21 14:32:05', '2026-11-21 14:32:05'),
(1529, 1252, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-19 14:32:05', '2026-11-19 14:32:05'),
(1530, 1253, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-10-28 14:32:05', '2026-10-28 14:32:05'),
(1531, 1253, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-28 14:32:05', '2026-10-28 14:32:05'),
(1532, 1253, 102, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-29 14:32:05', '2026-10-29 14:32:05'),
(1533, 1253, 104, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-28 14:32:05', '2026-10-28 14:32:05'),
(1534, 1254, 101, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-20 14:32:05', '2026-10-20 14:32:05'),
(1535, 1254, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-19 14:32:05', '2026-10-19 14:32:05'),
(1536, 1254, 109, NULL, 'Bookmarked for later.', 'published', '2026-10-18 14:32:05', '2026-10-18 14:32:05'),
(1537, 1255, 102, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-16 14:32:05', '2026-11-16 14:32:05'),
(1538, 1255, 101, NULL, 'Bookmarked for later.', 'published', '2026-11-16 14:32:05', '2026-11-16 14:32:05'),
(1539, 1255, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-11-18 14:32:05', '2026-11-18 14:32:05'),
(1540, 1257, 108, NULL, 'Nicely written!', 'published', '2026-11-16 14:32:05', '2026-11-16 14:32:05'),
(1541, 1257, 104, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-15 14:32:05', '2026-11-15 14:32:05'),
(1542, 1258, 106, NULL, 'Bookmarked for later.', 'published', '2026-12-05 14:32:05', '2026-12-05 14:32:05'),
(1543, 1259, 103, NULL, 'Bookmarked for later.', 'published', '2026-10-14 14:32:05', '2026-10-14 14:32:05'),
(1544, 1259, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-10-14 14:32:05', '2026-10-14 14:32:05'),
(1545, 1259, 110, NULL, 'Looking forward to more of this.', 'published', '2026-10-16 14:32:05', '2026-10-16 14:32:05'),
(1546, 1259, 102, NULL, 'Looking forward to more of this.', 'published', '2026-10-16 14:32:05', '2026-10-16 14:32:05'),
(1547, 1260, 104, NULL, 'Nicely written!', 'published', '2026-11-26 14:32:05', '2026-11-26 14:32:05'),
(1548, 1261, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-01 14:32:05', '2026-11-01 14:32:05'),
(1549, 1261, 109, NULL, 'This helped a lot, thank you.', 'published', '2026-11-03 14:32:05', '2026-11-03 14:32:05'),
(1550, 1261, 103, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-03 14:32:05', '2026-11-03 14:32:05'),
(1551, 1261, 105, NULL, 'Nicely written!', 'published', '2026-11-03 14:32:05', '2026-11-03 14:32:05'),
(1552, 1262, 110, NULL, 'Bookmarked for later.', 'published', '2026-11-07 14:32:05', '2026-11-07 14:32:05'),
(1553, 1262, 109, NULL, 'Nicely written!', 'published', '2026-11-05 14:32:05', '2026-11-05 14:32:05'),
(1554, 1263, 109, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-15 14:32:05', '2026-11-15 14:32:05'),
(1555, 1263, 103, NULL, 'Looking forward to more of this.', 'published', '2026-11-15 14:32:05', '2026-11-15 14:32:05'),
(1556, 1264, 107, NULL, 'Bookmarked for later.', 'published', '2026-11-03 14:32:05', '2026-11-03 14:32:05'),
(1557, 1264, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-11-04 14:32:05', '2026-11-04 14:32:05'),
(1558, 1265, 107, NULL, 'Looking forward to more of this.', 'published', '2026-11-20 14:32:05', '2026-11-20 14:32:05'),
(1559, 1265, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-23 14:32:05', '2026-11-23 14:32:05'),
(1560, 1265, 106, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-20 14:32:05', '2026-11-20 14:32:05'),
(1561, 1265, 110, NULL, 'Looking forward to more of this.', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1562, 1266, 109, NULL, 'Nicely written!', 'published', '2026-12-03 14:32:05', '2026-12-03 14:32:05'),
(1563, 1266, 105, NULL, 'Looking forward to more of this.', 'published', '2026-12-04 14:32:05', '2026-12-04 14:32:05'),
(1564, 1266, 102, NULL, 'Bookmarked for later.', 'published', '2026-12-06 14:32:05', '2026-12-06 14:32:05'),
(1565, 1266, 102, NULL, 'Looking forward to more of this.', 'published', '2026-12-05 14:32:05', '2026-12-05 14:32:05'),
(1566, 1267, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-07 14:32:05', '2026-12-07 14:32:05'),
(1567, 1267, 108, NULL, 'Looking forward to more of this.', 'published', '2026-12-07 14:32:05', '2026-12-07 14:32:05'),
(1568, 1267, 109, NULL, 'Nicely written!', 'published', '2026-12-07 14:32:05', '2026-12-07 14:32:05'),
(1569, 1268, 101, NULL, 'Nicely written!', 'published', '2026-12-07 14:32:05', '2026-12-07 14:32:05'),
(1570, 1268, 105, NULL, 'Bookmarked for later.', 'published', '2026-12-05 14:32:05', '2026-12-05 14:32:05'),
(1571, 1268, 107, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-05 14:32:05', '2026-12-05 14:32:05'),
(1572, 1268, 104, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-07 14:32:05', '2026-12-07 14:32:05'),
(1573, 1269, 106, NULL, 'Looking forward to more of this.', 'published', '2026-11-28 14:32:05', '2026-11-28 14:32:05'),
(1574, 1269, 102, NULL, 'Looking forward to more of this.', 'published', '2026-11-27 14:32:05', '2026-11-27 14:32:05'),
(1575, 1269, 110, NULL, 'This helped a lot, thank you.', 'published', '2026-11-27 14:32:05', '2026-11-27 14:32:05'),
(1576, 1269, 107, NULL, 'Bookmarked for later.', 'published', '2026-11-25 14:32:05', '2026-11-25 14:32:05'),
(1577, 1270, 107, NULL, 'Bookmarked for later.', 'published', '2026-12-09 14:32:05', '2026-12-09 14:32:05'),
(1578, 1270, 102, NULL, 'Looking forward to more of this.', 'published', '2026-12-09 14:32:05', '2026-12-09 14:32:05'),
(1579, 1271, 105, NULL, 'Looking forward to more of this.', 'published', '2026-12-01 14:32:05', '2026-12-01 14:32:05'),
(1580, 1271, 103, NULL, 'Looking forward to more of this.', 'published', '2026-12-01 14:32:05', '2026-12-01 14:32:05'),
(1581, 1271, 109, NULL, 'Bookmarked for later.', 'published', '2026-12-03 14:32:05', '2026-12-03 14:32:05'),
(1582, 1272, 101, NULL, 'Nicely written!', 'published', '2026-12-06 14:32:05', '2026-12-06 14:32:05'),
(1583, 1272, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-08 14:32:05', '2026-12-08 14:32:05'),
(1584, 1272, 110, NULL, 'Bookmarked for later.', 'published', '2026-12-08 14:32:05', '2026-12-08 14:32:05'),
(1585, 1272, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-12-08 14:32:05', '2026-12-08 14:32:05'),
(1586, 1273, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-26 14:32:05', '2026-11-26 14:32:05'),
(1587, 1273, 102, NULL, 'Bookmarked for later.', 'published', '2026-11-26 14:32:05', '2026-11-26 14:32:05'),
(1588, 1273, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-11-25 14:32:05', '2026-11-25 14:32:05'),
(1589, 1273, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-25 14:32:05', '2026-11-25 14:32:05'),
(1590, 1274, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-09 14:32:05', '2026-12-09 14:32:05'),
(1591, 1274, 107, NULL, 'Great post, thanks for sharing!', 'published', '2026-12-10 14:32:05', '2026-12-10 14:32:05'),
(1592, 1275, 106, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1593, 1275, 107, NULL, 'This helped a lot, thank you.', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1594, 1275, 105, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-24 14:32:05', '2026-11-24 14:32:05'),
(1595, 1275, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-11-24 14:32:05', '2026-11-24 14:32:05'),
(1596, 1276, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-10 14:32:05', '2026-11-10 14:32:05'),
(1597, 1276, 104, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-11 14:32:05', '2026-11-11 14:32:05'),
(1598, 1276, 102, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-10 14:32:05', '2026-11-10 14:32:05'),
(1599, 1277, 101, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-13 14:32:05', '2026-11-13 14:32:05'),
(1600, 1277, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-11-15 14:32:05', '2026-11-15 14:32:05'),
(1601, 1277, 101, NULL, 'Bookmarked for later.', 'published', '2026-11-14 14:32:05', '2026-11-14 14:32:05'),
(1602, 1277, 101, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-15 14:32:05', '2026-11-15 14:32:05'),
(1603, 1278, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-26 14:32:05', '2026-11-26 14:32:05'),
(1604, 1278, 110, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-24 14:32:05', '2026-11-24 14:32:05'),
(1605, 1279, 110, NULL, 'Bookmarked for later.', 'published', '2026-11-12 14:32:05', '2026-11-12 14:32:05'),
(1606, 1279, 104, NULL, 'Looking forward to more of this.', 'published', '2026-11-12 14:32:05', '2026-11-12 14:32:05'),
(1607, 1279, 108, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-11 14:32:05', '2026-11-11 14:32:05'),
(1608, 1279, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-13 14:32:05', '2026-11-13 14:32:05'),
(1609, 1280, 106, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-15 14:32:05', '2026-11-15 14:32:05'),
(1610, 1281, 108, NULL, 'Looking forward to more of this.', 'published', '2026-11-20 14:32:05', '2026-11-20 14:32:05'),
(1611, 1282, 105, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-15 14:32:05', '2026-11-15 14:32:05'),
(1612, 1282, 105, NULL, 'Looking forward to more of this.', 'published', '2026-11-15 14:32:05', '2026-11-15 14:32:05'),
(1613, 1282, 103, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-13 14:32:05', '2026-11-13 14:32:05'),
(1614, 1283, 103, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-30 14:32:05', '2026-11-30 14:32:05'),
(1615, 1283, 102, NULL, 'Looking forward to more of this.', 'published', '2026-11-28 14:32:05', '2026-11-28 14:32:05'),
(1616, 1284, 105, NULL, 'This helped a lot, thank you.', 'published', '2026-10-22 14:32:05', '2026-10-22 14:32:05'),
(1617, 1284, 104, NULL, 'Bookmarked for later.', 'published', '2026-10-22 14:32:05', '2026-10-22 14:32:05'),
(1618, 1285, 103, NULL, 'This helped a lot, thank you.', 'published', '2026-10-20 14:32:05', '2026-10-20 14:32:05'),
(1619, 1285, 104, NULL, 'This helped a lot, thank you.', 'published', '2026-10-19 14:32:05', '2026-10-19 14:32:05'),
(1620, 1286, 106, NULL, 'Thanks everyone for the feedback!', 'published', '2026-10-15 14:32:05', '2026-10-15 14:32:05'),
(1621, 1287, 102, NULL, 'Nicely written!', 'published', '2026-11-07 14:32:05', '2026-11-07 14:32:05'),
(1622, 1287, 110, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-07 14:32:05', '2026-11-07 14:32:05'),
(1623, 1287, 108, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-07 14:32:05', '2026-11-07 14:32:05'),
(1624, 1287, 105, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-05 14:32:05', '2026-11-05 14:32:05'),
(1625, 1288, 107, NULL, 'Looking forward to more of this.', 'published', '2026-10-21 14:32:05', '2026-10-21 14:32:05'),
(1626, 1288, 108, NULL, 'Looking forward to more of this.', 'published', '2026-10-18 14:32:05', '2026-10-18 14:32:05'),
(1627, 1288, 106, NULL, 'Great post, thanks for sharing!', 'published', '2026-10-19 14:32:05', '2026-10-19 14:32:05'),
(1628, 1288, 105, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-19 14:32:05', '2026-10-19 14:32:05'),
(1629, 1290, 107, NULL, 'Bookmarked for later.', 'published', '2026-10-18 14:32:05', '2026-10-18 14:32:05'),
(1630, 1291, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-23 14:32:05', '2026-11-23 14:32:05'),
(1631, 1291, 102, NULL, 'Nicely written!', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1632, 1291, 106, NULL, 'Bookmarked for later.', 'published', '2026-11-23 14:32:05', '2026-11-23 14:32:05'),
(1633, 1291, 107, NULL, 'Nicely written!', 'published', '2026-11-24 14:32:05', '2026-11-24 14:32:05'),
(1634, 1292, 101, NULL, 'This helped a lot, thank you.', 'published', '2026-11-02 14:32:05', '2026-11-02 14:32:05'),
(1635, 1292, 102, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-01 14:32:05', '2026-11-01 14:32:05'),
(1636, 1292, 101, NULL, 'Does this still work after the latest patch?', 'published', '2026-10-31 14:32:05', '2026-10-31 14:32:05'),
(1637, 1293, 106, NULL, 'This helped a lot, thank you.', 'published', '2026-12-05 14:32:05', '2026-12-05 14:32:05'),
(1638, 1293, 108, NULL, 'Nicely written!', 'published', '2026-12-04 14:32:05', '2026-12-04 14:32:05'),
(1639, 1293, 103, NULL, 'Thanks everyone for the feedback!', 'published', '2026-12-04 14:32:05', '2026-12-04 14:32:05'),
(1640, 1294, 109, NULL, 'Great post, thanks for sharing!', 'published', '2026-11-21 14:32:05', '2026-11-21 14:32:05'),
(1641, 1294, 103, NULL, 'Does this still work after the latest patch?', 'published', '2026-11-21 14:32:05', '2026-11-21 14:32:05'),
(1642, 1294, 106, NULL, 'Bookmarked for later.', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1643, 1294, 101, NULL, 'Looking forward to more of this.', 'published', '2026-11-21 14:32:05', '2026-11-21 14:32:05'),
(1644, 1295, 104, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1645, 1295, 106, NULL, 'Nicely written!', 'published', '2026-11-22 14:32:05', '2026-11-22 14:32:05'),
(1646, 1296, 103, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-11 14:32:05', '2026-11-11 14:32:05'),
(1647, 1296, 108, NULL, 'This helped a lot, thank you.', 'published', '2026-11-12 14:32:05', '2026-11-12 14:32:05'),
(1648, 1296, 104, NULL, 'This helped a lot, thank you.', 'published', '2026-11-12 14:32:05', '2026-11-12 14:32:05'),
(1649, 1296, 109, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-11 14:32:05', '2026-11-11 14:32:05'),
(1650, 1297, 105, NULL, 'Nicely written!', 'published', '2026-11-23 14:32:05', '2026-11-23 14:32:05'),
(1651, 1297, 106, NULL, 'Bookmarked for later.', 'published', '2026-11-21 14:32:05', '2026-11-21 14:32:05'),
(1652, 1297, 110, NULL, 'Thanks everyone for the feedback!', 'published', '2026-11-23 14:32:05', '2026-11-23 14:32:05'),
(1653, 1005, 111, NULL, 'idont know', 'published', '2026-12-11 00:44:41', '2026-12-11 00:47:02');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `faq_articles`
--

CREATE TABLE `faq_articles` (
  `id` int(10) UNSIGNED NOT NULL,
  `title` varchar(150) NOT NULL,
  `category` varchar(100) NOT NULL,
  `body_json` longtext NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `faq_articles`
--

INSERT INTO `faq_articles` (`id`, `title`, `category`, `body_json`, `updated_at`) VALUES
(1, 'How to request a refund', 'Purchases & Refunds', '[{\"p\":\"You can request a refund for eligible purchases from your account purchase history.\"},{\"h\":\"Before you submit a request\"},{\"ul\":[\"Open the purchase details from your account.\",\"Choose the refund option and select a reason.\",\"Submit the request and check your email for updates.\"]},{\"p\":\"Refund eligibility depends on the purchase and playtime. Check the store policy for the latest details.\"}]', '2026-11-20 12:00:00'),
(2, 'I forgot my account name or password', 'Account', '[{\"p\":\"Use the account recovery option on the sign-in page to find your account or reset your password.\"},{\"ol\":[\"Choose the account recovery link.\",\"Enter the email address or phone number linked to the account.\",\"Follow the verification steps in the message you receive.\"]}]', '2026-11-18 12:00:00'),
(3, 'Why is my game download slow?', 'Steam Client', '[{\"p\":\"Download speed can be affected by other network activity, your selected download region, or local storage performance.\"},{\"h\":\"Things to try\"},{\"ul\":[\"Pause other downloads and streaming.\",\"Choose a nearby download region in Settings.\",\"Restart the client and your router.\"]}]', '2026-11-16 12:00:00'),
(4, 'How do I report abusive content?', 'Community', '[{\"p\":\"Use the Report option on the post or comment and choose the reason that best describes the issue. A moderator will review the report.\"}]', '2026-11-14 12:00:00'),
(5, 'hdhadshd', 'Account', '[{\"p\":\"hfdksjhfkjsdhfjsdkfsf hfjkshfjskfsjk\"}]', '2026-12-11 07:43:29');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `games`
--

CREATE TABLE `games` (
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `steam_app_id` bigint(20) UNSIGNED DEFAULT NULL,
  `name` varchar(180) NOT NULL,
  `slug` varchar(200) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `image_url` varchar(500) DEFAULT NULL,
  `base_price` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `final_price` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `discount_check` tinyint(1) NOT NULL DEFAULT 0,
  `currency` char(3) NOT NULL DEFAULT 'VND',
  `release_date` date DEFAULT NULL,
  `developer` varchar(180) DEFAULT NULL,
  `publisher` varchar(180) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Đang đổ dữ liệu cho bảng `games`
--

INSERT INTO `games` (`game_id`, `steam_app_id`, `name`, `slug`, `description`, `image_url`, `base_price`, `final_price`, `discount_check`, `currency`, `release_date`, `developer`, `publisher`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 730, 'Counter-Strike 2', NULL, 'Trong hai thập kỷ qua, Counter-Strike đã mang lại trải nghiệm thi đấu cao cấp, được nhào nặn bởi hàng triệu người chơi trên toàn cầu. Và giờ chương tiếp theo của câu chuyện CS chuẩn bị khởi màn. Đây là Counter-Strike 2.', 'steam_730.jpg', 0, 0, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 14:31:30', '2026-12-10 14:31:30'),
(2, 570, 'Dota 2', NULL, 'Mỗi ngày, hàng triệu người chơi toàn cầu nhập vai một trong hàng trăm tướng Dota để tham chiến. Và dù là giờ chơi thứ 10 hay 10000, luôn có điều mới để khám phá. Được cập nhật thường xuyên để lối chơi, tính năng và tướng luôn tiến hóa, Dota 2 như có sức sống của riêng mình.', 'steam_570.jpg', 0, 0, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 14:31:30', '2026-12-10 14:31:30'),
(3, 1245620, 'ELDEN RING', NULL, 'THE CRITICALLY ACCLAIMED FANTASY ACTION RPG. Rise, Tarnished, and be guided by grace to brandish the power of the Elden Ring and become an Elden Lord in the Lands Between.', 'steam_1245620.jpg', 990000, 990000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 14:31:31', '2026-12-10 14:31:31'),
(4, 413150, 'Stardew Valley', NULL, 'You\'ve inherited your grandfather\'s old farm plot in Stardew Valley. Armed with hand-me-down tools and a few coins, you set out to begin your new life. Can you learn to live off the land and turn these overgrown fields into a thriving home?', 'steam_413150.jpg', 165000, 165000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 14:31:31', '2026-12-10 14:31:31'),
(5, 1091500, 'Cyberpunk 2077', NULL, 'Cyberpunk 2077 is an open-world, action-adventure RPG set in the dark future of Night City — a dangerous megalopolis obsessed with power, glamor, and ceaseless body modification.', 'steam_1091500.jpg', 990000, 297000, 1, 'VND', NULL, NULL, NULL, 1, '2026-12-10 14:31:31', '2026-12-10 14:31:31'),
(6, 2868840, 'Slay the Spire 2', NULL, 'Tựa game xây dựng thẻ bài phong cách roguelike đỉnh cao nay đã có hậu bản! Xây dựng bộ bài độc đáo, chạm trán các sinh vật kỳ lạ và khám phá những cổ vật với sức mạnh vô song trong Slay the Spire 2!', 'steam_2868840.jpg', 312000, 312000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 14:31:31', '2026-12-10 14:31:31'),
(7, 312520, 'Rain World', NULL, 'You are a nomadic slugcat, both predator and prey in a broken ecosystem. Grab your spear and brave the industrial wastes, hunting enough food to survive, but be wary— other, bigger creatures have the same plan... and slugcats look delicious.', 'steam_312520.jpg', 312500, 312500, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 14:31:31', '2026-12-10 14:31:31'),
(8, 367520, 'Hollow Knight', NULL, 'Forge your own path in Hollow Knight! An epic action adventure through a vast ruined kingdom of insects and heroes. Explore twisting caverns, battle tainted creatures and befriend bizarre bugs, all in a classic, hand-drawn 2D style.', 'steam_367520.jpg', 165000, 165000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 14:31:31', '2026-12-10 14:31:31'),
(9, 1030300, 'Hollow Knight: Silksong', NULL, 'Discover a vast, haunted kingdom in Hollow Knight: Silksong! Explore, fight and survive as you ascend to the peak of a land ruled by silk and song.', 'steam_1030300.jpg', 220000, 220000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 14:31:31', '2026-12-10 14:31:31'),
(10, NULL, 'API Demo Product', NULL, 'A real MySQL-backed API demo product.', '', 12345, 12345, 0, 'VND', NULL, NULL, NULL, 0, '2026-12-10 17:15:48', '2026-12-10 22:36:17'),
(11, 1086940, 'Baldur\'s Gate 3', NULL, 'Baldur’s Gate 3 is a story-rich, party-based RPG set in the universe of Dungeons & Dragons, where your choices shape a tale of fellowship and betrayal, survival and sacrifice, and the lure of absolute power.', 'steam_1086940.jpg', 990000, 990000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 17:16:04', '2026-12-11 00:37:04'),
(12, 1145360, 'Hades', NULL, 'Defy the god of the dead as you hack and slash out of the Underworld in this rogue-like dungeon crawler from the creators of Bastion, Transistor, and Pyre.', 'steam_1145360.jpg', 321000, 321000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 17:16:05', '2026-12-11 00:37:04'),
(13, 620, 'Portal 2', NULL, 'Mở rộng \"Perpetual Testing Initiative\" để cho phép bạn thiết kế các câu đố phối hợp cho mình và bạn bè!', 'steam_620.jpg', 140000, 140000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 17:16:05', '2026-12-11 00:37:05'),
(14, 105600, 'Terraria', NULL, 'Dig, fight, explore, build! Nothing is impossible in this action-packed adventure game. Four Pack also available!', 'steam_105600.jpg', 142000, 142000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 17:16:06', '2026-12-11 00:37:05'),
(15, 440, 'Team Fortress 2', NULL, 'Chín lớp nhân vật riêng biệt mang đến nhiều lựa chọn tính cách và khả năng chiến thuật. Liên tục cập nhật với nội dung mới như chế độ chơi, bản đồ, thiết bị, và quan trọng nhất... mũ!', 'steam_440.jpg', 0, 0, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 17:16:07', '2026-12-11 00:37:06'),
(16, 292030, 'The Witcher 3: Wild Hunt — Remastered', NULL, 'The Witcher 3: Wild Hunt — Remastered modernizes the acclaimed role-playing game with a range of upgrades and enhancements. Become monster slayer for hire Geralt of Rivia and journey across a dark fantasy open world in an epic quest to find your adopted daughter Ciri.', 'steam_292030.jpg', 800000, 320000, 1, 'VND', NULL, NULL, NULL, 1, '2026-12-10 17:16:07', '2026-12-11 00:37:06'),
(17, 227300, 'Euro Truck Simulator 2', NULL, 'Travel across Europe as king of the road, a trucker who delivers important cargo across impressive distances! With dozens of cities to explore, your endurance, skill and speed will all be pushed to their limits.', 'steam_227300.jpg', 297000, 297000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 17:16:08', '2026-12-11 00:37:07'),
(18, 1794680, 'Vampire Survivors', NULL, 'Mow down thousands of night creatures and survive until dawn! Vampire Survivors is a gothic horror casual game with rogue-lite elements, where your choices can allow you to quickly snowball against the hundreds of monsters that get thrown at you. Be the bullet hell!', 'steam_1794680.jpg', 70000, 70000, 0, 'VND', NULL, NULL, NULL, 1, '2026-12-10 17:16:08', '2026-12-10 17:16:08');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `game_news`
--

CREATE TABLE `game_news` (
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `news_id` bigint(20) UNSIGNED NOT NULL,
  `pct_discounted` decimal(5,2) NOT NULL DEFAULT 0.00
) ;

--
-- Đang đổ dữ liệu cho bảng `game_news`
--

INSERT INTO `game_news` (`game_id`, `news_id`, `pct_discounted`) VALUES
(1, 11, 0.00),
(1, 12, 0.00),
(2, 21, 0.00),
(2, 22, 0.00),
(3, 31, 0.00),
(3, 32, 0.00),
(4, 41, 0.00),
(4, 42, 0.00),
(5, 51, 70.00),
(5, 52, 70.00),
(6, 61, 0.00),
(6, 62, 0.00),
(7, 71, 0.00),
(7, 72, 0.00),
(8, 81, 0.00),
(8, 82, 0.00),
(9, 91, 0.00),
(9, 92, 0.00);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `game_tags`
--

CREATE TABLE `game_tags` (
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `tag` varchar(80) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `game_tags`
--

INSERT INTO `game_tags` (`game_id`, `tag`) VALUES
(1, 'Chơi miễn phí'),
(1, 'Hành động'),
(2, 'Chiến thuật'),
(2, 'Chơi miễn phí'),
(2, 'Hành động'),
(3, 'Hành động'),
(3, 'Nhập vai (RPG)'),
(4, 'Indie'),
(4, 'Mô phỏng'),
(4, 'Nhập vai (RPG)'),
(5, 'Nhập vai (RPG)'),
(6, 'Chiến thuật'),
(6, 'Indie'),
(6, 'Truy cập sớm'),
(7, 'Hành động'),
(7, 'Indie'),
(7, 'Phiêu lưu'),
(8, 'Hành động'),
(8, 'Indie'),
(8, 'Phiêu lưu'),
(9, 'Hành động'),
(9, 'Indie'),
(9, 'Phiêu lưu'),
(10, 'API demo'),
(11, 'Chiến thuật'),
(11, 'Nhập vai (RPG)'),
(11, 'Phiêu lưu'),
(12, 'Hành động'),
(12, 'Indie'),
(12, 'Nhập vai (RPG)'),
(13, 'Hành động'),
(13, 'Phiêu lưu'),
(14, 'Hành động'),
(14, 'Indie'),
(14, 'Nhập vai (RPG)'),
(14, 'Phiêu lưu'),
(15, 'Chơi miễn phí'),
(15, 'Hành động'),
(16, 'Nhập vai (RPG)'),
(17, 'Indie'),
(17, 'Mô phỏng'),
(18, 'Đơn giản'),
(18, 'Hành động'),
(18, 'Indie'),
(18, 'Nhập vai (RPG)');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `media`
--

CREATE TABLE `media` (
  `media_id` bigint(20) UNSIGNED NOT NULL,
  `uploaded_by` bigint(20) UNSIGNED DEFAULT NULL,
  `storage_disk` varchar(30) NOT NULL DEFAULT 'local',
  `storage_path` varchar(500) NOT NULL,
  `original_name` varchar(255) DEFAULT NULL,
  `mime_type` varchar(100) NOT NULL,
  `file_size` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `width` int(10) UNSIGNED DEFAULT NULL,
  `height` int(10) UNSIGNED DEFAULT NULL,
  `alt_text` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `media`
--

INSERT INTO `media` (`media_id`, `uploaded_by`, `storage_disk`, `storage_path`, `original_name`, `mime_type`, `file_size`, `width`, `height`, `alt_text`, `created_at`) VALUES
(1, 111, 'local', '/public/uploads/avatars/5beb2dd05ae22a57ca9a7da95a1f72bd.jpg', 'Photo on 13-7-26 at 08.44.jpeg', 'image/jpeg', 180778, 1440, 960, 'admin', '2026-12-11 00:29:44'),
(2, 113, 'local', '/public/uploads/avatars/428876d8632e27190b13ddc50a7eeed6.jpg', 'Photo on 13-7-26 at 08.44.jpeg', 'image/jpeg', 180778, 1440, 960, 'member', '2026-12-11 00:35:43');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `news`
--

CREATE TABLE `news` (
  `news_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(180) NOT NULL,
  `duration` smallint(5) UNSIGNED DEFAULT NULL,
  `date_start` datetime NOT NULL,
  `date_end` datetime DEFAULT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `news`
--

INSERT INTO `news` (`news_id`, `name`, `duration`, `date_start`, `date_end`, `description`, `created_at`) VALUES
(11, 'Counter-Strike 2 Update', 7, '2026-11-23 23:02:07', NULL, NULL, '2026-12-10 14:31:30'),
(12, 'Counter-Strike 2 Update', 7, '2026-11-19 00:57:59', NULL, NULL, '2026-12-10 14:31:30'),
(21, '7.42a Gameplay Patch', 7, '2026-11-24 23:39:04', NULL, NULL, '2026-12-10 14:31:30'),
(22, '7.42 Gameplay Update', 7, '2026-11-18 20:00:46', NULL, NULL, '2026-12-10 14:31:31'),
(31, 'Alexander, Warrior Jar Artisan Keycap has arrived!', 7, '2026-10-30 09:39:00', NULL, NULL, '2026-12-10 14:31:31'),
(32, 'STARSCOURGE RADAHN JOINS THE ELDEN RING FIGUARTS MINI SERIES', 7, '2026-10-05 10:00:24', NULL, NULL, '2026-12-10 14:31:31'),
(41, 'Stardew Valley Merchandise Spotlight', 7, '2026-11-20 21:02:25', NULL, NULL, '2026-12-10 14:31:31'),
(42, 'Stardew Valley 10-year Anniversary', 7, '2026-02-26 23:40:00', NULL, NULL, '2026-12-10 14:31:31'),
(51, 'It’s All About You! — Cyberpunk: Edgerunners 2: The Next Edgerunners Legend', 7, '2026-11-27 14:20:26', NULL, NULL, '2026-12-10 14:31:31'),
(52, 'REDstreams – Cyberpunk: Edgerunners 2', 7, '2026-10-26 14:39:00', NULL, NULL, '2026-12-10 14:31:31'),
(61, 'Slay the Spire 2: For Your Consideration', 7, '2026-11-26 22:57:22', NULL, NULL, '2026-12-10 14:31:31'),
(62, 'Beta Patch Notes - v0.114.0', 7, '2026-11-25 01:42:13', NULL, NULL, '2026-12-10 14:31:31'),
(71, 'Lost in Cult Design Works Book!', 7, '2026-09-29 17:00:57', NULL, NULL, '2026-12-10 14:31:31'),
(72, 'New Merch! Rain World: Anthology Edition', 7, '2026-09-06 19:30:24', NULL, NULL, '2026-12-10 14:31:31'),
(81, 'Patch Version 1.5.12620 Now Live', 7, '2026-03-27 04:25:36', NULL, NULL, '2026-12-10 14:31:31'),
(82, 'Patch Version 1.5.12459 Now Live', 7, '2026-02-05 23:28:25', NULL, NULL, '2026-12-10 14:31:31'),
(91, 'Hollow Knight: Silksong - Sea of Sorrow, free for all players December 11!', 7, '2026-11-27 15:12:40', NULL, NULL, '2026-12-10 14:31:31'),
(92, 'Patch Version 1.0.30000 Now Live', 7, '2026-03-16 03:24:05', NULL, NULL, '2026-12-10 14:31:31');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `news_categories`
--

CREATE TABLE `news_categories` (
  `category_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `slug` varchar(120) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `news_categories`
--

INSERT INTO `news_categories` (`category_id`, `name`, `slug`, `created_at`) VALUES
(1, 'Cập nhật', 'cap-nhat', '2026-12-10 14:31:18'),
(2, 'Sự kiện', 'su-kien', '2026-12-10 14:31:18'),
(3, 'Cộng đồng', 'cong-dong', '2026-12-10 14:31:18'),
(4, 'Bảo trì', 'bao-tri', '2026-12-10 14:31:18'),
(5, 'Hướng dẫn', 'huong-dan', '2026-12-10 14:31:18');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `orders`
--

CREATE TABLE `orders` (
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `order_number` varchar(40) NOT NULL,
  `status` enum('pending','paid','processing','completed','cancelled','refunded') NOT NULL DEFAULT 'pending',
  `subtotal` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `discount_total` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `grand_total` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `currency` char(3) NOT NULL DEFAULT 'VND',
  `billing_name` varchar(120) DEFAULT NULL,
  `billing_email` varchar(254) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `order_items`
--

CREATE TABLE `order_items` (
  `order_item_id` bigint(20) UNSIGNED NOT NULL,
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `product_name_snapshot` varchar(180) NOT NULL,
  `unit_price` bigint(20) UNSIGNED NOT NULL,
  `quantity` smallint(5) UNSIGNED NOT NULL DEFAULT 1,
  `line_total` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `payments`
--

CREATE TABLE `payments` (
  `payment_id` bigint(20) UNSIGNED NOT NULL,
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `provider` varchar(50) NOT NULL,
  `provider_reference` varchar(150) DEFAULT NULL,
  `amount` bigint(20) UNSIGNED NOT NULL,
  `currency` char(3) NOT NULL DEFAULT 'VND',
  `status` enum('initiated','pending','succeeded','failed','refunded') NOT NULL DEFAULT 'initiated',
  `paid_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `post_reactions`
--

CREATE TABLE `post_reactions` (
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED NOT NULL,
  `reaction` enum('like','helpful','funny') NOT NULL DEFAULT 'like',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `product_categories`
--

CREATE TABLE `product_categories` (
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `category_id` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `product_news`
--

CREATE TABLE `product_news` (
  `article_id` bigint(20) UNSIGNED NOT NULL,
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `category_id` int(10) UNSIGNED NOT NULL,
  `author_id` bigint(20) UNSIGNED NOT NULL,
  `title` varchar(150) NOT NULL,
  `slug` varchar(120) NOT NULL,
  `excerpt` varchar(300) NOT NULL,
  `content` longtext NOT NULL,
  `status` enum('draft','published','archived') NOT NULL DEFAULT 'draft',
  `thumbnail_media_id` bigint(20) UNSIGNED DEFAULT NULL,
  `thumbnail_url` varchar(500) DEFAULT NULL,
  `published_at` datetime DEFAULT NULL,
  `meta_title` varchar(70) DEFAULT NULL,
  `meta_description` varchar(160) DEFAULT NULL,
  `keywords` varchar(500) DEFAULT NULL,
  `view_count` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `product_news`
--

INSERT INTO `product_news` (`article_id`, `game_id`, `category_id`, `author_id`, `title`, `slug`, `excerpt`, `content`, `status`, `thumbnail_media_id`, `thumbnail_url`, `published_at`, `meta_title`, `meta_description`, `keywords`, `view_count`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 101, 'Counter-Strike 2: bản cập nhật cân bằng bản đồ', 'counter-strike-2-can-bang-ban-do', 'Valve tinh chỉnh bản đồ thi đấu và sửa nhiều lỗi hiển thị trong bản cập nhật mới nhất.', '<p>Bản cập nhật mới tinh chỉnh các điểm giao tranh trên những bản đồ thi đấu phổ biến và sửa lỗi hiển thị khói.</p><h2>Thay đổi chính</h2><ul><li>Cân bằng lại vị trí đặt bom</li><li>Sửa lỗi âm thanh bước chân</li><li>Cải thiện hiệu năng trên máy cấu hình thấp</li></ul><p>Người chơi nên khởi động lại Steam để nhận bản vá đầy đủ.</p>', 'published', NULL, NULL, '2026-11-20 12:00:00', 'CS2 cập nhật cân bằng bản đồ', 'Tóm tắt các thay đổi mới nhất của Counter-Strike 2.', 'counter-strike 2, cập nhật, bản đồ', 0, '2026-12-10 14:41:37', '2026-12-10 14:41:37'),
(2, 2, 2, 101, 'Dota 2: sự kiện cuối năm bắt đầu', 'dota-2-su-kien-cuoi-nam', 'Sự kiện cuối năm mang đến nhiệm vụ mới, phần thưởng giới hạn và chế độ chơi vui nhộn.', '<p>Sự kiện cuối năm đã chính thức khởi động với nhiều nhiệm vụ hằng ngày và phần thưởng giới hạn thời gian.</p><p>Hoàn thành nhiệm vụ để nhận vật phẩm trang trí độc quyền cho hồ sơ của bạn.</p>', 'published', NULL, NULL, '2026-11-25 12:00:00', NULL, NULL, 'dota 2, sự kiện', 0, '2026-12-10 14:41:37', '2026-12-10 14:41:37'),
(3, 3, 5, 101, 'Elden Ring: hướng dẫn xây dựng nhân vật đầu game', 'elden-ring-huong-dan-nhan-vat-dau-game', 'Bản nháp hướng dẫn chọn lớp nhân vật và chỉ số cho người mới bắt đầu.', '<p>Bài hướng dẫn đang được biên soạn. Nội dung sẽ giúp người chơi mới chọn lớp nhân vật phù hợp.</p>', 'draft', NULL, NULL, NULL, NULL, NULL, 'elden ring, hướng dẫn', 0, '2026-12-10 14:41:37', '2026-12-10 14:41:37');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `product_news_comments`
--

CREATE TABLE `product_news_comments` (
  `comment_id` bigint(20) UNSIGNED NOT NULL,
  `article_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED DEFAULT NULL,
  `guest_name` varchar(80) DEFAULT NULL,
  `content` varchar(2000) NOT NULL,
  `status` enum('pending','approved','hidden','removed') NOT NULL DEFAULT 'pending',
  `parent_comment_id` bigint(20) UNSIGNED DEFAULT NULL,
  `moderated_by` bigint(20) UNSIGNED DEFAULT NULL,
  `moderated_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `product_news_comments`
--

INSERT INTO `product_news_comments` (`comment_id`, `article_id`, `account_id`, `guest_name`, `content`, `status`, `parent_comment_id`, `moderated_by`, `moderated_at`, `created_at`, `updated_at`) VALUES
(1, 1, 101, NULL, 'Cảm ơn bản tóm tắt, mong có thêm bản vá sớm!', 'approved', NULL, NULL, NULL, '2026-12-10 14:41:37', '2026-12-10 14:41:37');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `qa_answers`
--

CREATE TABLE `qa_answers` (
  `id` int(10) UNSIGNED NOT NULL,
  `question_id` int(10) UNSIGNED NOT NULL,
  `body` text NOT NULL,
  `author` varchar(100) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `votes` int(11) NOT NULL DEFAULT 0,
  `accepted` tinyint(1) NOT NULL DEFAULT 0,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `qa_answers`
--

INSERT INTO `qa_answers` (`id`, `question_id`, `body`, `author`, `created_at`, `votes`, `accepted`, `status`) VALUES
(1, 1, 'Verify the game files from the game Properties window, then restart the client. That fixed the same crash for me.', 'pixel_pete', '2026-11-19 11:00:00', 22, 1, 'approved'),
(2, 1, 'Try updating your graphics driver as well. The latest patch may require a newer version.', 'modder99', '2026-11-20 13:00:00', 5, 0, 'approved'),
(3, 2, 'Check that the exported chart is in the custom charts folder the game reads, then restart the game so it rescans the folder.', 'saigon_gamer', '2026-11-22 09:00:00', 4, 0, 'approved'),
(4, 3, 'You can still submit a request and explain the situation. The store will review it against the current refund policy.', 'helpful_player', '2026-11-16 17:10:00', 11, 0, 'approved'),
(5, 1, 'You can also use the client option to repair the installation, then restart the game.', 'helper_new', '2026-11-21 12:00:00', 0, 0, 'pending');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `qa_questions`
--

CREATE TABLE `qa_questions` (
  `id` int(10) UNSIGNED NOT NULL,
  `title` varchar(150) NOT NULL,
  `body` text NOT NULL,
  `author` varchar(100) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `views` int(11) NOT NULL DEFAULT 0,
  `votes` int(11) NOT NULL DEFAULT 0,
  `tags_json` text NOT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `qa_questions`
--

INSERT INTO `qa_questions` (`id`, `title`, `body`, `author`, `created_at`, `views`, `votes`, `tags_json`, `status`) VALUES
(1, 'Game crashes on launch after the latest update', 'Since the latest patch the game closes right after the logo screen. I already restarted my PC. What should I try next?', 'safe_user', '2026-11-18 10:00:00', 312, 14, '[\"crash\",\"windows\"]', 'approved'),
(2, 'How do I import custom charts into the song list?', 'I exported a chart from the editor, but it does not show up in the song list. Is there another step?', 'unkindled1', '2026-11-21 09:30:00', 98, 6, '[\"modding\",\"charts\"]', 'approved'),
(3, 'Can I request a refund after playing for three hours?', 'I bought a game last week and played about three hours. Can I still submit a refund request?', 'gabe_fan', '2026-11-15 16:45:00', 540, 9, '[\"refund\",\"purchases\"]', 'approved'),
(4, 'What settings help reduce stuttering?', 'I get short freezes when entering a new area. Which settings should I check first?', 'new_user', '2026-11-24 08:15:00', 0, 0, '[\"performance\",\"settings\"]', 'pending');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `reviews`
--

CREATE TABLE `reviews` (
  `review_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `rating_score` tinyint(3) UNSIGNED NOT NULL,
  `comment` text DEFAULT NULL,
  `is_recommended` tinyint(1) DEFAULT NULL,
  `hours_played` decimal(8,1) DEFAULT NULL,
  `helpful_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `status` enum('published','hidden','removed') NOT NULL DEFAULT 'published',
  `date_posted` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Đang đổ dữ liệu cho bảng `reviews`
--

INSERT INTO `reviews` (`review_id`, `account_id`, `game_id`, `rating_score`, `comment`, `is_recommended`, `hours_played`, `helpful_count`, `status`, `date_posted`, `updated_at`) VALUES
(1, 101, 1, 5, 'Fast rounds, great gunplay, and a high skill ceiling. Easy to keep coming back for one more match.', 1, 126.5, 0, 'published', '2026-11-18 14:20:00', '2026-12-10 14:41:37'),
(2, 101, 2, 4, 'A huge amount to learn, with satisfying team fights once everyone gets into the match.', 1, 84.0, 0, 'published', '2026-11-19 09:15:00', '2026-12-10 14:41:37'),
(3, 101, 3, 5, 'A memorable world to explore and challenging fights that feel rewarding when they finally click.', 1, 92.3, 0, 'published', '2026-11-20 21:05:00', '2026-12-10 14:41:37'),
(4, 101, 4, 5, 'A cozy game with surprising depth. There is always another farm project or villager story to enjoy.', 1, 57.8, 0, 'published', '2026-11-21 17:40:00', '2026-12-10 14:41:37'),
(5, 101, 5, 4, 'Night City is dense and full of memorable characters. The story and side quests are the highlights.', 1, 63.2, 0, 'published', '2026-11-22 11:30:00', '2026-12-10 14:41:37'),
(6, 101, 6, 4, 'Great deck-building runs and plenty of decisions to make. Early access still has rough edges.', 1, 18.6, 0, 'published', '2026-11-23 16:10:00', '2026-12-10 14:41:37'),
(7, 101, 7, 4, 'A strange and demanding survival adventure. It takes patience, but its world feels unlike anything else.', 1, 31.4, 0, 'published', '2026-11-24 20:55:00', '2026-12-10 14:41:37'),
(8, 101, 8, 5, 'Beautiful art, tight controls, and a world full of secrets. Exploring every corner is a joy.', 1, 44.7, 0, 'published', '2026-11-25 13:25:00', '2026-12-10 14:41:37'),
(9, 101, 9, 5, 'The movement and combat feel excellent, and the new kingdom is packed with things to discover.', 1, 22.1, 0, 'published', '2026-11-26 18:00:00', '2026-12-10 14:41:37');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `roles`
--

CREATE TABLE `roles` (
  `role_id` smallint(5) UNSIGNED NOT NULL,
  `role_key` varchar(30) NOT NULL,
  `role_name` varchar(60) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `roles`
--

INSERT INTO `roles` (`role_id`, `role_key`, `role_name`, `created_at`) VALUES
(1, 'admin', 'Administrator', '2026-12-10 14:31:18'),
(2, 'user', 'Member', '2026-12-10 14:31:18');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `site_contact_messages`
--

CREATE TABLE `site_contact_messages` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(254) NOT NULL,
  `phone` varchar(15) NOT NULL DEFAULT '',
  `subject` varchar(150) NOT NULL,
  `message` text NOT NULL,
  `status` enum('unread','read','replied') NOT NULL DEFAULT 'unread',
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `site_contact_messages`
--

INSERT INTO `site_contact_messages` (`id`, `name`, `email`, `phone`, `subject`, `message`, `status`, `created_at`) VALUES
(1, 'duytyuty', 'd@xn--yia.d', '1234567890', 'dfffff', 'ddfgddddddddddddddd', 'unread', '2026-12-11 07:29:10'),
(2, 'Nguyễn Minh Anh', 'contact.seed01@example.com', '', 'Không tải được game', 'Tôi đã mua game nhưng quá trình tải xuống liên tục bị gián đoạn.', 'unread', '2026-12-01 09:00:00'),
(3, 'Trần Quốc Huy', 'contact.seed02@example.com', '', 'Lỗi thanh toán', 'Tôi đã thanh toán nhưng đơn hàng vẫn chưa được xác nhận.', 'read', '2026-12-01 10:00:00'),
(4, 'Lê Hoàng Nam', 'contact.seed03@example.com', '', 'Yêu cầu hoàn tiền', 'Tôi muốn hỏi về điều kiện hoàn tiền cho game vừa mua.', 'replied', '2026-12-01 11:00:00'),
(5, 'Phạm Thu Hà', 'contact.seed04@example.com', '', 'Quên mật khẩu', 'Tôi không nhận được email đặt lại mật khẩu.', 'unread', '2026-12-02 12:00:00'),
(6, 'Võ Đức Long', 'contact.seed05@example.com', '', 'Góp ý giao diện', 'Mong cửa hàng bổ sung bộ lọc game theo mức giá.', 'read', '2026-12-02 13:00:00'),
(7, 'Đặng Gia Bảo', 'contact.seed06@example.com', '', 'Lỗi giỏ hàng', 'Sản phẩm biến mất khi tôi tải lại trang giỏ hàng.', 'replied', '2026-12-02 14:00:00'),
(8, 'Bùi Thanh Trúc', 'contact.seed07@example.com', '', 'Hỏi về khuyến mãi', 'Khi nào cửa hàng có đợt giảm giá tiếp theo?', 'unread', '2026-12-03 15:00:00'),
(9, 'Đỗ Minh Khang', 'contact.seed08@example.com', '', 'Cấu hình game', 'Tôi muốn biết cấu hình tối thiểu trước khi mua game.', 'read', '2026-12-03 16:00:00'),
(10, 'Hồ Ngọc Linh', 'contact.seed09@example.com', '', 'Bảo mật tài khoản', 'Tôi nhận thấy hoạt động đăng nhập bất thường.', 'replied', '2026-12-03 09:00:00'),
(11, 'Ngô Tuấn Kiệt', 'contact.seed10@example.com', '', 'Hỗ trợ đơn hàng', 'Tôi cần kiểm tra lại thông tin đơn hàng đã mua.', 'unread', '2026-12-04 10:00:00'),
(12, 'Nguyễn Minh Anh', 'contact.seed11@example.com', '', 'Không tải được game', 'Tôi đã mua game nhưng quá trình tải xuống liên tục bị gián đoạn.', 'read', '2026-12-04 11:00:00'),
(13, 'Trần Quốc Huy', 'contact.seed12@example.com', '', 'Lỗi thanh toán', 'Tôi đã thanh toán nhưng đơn hàng vẫn chưa được xác nhận.', 'replied', '2026-12-04 12:00:00'),
(14, 'Lê Hoàng Nam', 'contact.seed13@example.com', '', 'Yêu cầu hoàn tiền', 'Tôi muốn hỏi về điều kiện hoàn tiền cho game vừa mua.', 'unread', '2026-12-05 13:00:00'),
(15, 'Phạm Thu Hà', 'contact.seed14@example.com', '', 'Quên mật khẩu', 'Tôi không nhận được email đặt lại mật khẩu.', 'read', '2026-12-05 14:00:00'),
(16, 'Võ Đức Long', 'contact.seed15@example.com', '', 'Góp ý giao diện', 'Mong cửa hàng bổ sung bộ lọc game theo mức giá.', 'replied', '2026-12-05 15:00:00'),
(17, 'Đặng Gia Bảo', 'contact.seed16@example.com', '', 'Lỗi giỏ hàng', 'Sản phẩm biến mất khi tôi tải lại trang giỏ hàng.', 'unread', '2026-12-06 16:00:00'),
(18, 'Bùi Thanh Trúc', 'contact.seed17@example.com', '', 'Hỏi về khuyến mãi', 'Khi nào cửa hàng có đợt giảm giá tiếp theo?', 'read', '2026-12-06 09:00:00'),
(19, 'Đỗ Minh Khang', 'contact.seed18@example.com', '', 'Cấu hình game', 'Tôi muốn biết cấu hình tối thiểu trước khi mua game.', 'replied', '2026-12-06 10:00:00'),
(20, 'Hồ Ngọc Linh', 'contact.seed19@example.com', '', 'Bảo mật tài khoản', 'Tôi nhận thấy hoạt động đăng nhập bất thường.', 'unread', '2026-12-07 11:00:00'),
(21, 'Ngô Tuấn Kiệt', 'contact.seed20@example.com', '', 'Hỗ trợ đơn hàng', 'Tôi cần kiểm tra lại thông tin đơn hàng đã mua.', 'read', '2026-12-07 12:00:00'),
(22, 'Nguyễn Minh Anh', 'contact.seed21@example.com', '', 'Không tải được game', 'Tôi đã mua game nhưng quá trình tải xuống liên tục bị gián đoạn.', 'replied', '2026-12-07 13:00:00'),
(23, 'Trần Quốc Huy', 'contact.seed22@example.com', '', 'Lỗi thanh toán', 'Tôi đã thanh toán nhưng đơn hàng vẫn chưa được xác nhận.', 'unread', '2026-12-08 14:00:00'),
(24, 'Lê Hoàng Nam', 'contact.seed23@example.com', '', 'Yêu cầu hoàn tiền', 'Tôi muốn hỏi về điều kiện hoàn tiền cho game vừa mua.', 'read', '2026-12-08 15:00:00'),
(25, 'Phạm Thu Hà', 'contact.seed24@example.com', '', 'Quên mật khẩu', 'Tôi không nhận được email đặt lại mật khẩu.', 'replied', '2026-12-08 16:00:00'),
(26, 'Võ Đức Long', 'contact.seed25@example.com', '', 'Góp ý giao diện', 'Mong cửa hàng bổ sung bộ lọc game theo mức giá.', 'unread', '2026-12-09 09:00:00'),
(27, 'Đặng Gia Bảo', 'contact.seed26@example.com', '', 'Lỗi giỏ hàng', 'Sản phẩm biến mất khi tôi tải lại trang giỏ hàng.', 'read', '2026-12-09 10:00:00'),
(28, 'Bùi Thanh Trúc', 'contact.seed27@example.com', '', 'Hỏi về khuyến mãi', 'Khi nào cửa hàng có đợt giảm giá tiếp theo?', 'replied', '2026-12-09 11:00:00'),
(29, 'Đỗ Minh Khang', 'contact.seed28@example.com', '', 'Cấu hình game', 'Tôi muốn biết cấu hình tối thiểu trước khi mua game.', 'replied', '2026-12-10 12:00:00'),
(30, 'Hồ Ngọc Linh', 'contact.seed29@example.com', '', 'Bảo mật tài khoản', 'Tôi nhận thấy hoạt động đăng nhập bất thường.', 'read', '2026-12-10 13:00:00'),
(31, 'Ngô Tuấn Kiệt', 'contact.seed30@example.com', '', 'Hỗ trợ đơn hàng', 'Tôi cần kiểm tra lại thông tin đơn hàng đã mua.', 'replied', '2026-12-10 14:00:00'),
(33, 'hssss', 's@m.vs', '0000000000', 'sssss', 'sssssssssssssss', 'unread', '2026-12-11 07:39:17');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `site_content_settings`
--

CREATE TABLE `site_content_settings` (
  `setting_key` varchar(64) NOT NULL,
  `setting_value` text NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `site_content_settings`
--

INSERT INTO `site_content_settings` (`setting_key`, `setting_value`, `updated_at`) VALUES
('address', '268 Lý Thường Kiệt, Quận 10, TP.HCM', '2026-12-11 00:41:04'),
('email', 'support@steamproject.local', '2026-12-11 00:41:04'),
('facebook', '', '2026-12-11 00:41:04'),
('footer_text', '© 2026 SteamProject. Educational project.', '2026-12-11 00:41:04'),
('hero_image', '', '2026-12-11 00:41:04'),
('hero_subtitle', 'Khám phá, mua và chơi những tựa game yêu thích.', '2026-12-11 00:41:04'),
('hero_title', 'Welcome to Steam', '2026-12-11 00:41:04'),
('intro', 'SteamProject là nền tảng khám phá và mua game được xây dựng cho đồ án Lập trình web của nhóm chúng tôi', '2026-12-11 00:41:04'),
('logo', '/public/assets/images/utils/logo_steam.png', '2026-12-11 00:41:04'),
('open_hours', 'Thứ 2 - Thứ 6: 8:00 - 17:00', '2026-12-11 00:41:04'),
('phone', '0123456789', '2026-12-11 00:41:04'),
('site_name', 'Steam Project', '2026-12-11 00:41:04');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `store_carts`
--

CREATE TABLE `store_carts` (
  `cart_id` bigint(20) UNSIGNED NOT NULL,
  `session_key` varchar(128) NOT NULL,
  `customer_name` varchar(120) NOT NULL DEFAULT 'Guest',
  `status` enum('active','abandoned','converted') NOT NULL DEFAULT 'active',
  `converted_order_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `store_carts`
--

INSERT INTO `store_carts` (`cart_id`, `session_key`, `customer_name`, `status`, `converted_order_id`, `created_at`, `updated_at`) VALUES
(1, '4d816f42991892bf53b0b85ae65666a1', 'admin', 'converted', 1, '2026-12-10 17:14:54', '2026-12-10 17:14:55'),
(3, '49b833e1a6df1c4442f0cde57bd6ecd6', 'admin', 'active', NULL, '2026-12-10 17:15:13', '2026-12-10 17:15:13'),
(5, 'c67a0379dfff225228b45e03777ada78', 'admin', 'active', NULL, '2026-12-10 22:28:34', '2026-12-10 22:28:37'),
(7, '23af1ec4662f42dac5cc361f3a53c4c2', 'member', 'active', NULL, '2026-12-10 22:33:16', '2026-12-10 22:33:16'),
(8, '8b4135b715b823a391d13a4a18b008a1', 'admin', 'active', NULL, '2026-12-10 22:34:03', '2026-12-10 22:34:03'),
(9, '692dc2a7ab36481c4ba2b0a5c33cb6eb', 'member', 'active', NULL, '2026-12-11 00:35:53', '2026-12-11 00:35:53');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `store_cart_items`
--

CREATE TABLE `store_cart_items` (
  `cart_id` bigint(20) UNSIGNED NOT NULL,
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `quantity` smallint(5) UNSIGNED NOT NULL
) ;

--
-- Đang đổ dữ liệu cho bảng `store_cart_items`
--

INSERT INTO `store_cart_items` (`cart_id`, `game_id`, `quantity`) VALUES
(1, 1, 1),
(3, 5, 1),
(3, 6, 1),
(5, 1, 1),
(7, 1, 1),
(8, 1, 1),
(9, 1, 1);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `store_orders`
--

CREATE TABLE `store_orders` (
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED DEFAULT NULL,
  `session_key` varchar(128) NOT NULL,
  `customer_name` varchar(120) NOT NULL DEFAULT 'Guest',
  `status` enum('pending','processing','completed','cancelled') NOT NULL DEFAULT 'pending',
  `total_price` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `store_orders`
--

INSERT INTO `store_orders` (`order_id`, `account_id`, `session_key`, `customer_name`, `status`, `total_price`, `created_at`, `updated_at`) VALUES
(1, 111, '4d816f42991892bf53b0b85ae65666a1', 'admin', 'pending', 0, '2026-12-10 17:14:55', '2026-12-10 17:14:55'),
(2, 111, '4d816f42991892bf53b0b85ae65666a1', 'admin', 'processing', 0, '2026-12-10 17:14:55', '2026-12-10 17:15:48');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `store_order_items`
--

CREATE TABLE `store_order_items` (
  `order_item_id` bigint(20) UNSIGNED NOT NULL,
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `game_name` varchar(180) NOT NULL,
  `unit_price` bigint(20) UNSIGNED NOT NULL,
  `quantity` smallint(5) UNSIGNED NOT NULL,
  `line_total` bigint(20) UNSIGNED NOT NULL
) ;

--
-- Đang đổ dữ liệu cho bảng `store_order_items`
--

INSERT INTO `store_order_items` (`order_item_id`, `order_id`, `game_id`, `game_name`, `unit_price`, `quantity`, `line_total`) VALUES
(1, 1, 1, 'Counter-Strike 2', 0, 1, 0),
(2, 2, 1, 'Counter-Strike 2', 0, 1, 0),
(3, 2, 2, 'Dota 2', 0, 3, 0);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `users`
--

CREATE TABLE `users` (
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `role_id` smallint(5) UNSIGNED NOT NULL,
  `user_name` varchar(50) NOT NULL,
  `email` varchar(254) NOT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `display_name` varchar(80) DEFAULT NULL,
  `avatar_media_id` bigint(20) UNSIGNED DEFAULT NULL,
  `bio` varchar(500) DEFAULT NULL,
  `status` enum('active','pending','suspended','deleted') NOT NULL DEFAULT 'active',
  `email_verified_at` datetime DEFAULT NULL,
  `last_login_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `users`
--

INSERT INTO `users` (`account_id`, `role_id`, `user_name`, `email`, `phone_number`, `password_hash`, `display_name`, `avatar_media_id`, `bio`, `status`, `email_verified_at`, `last_login_at`, `created_at`, `updated_at`) VALUES
(101, 2, 'gabe_fan', 'gabe_fan@steamproject.local', NULL, '!', 'gabe_fan', NULL, NULL, 'active', NULL, NULL, '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(102, 2, 'pixel_pete', 'pixel_pete@steamproject.local', NULL, '!', 'pixel_pete', NULL, NULL, 'active', NULL, NULL, '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(103, 2, 'modder99', 'modder99@steamproject.local', NULL, '!', 'modder99', NULL, NULL, 'active', NULL, NULL, '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(104, 2, 'saigon_gamer', 'saigon_gamer@steamproject.local', NULL, '!', 'saigon_gamer', NULL, NULL, 'active', NULL, NULL, '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(105, 2, 'indie_lover', 'indie_lover@steamproject.local', NULL, '!', 'indie_lover', NULL, NULL, 'active', NULL, NULL, '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(106, 2, 'padmaster', 'padmaster@steamproject.local', NULL, '!', 'padmaster', NULL, NULL, 'active', NULL, NULL, '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(107, 2, 'safe_user', 'safe_user@steamproject.local', NULL, '!', 'safe_user', NULL, NULL, 'active', NULL, NULL, '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(108, 2, 'unkindled1', 'unkindled1@steamproject.local', NULL, '!', 'unkindled1', NULL, NULL, 'active', NULL, NULL, '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(109, 2, 'Isaaa', 'isaaa@steamproject.local', NULL, '!', 'Isaaa', NULL, NULL, 'active', NULL, NULL, '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(110, 2, 'mazilla3', 'mazilla3@steamproject.local', NULL, '!', 'mazilla3', NULL, NULL, 'active', NULL, NULL, '2026-12-10 14:32:04', '2026-12-10 14:32:04'),
(111, 1, 'admin', 'admin@aa.com', '0123456789', '$2y$12$u5sLJ4rMRL.ep9vcpo0j7udq0VAMcNdnqZB5tHpbYSOPB.pvNPlTi', 'admin', 1, NULL, 'active', NULL, '2026-12-11 07:37:03', '2026-12-10 14:34:25', '2026-12-11 00:37:03'),
(113, 2, 'member', 'member@g.cc', '0987654321', '$2y$12$q5QhsojNVaGvZ5tMqa7rmelDeLG37Sd3IXLBHbaOvCrJ90WWcuR8m', 'member', 2, NULL, 'active', NULL, '2026-12-11 07:35:32', '2026-12-10 22:33:03', '2026-12-11 00:35:43');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `wishlist_items`
--

CREATE TABLE `wishlist_items` (
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `game_id` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Chỉ mục cho các bảng đã đổ
--

--
-- Chỉ mục cho bảng `about_page_content`
--
ALTER TABLE `about_page_content`
  ADD PRIMARY KEY (`id`);

--
-- Chỉ mục cho bảng `carts`
--
ALTER TABLE `carts`
  ADD PRIMARY KEY (`cart_id`),
  ADD KEY `idx_carts_user_status` (`account_id`,`status`);

--
-- Chỉ mục cho bảng `cart_items`
--
ALTER TABLE `cart_items`
  ADD PRIMARY KEY (`cart_item_id`),
  ADD UNIQUE KEY `uq_cart_game` (`cart_id`,`game_id`),
  ADD KEY `fk_cart_items_game` (`game_id`);

--
-- Chỉ mục cho bảng `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `uq_categories_slug` (`slug`),
  ADD KEY `idx_categories_parent` (`parent_id`);

--
-- Chỉ mục cho bảng `comment_reports`
--
ALTER TABLE `comment_reports`
  ADD PRIMARY KEY (`report_id`),
  ADD KEY `idx_reports_status_date` (`status`,`created_at`),
  ADD KEY `idx_reports_comment` (`comment_type`,`comment_id`),
  ADD KEY `fk_reports_reporter` (`reporter_id`),
  ADD KEY `fk_reports_reviewer` (`reviewed_by`);

--
-- Chỉ mục cho bảng `community_posts`
--
ALTER TABLE `community_posts`
  ADD PRIMARY KEY (`post_id`),
  ADD KEY `idx_community_game_type_status_date` (`game_id`,`post_type`,`status`,`created_at`),
  ADD KEY `idx_community_author` (`account_id`),
  ADD KEY `fk_community_media` (`media_id`);

--
-- Chỉ mục cho bảng `community_post_comments`
--
ALTER TABLE `community_post_comments`
  ADD PRIMARY KEY (`comment_id`),
  ADD KEY `idx_cpc_post_date` (`post_id`,`status`,`created_at`),
  ADD KEY `fk_cpc_user` (`account_id`),
  ADD KEY `fk_cpc_parent` (`parent_comment_id`);

--
-- Chỉ mục cho bảng `faq_articles`
--
ALTER TABLE `faq_articles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_faq_articles_category` (`category`);

--
-- Chỉ mục cho bảng `games`
--
ALTER TABLE `games`
  ADD PRIMARY KEY (`game_id`),
  ADD UNIQUE KEY `uq_games_steam_app` (`steam_app_id`),
  ADD UNIQUE KEY `uq_games_slug` (`slug`),
  ADD KEY `idx_games_active_name` (`is_active`,`name`);

--
-- Chỉ mục cho bảng `game_news`
--
ALTER TABLE `game_news`
  ADD PRIMARY KEY (`game_id`,`news_id`),
  ADD KEY `fk_game_news_news` (`news_id`);

--
-- Chỉ mục cho bảng `game_tags`
--
ALTER TABLE `game_tags`
  ADD PRIMARY KEY (`game_id`,`tag`),
  ADD KEY `idx_game_tags_tag` (`tag`);

--
-- Chỉ mục cho bảng `media`
--
ALTER TABLE `media`
  ADD PRIMARY KEY (`media_id`),
  ADD KEY `idx_media_uploader` (`uploaded_by`);

--
-- Chỉ mục cho bảng `news`
--
ALTER TABLE `news`
  ADD PRIMARY KEY (`news_id`),
  ADD KEY `idx_news_dates` (`date_start`,`date_end`);

--
-- Chỉ mục cho bảng `news_categories`
--
ALTER TABLE `news_categories`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `uq_news_categories_slug` (`slug`);

--
-- Chỉ mục cho bảng `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD UNIQUE KEY `uq_orders_number` (`order_number`),
  ADD KEY `idx_orders_user_date` (`account_id`,`created_at`);

--
-- Chỉ mục cho bảng `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`order_item_id`),
  ADD KEY `idx_order_items_order` (`order_id`),
  ADD KEY `fk_order_items_game` (`game_id`);

--
-- Chỉ mục cho bảng `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`payment_id`),
  ADD UNIQUE KEY `uq_payment_provider_ref` (`provider`,`provider_reference`),
  ADD KEY `idx_payments_order` (`order_id`);

--
-- Chỉ mục cho bảng `post_reactions`
--
ALTER TABLE `post_reactions`
  ADD PRIMARY KEY (`account_id`,`post_id`,`reaction`),
  ADD KEY `fk_reactions_post` (`post_id`);

--
-- Chỉ mục cho bảng `product_categories`
--
ALTER TABLE `product_categories`
  ADD PRIMARY KEY (`game_id`,`category_id`),
  ADD KEY `fk_pc_category` (`category_id`);

--
-- Chỉ mục cho bảng `product_news`
--
ALTER TABLE `product_news`
  ADD PRIMARY KEY (`article_id`),
  ADD UNIQUE KEY `uq_product_news_slug` (`slug`),
  ADD KEY `idx_product_news_game_status_date` (`game_id`,`status`,`published_at`),
  ADD KEY `idx_product_news_category` (`category_id`),
  ADD KEY `idx_product_news_author` (`author_id`),
  ADD KEY `fk_product_news_media` (`thumbnail_media_id`);

--
-- Chỉ mục cho bảng `product_news_comments`
--
ALTER TABLE `product_news_comments`
  ADD PRIMARY KEY (`comment_id`),
  ADD KEY `idx_pnc_article_status_date` (`article_id`,`status`,`created_at`),
  ADD KEY `idx_pnc_account` (`account_id`),
  ADD KEY `fk_pnc_parent` (`parent_comment_id`),
  ADD KEY `fk_pnc_moderator` (`moderated_by`);

--
-- Chỉ mục cho bảng `qa_answers`
--
ALTER TABLE `qa_answers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_qa_answers_question` (`question_id`),
  ADD KEY `idx_qa_answers_status` (`status`);

--
-- Chỉ mục cho bảng `qa_questions`
--
ALTER TABLE `qa_questions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_qa_questions_status_created` (`status`,`created_at`);

--
-- Chỉ mục cho bảng `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`review_id`),
  ADD UNIQUE KEY `uq_review_user_game` (`account_id`,`game_id`),
  ADD KEY `idx_reviews_game_date` (`game_id`,`date_posted`);

--
-- Chỉ mục cho bảng `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`role_id`),
  ADD UNIQUE KEY `uq_roles_key` (`role_key`);

--
-- Chỉ mục cho bảng `site_contact_messages`
--
ALTER TABLE `site_contact_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_contact_status_date` (`status`,`created_at`),
  ADD KEY `idx_contact_created` (`created_at`);

--
-- Chỉ mục cho bảng `site_content_settings`
--
ALTER TABLE `site_content_settings`
  ADD PRIMARY KEY (`setting_key`);

--
-- Chỉ mục cho bảng `store_carts`
--
ALTER TABLE `store_carts`
  ADD PRIMARY KEY (`cart_id`),
  ADD KEY `idx_store_carts_session_status` (`session_key`,`status`,`cart_id`),
  ADD KEY `idx_store_carts_status_updated` (`status`,`updated_at`),
  ADD KEY `idx_store_carts_converted_order` (`converted_order_id`);

--
-- Chỉ mục cho bảng `store_cart_items`
--
ALTER TABLE `store_cart_items`
  ADD PRIMARY KEY (`cart_id`,`game_id`),
  ADD KEY `fk_store_cart_items_game` (`game_id`);

--
-- Chỉ mục cho bảng `store_orders`
--
ALTER TABLE `store_orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `idx_store_orders_status_created` (`status`,`created_at`),
  ADD KEY `idx_store_orders_account_created` (`account_id`,`created_at`);

--
-- Chỉ mục cho bảng `store_order_items`
--
ALTER TABLE `store_order_items`
  ADD PRIMARY KEY (`order_item_id`),
  ADD KEY `idx_store_order_items_order` (`order_id`);

--
-- Chỉ mục cho bảng `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`account_id`),
  ADD UNIQUE KEY `uq_users_username` (`user_name`),
  ADD UNIQUE KEY `uq_users_email` (`email`),
  ADD KEY `idx_users_role_status` (`role_id`,`status`),
  ADD KEY `fk_users_avatar` (`avatar_media_id`);

--
-- Chỉ mục cho bảng `wishlist_items`
--
ALTER TABLE `wishlist_items`
  ADD PRIMARY KEY (`account_id`,`game_id`),
  ADD KEY `fk_wishlist_game` (`game_id`);

--
-- AUTO_INCREMENT cho các bảng đã đổ
--

--
-- AUTO_INCREMENT cho bảng `carts`
--
ALTER TABLE `carts`
  MODIFY `cart_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `cart_items`
--
ALTER TABLE `cart_items`
  MODIFY `cart_item_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `comment_reports`
--
ALTER TABLE `comment_reports`
  MODIFY `report_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `community_posts`
--
ALTER TABLE `community_posts`
  MODIFY `post_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1298;

--
-- AUTO_INCREMENT cho bảng `community_post_comments`
--
ALTER TABLE `community_post_comments`
  MODIFY `comment_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1654;

--
-- AUTO_INCREMENT cho bảng `faq_articles`
--
ALTER TABLE `faq_articles`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT cho bảng `games`
--
ALTER TABLE `games`
  MODIFY `game_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `media`
--
ALTER TABLE `media`
  MODIFY `media_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT cho bảng `news`
--
ALTER TABLE `news`
  MODIFY `news_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=93;

--
-- AUTO_INCREMENT cho bảng `news_categories`
--
ALTER TABLE `news_categories`
  MODIFY `category_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT cho bảng `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `order_items`
--
ALTER TABLE `order_items`
  MODIFY `order_item_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `payments`
--
ALTER TABLE `payments`
  MODIFY `payment_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `product_news`
--
ALTER TABLE `product_news`
  MODIFY `article_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT cho bảng `product_news_comments`
--
ALTER TABLE `product_news_comments`
  MODIFY `comment_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT cho bảng `qa_answers`
--
ALTER TABLE `qa_answers`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT cho bảng `qa_questions`
--
ALTER TABLE `qa_questions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT cho bảng `reviews`
--
ALTER TABLE `reviews`
  MODIFY `review_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `roles`
--
ALTER TABLE `roles`
  MODIFY `role_id` smallint(5) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT cho bảng `site_contact_messages`
--
ALTER TABLE `site_contact_messages`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- AUTO_INCREMENT cho bảng `store_carts`
--
ALTER TABLE `store_carts`
  MODIFY `cart_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT cho bảng `store_orders`
--
ALTER TABLE `store_orders`
  MODIFY `order_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT cho bảng `store_order_items`
--
ALTER TABLE `store_order_items`
  MODIFY `order_item_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `users`
--
ALTER TABLE `users`
  MODIFY `account_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=114;

--
-- Các ràng buộc cho các bảng đã đổ
--

--
-- Các ràng buộc cho bảng `carts`
--
ALTER TABLE `carts`
  ADD CONSTRAINT `fk_carts_user` FOREIGN KEY (`account_id`) REFERENCES `users` (`account_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `cart_items`
--
ALTER TABLE `cart_items`
  ADD CONSTRAINT `fk_cart_items_cart` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`cart_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cart_items_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`game_id`) ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `categories`
--
ALTER TABLE `categories`
  ADD CONSTRAINT `fk_categories_parent` FOREIGN KEY (`parent_id`) REFERENCES `categories` (`category_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `comment_reports`
--
ALTER TABLE `comment_reports`
  ADD CONSTRAINT `fk_reports_reporter` FOREIGN KEY (`reporter_id`) REFERENCES `users` (`account_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_reports_reviewer` FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`account_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `community_posts`
--
ALTER TABLE `community_posts`
  ADD CONSTRAINT `fk_community_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`game_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_community_media` FOREIGN KEY (`media_id`) REFERENCES `media` (`media_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_community_user` FOREIGN KEY (`account_id`) REFERENCES `users` (`account_id`) ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `community_post_comments`
--
ALTER TABLE `community_post_comments`
  ADD CONSTRAINT `fk_cpc_parent` FOREIGN KEY (`parent_comment_id`) REFERENCES `community_post_comments` (`comment_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cpc_post` FOREIGN KEY (`post_id`) REFERENCES `community_posts` (`post_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cpc_user` FOREIGN KEY (`account_id`) REFERENCES `users` (`account_id`) ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `game_news`
--
ALTER TABLE `game_news`
  ADD CONSTRAINT `fk_game_news_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`game_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_game_news_news` FOREIGN KEY (`news_id`) REFERENCES `news` (`news_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `game_tags`
--
ALTER TABLE `game_tags`
  ADD CONSTRAINT `fk_game_tags_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`game_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `media`
--
ALTER TABLE `media`
  ADD CONSTRAINT `fk_media_uploader` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`account_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `fk_orders_user` FOREIGN KEY (`account_id`) REFERENCES `users` (`account_id`) ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `fk_order_items_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`game_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_order_items_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `fk_payments_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `post_reactions`
--
ALTER TABLE `post_reactions`
  ADD CONSTRAINT `fk_reactions_post` FOREIGN KEY (`post_id`) REFERENCES `community_posts` (`post_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_reactions_user` FOREIGN KEY (`account_id`) REFERENCES `users` (`account_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `product_categories`
--
ALTER TABLE `product_categories`
  ADD CONSTRAINT `fk_pc_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pc_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`game_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `product_news`
--
ALTER TABLE `product_news`
  ADD CONSTRAINT `fk_product_news_author` FOREIGN KEY (`author_id`) REFERENCES `users` (`account_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_product_news_category` FOREIGN KEY (`category_id`) REFERENCES `news_categories` (`category_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_product_news_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`game_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_product_news_media` FOREIGN KEY (`thumbnail_media_id`) REFERENCES `media` (`media_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `product_news_comments`
--
ALTER TABLE `product_news_comments`
  ADD CONSTRAINT `fk_pnc_article` FOREIGN KEY (`article_id`) REFERENCES `product_news` (`article_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pnc_moderator` FOREIGN KEY (`moderated_by`) REFERENCES `users` (`account_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pnc_parent` FOREIGN KEY (`parent_comment_id`) REFERENCES `product_news_comments` (`comment_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pnc_user` FOREIGN KEY (`account_id`) REFERENCES `users` (`account_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `qa_answers`
--
ALTER TABLE `qa_answers`
  ADD CONSTRAINT `fk_qa_answers_question` FOREIGN KEY (`question_id`) REFERENCES `qa_questions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `fk_reviews_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`game_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_reviews_user` FOREIGN KEY (`account_id`) REFERENCES `users` (`account_id`) ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `store_carts`
--
ALTER TABLE `store_carts`
  ADD CONSTRAINT `fk_store_carts_order` FOREIGN KEY (`converted_order_id`) REFERENCES `store_orders` (`order_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `store_cart_items`
--
ALTER TABLE `store_cart_items`
  ADD CONSTRAINT `fk_store_cart_items_cart` FOREIGN KEY (`cart_id`) REFERENCES `store_carts` (`cart_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_store_cart_items_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`game_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `store_orders`
--
ALTER TABLE `store_orders`
  ADD CONSTRAINT `fk_store_orders_account` FOREIGN KEY (`account_id`) REFERENCES `users` (`account_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `store_order_items`
--
ALTER TABLE `store_order_items`
  ADD CONSTRAINT `fk_store_order_items_order` FOREIGN KEY (`order_id`) REFERENCES `store_orders` (`order_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `fk_users_avatar` FOREIGN KEY (`avatar_media_id`) REFERENCES `media` (`media_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`role_id`) ON UPDATE CASCADE;

--
-- Các ràng buộc cho bảng `wishlist_items`
--
ALTER TABLE `wishlist_items`
  ADD CONSTRAINT `fk_wishlist_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`game_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_wishlist_user` FOREIGN KEY (`account_id`) REFERENCES `users` (`account_id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
