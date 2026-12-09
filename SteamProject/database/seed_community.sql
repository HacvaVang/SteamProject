-- Community hub demo content for the game_store database (MariaDB / XAMPP).
-- Replaces the posts and comments that used to be generated in news.js.
-- Import AFTER schema.sql, seed.sql and (on an existing database) migration_community.sql.
-- Safe to run more than once: rows use fixed ids and ON DUPLICATE KEY UPDATE.
SET NAMES utf8mb4;
USE game_store;

INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status) SELECT 101, role_id, 'gabe_fan', 'gabe_fan@steamproject.local', '!', 'gabe_fan', 'active' FROM roles WHERE role_key = 'user' ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status) SELECT 102, role_id, 'pixel_pete', 'pixel_pete@steamproject.local', '!', 'pixel_pete', 'active' FROM roles WHERE role_key = 'user' ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status) SELECT 103, role_id, 'modder99', 'modder99@steamproject.local', '!', 'modder99', 'active' FROM roles WHERE role_key = 'user' ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status) SELECT 104, role_id, 'saigon_gamer', 'saigon_gamer@steamproject.local', '!', 'saigon_gamer', 'active' FROM roles WHERE role_key = 'user' ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status) SELECT 105, role_id, 'indie_lover', 'indie_lover@steamproject.local', '!', 'indie_lover', 'active' FROM roles WHERE role_key = 'user' ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status) SELECT 106, role_id, 'padmaster', 'padmaster@steamproject.local', '!', 'padmaster', 'active' FROM roles WHERE role_key = 'user' ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status) SELECT 107, role_id, 'safe_user', 'safe_user@steamproject.local', '!', 'safe_user', 'active' FROM roles WHERE role_key = 'user' ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status) SELECT 108, role_id, 'unkindled1', 'unkindled1@steamproject.local', '!', 'unkindled1', 'active' FROM roles WHERE role_key = 'user' ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status) SELECT 109, role_id, 'Isaaa', 'isaaa@steamproject.local', '!', 'Isaaa', 'active' FROM roles WHERE role_key = 'user' ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);
INSERT INTO users (account_id, role_id, user_name, email, password_hash, display_name, status) SELECT 110, role_id, 'mazilla3', 'mazilla3@steamproject.local', '!', 'mazilla3', 'active' FROM roles WHERE role_key = 'user' ON DUPLICATE KEY UPDATE display_name = VALUES(display_name);

INSERT INTO community_posts (post_id, game_id, account_id, post_type, title, body, guide_category, sub_category, is_pinned, status, created_at, updated_at) VALUES
  (1001, 1, 106, 'Discussion', 'New to Counter-Strike 2? Ask your questions here', 'Welcome to the Counter-Strike 2 hub. Ask anything about getting started, controls or progression.

Be kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', 1, 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1002, 1, 110, 'Discussion', 'What do you enjoy most about Counter-Strike 2?', 'Tell us what keeps you coming back to Counter-Strike 2.

Favourite moments, features or small details all count.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1003, 1, 105, 'Discussion', 'What is the hardest challenge you have beaten?', 'Tell us how long it took and what finally worked.

Bonus points for the strangest strategy that still got the job done.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1004, 1, 101, 'Discussion', 'Looking for people to play Counter-Strike 2 with', 'Looking for friendly players to play with in the evenings.

Drop your region and playstyle below.', NULL, 'Looking for Group', 0, 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1005, 1, 102, 'Discussion', 'Performance and technical issues in Counter-Strike 2', 'Use this thread for crashes, stutter and other technical problems.

Please include your system and what you already tried.', NULL, 'Help & Troubleshooting', 0, 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1006, 1, 102, 'Discussion', 'Suggestions for future updates to Counter-Strike 2', 'What would you like to see added or changed in Counter-Strike 2?

Constructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', 0, 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1007, 1, 107, 'Screenshot', 'My favourite moment in Counter-Strike 2', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1008, 1, 104, 'Screenshot', 'Progress after a long weekend', 'Quick capture from my last session.', NULL, NULL, 0, 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1009, 1, 108, 'Screenshot', 'Found this by accident', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1010, 1, 104, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1011, 1, 106, 'Artwork', 'Fan art of Counter-Strike 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1012, 1, 108, 'Artwork', 'Pixel art tribute to Counter-Strike 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1013, 1, 109, 'Artwork', 'Concept sketch inspired by Counter-Strike 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1014, 1, 108, 'Video', 'Counter-Strike 2: first impressions', 'Unedited run with a short intro.', NULL, NULL, 0, 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1015, 1, 101, 'Video', 'Counter-Strike 2 challenge run, no commentary', 'Recorded over a few sessions.', NULL, NULL, 0, 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1016, 1, 106, 'Video', 'Counter-Strike 2 tips in five minutes', 'Quick overview for newcomers.', NULL, NULL, 0, 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1017, 1, 110, 'Guide', 'Co-op guide: playing Counter-Strike 2 together', 'How to team up and get the most out of Counter-Strike 2 with a partner or a squad.

Split up roles early and talk through objectives before you start.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Counter-Strike 2.', 'Co-op', NULL, 0, 'published', NOW() - INTERVAL 40 DAY, NOW() - INTERVAL 40 DAY),
  (1018, 1, 103, 'Guide', 'Multiplayer guide: playing Counter-Strike 2 online', 'How to communicate and coordinate when playing Counter-Strike 2 with others.

Agree on roles before you start and keep communication short and clear.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Counter-Strike 2.', 'Multiplayer', NULL, 0, 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1019, 1, 107, 'Guide', 'Gameplay basics: how Counter-Strike 2 really plays', 'A walkthrough of the core loop and systems in Counter-Strike 2.

Understanding the core loop early makes every later decision easier.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Counter-Strike 2.', 'Gameplay Basics', NULL, 0, 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1020, 1, 102, 'Guide', 'Best settings, config and mods for Counter-Strike 2', 'How to set up graphics, audio, controls and mods for Counter-Strike 2.

Start from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1021, 1, 106, 'Guide', 'Secrets and hidden content in Counter-Strike 2', 'Where to look for the things most players miss in Counter-Strike 2.

Check the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, 0, 'published', NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 33 DAY),
  (1022, 1, 103, 'Guide', 'Full walkthrough for Counter-Strike 2', 'A start-to-finish route through Counter-Strike 2 with notes on the tricky parts.

Follow the route once, then replay it your own way.', 'Walkthroughs', NULL, 0, 'published', NOW() - INTERVAL 42 DAY, NOW() - INTERVAL 42 DAY),
  (1023, 1, 106, 'Guide', 'Every game mode in Counter-Strike 2 explained', 'What each mode in Counter-Strike 2 offers and who it is best for.

Try each mode at least once before settling on a favourite.', 'Game Modes', NULL, 0, 'published', NOW() - INTERVAL 42 DAY, NOW() - INTERVAL 42 DAY),
  (1024, 1, 109, 'Guide', 'Achievement checklist for Counter-Strike 2', 'A checklist of achievements in Counter-Strike 2 with tips for the hard ones.

Work through the story-related ones first, then the long-term goals.', 'Achievements', NULL, 0, 'published', NOW() - INTERVAL 44 DAY, NOW() - INTERVAL 44 DAY),
  (1025, 1, 104, 'Guide', 'Character guide: who to play in Counter-Strike 2', 'Strengths, weaknesses and playstyles of the characters in Counter-Strike 2.

Pick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, 0, 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1026, 1, 103, 'Guide', 'Weapons guide for Counter-Strike 2', 'A comparison of the weapons in Counter-Strike 2 and when to use each.

Learn a few weapons well rather than swapping constantly.', 'Weapons', NULL, 0, 'published', NOW() - INTERVAL 45 DAY, NOW() - INTERVAL 45 DAY),
  (1027, 1, 105, 'Guide', 'Best Workshop content for Counter-Strike 2', 'A curated list of community Workshop items worth trying in Counter-Strike 2.

Check the ratings and recent comments before subscribing.', 'Workshop', NULL, 0, 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1028, 1, 109, 'Guide', 'Maps and levels guide for Counter-Strike 2', 'Routes, landmarks and key locations across the maps in Counter-Strike 2.

Learn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, 0, 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1029, 1, 103, 'Guide', 'Story and lore explained: Counter-Strike 2', 'The plot, world and background of Counter-Strike 2, with spoilers marked.

Read item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, 0, 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY),
  (1030, 1, 103, 'Guide', 'Class guide: choosing your role in Counter-Strike 2', 'How the classes in Counter-Strike 2 differ and which one fits your playstyle.

Pick a class for its role in the team, then tune it to taste.', 'Classes', NULL, 0, 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1031, 1, 110, 'Guide', 'Loot guide: where to find the best gear in Counter-Strike 2', 'Where the best rewards come from in Counter-Strike 2 and how to farm them efficiently.

Do not hoard everything, decide early what you actually need.', 'Loot', NULL, 0, 'published', NOW() - INTERVAL 51 DAY, NOW() - INTERVAL 51 DAY),
  (1032, 1, 109, 'Guide', 'Crafting guide for Counter-Strike 2', 'Recipes, materials and the crafting priorities in Counter-Strike 2.

Craft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, 0, 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1033, 1, 103, 'Guide', 'Trading guide for Counter-Strike 2', 'How trading and the economy work in Counter-Strike 2, and how to avoid bad deals.

Compare prices across several listings and never rush a trade.', 'Trading', NULL, 0, 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1034, 2, 106, 'Discussion', 'New to Dota 2? Ask your questions here', 'Welcome to the Dota 2 hub. Ask anything about getting started, controls or progression.

Be kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', 1, 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1035, 2, 101, 'Discussion', 'What do you enjoy most about Dota 2?', 'Tell us what keeps you coming back to Dota 2.

Favourite moments, features or small details all count.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1036, 2, 109, 'Discussion', 'What is your go-to strategy right now?', 'Curious what everyone is playing at the moment.

Share your approach and what you would change about it.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1037, 2, 106, 'Discussion', 'Looking for people to play Dota 2 with', 'Looking for friendly players to play with in the evenings.

Drop your region and playstyle below.', NULL, 'Looking for Group', 0, 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1038, 2, 102, 'Discussion', 'Performance and technical issues in Dota 2', 'Use this thread for crashes, stutter and other technical problems.

Please include your system and what you already tried.', NULL, 'Help & Troubleshooting', 0, 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1039, 2, 101, 'Discussion', 'Suggestions for future updates to Dota 2', 'What would you like to see added or changed in Dota 2?

Constructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', 0, 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1040, 2, 102, 'Screenshot', 'My favourite moment in Dota 2', 'Quick capture from my last session.', NULL, NULL, 0, 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1041, 2, 109, 'Screenshot', 'Progress after a long weekend', 'Quick capture from my last session.', NULL, NULL, 0, 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1042, 2, 107, 'Screenshot', 'Found this by accident', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1043, 2, 109, 'Screenshot', 'My settings and layout', 'Quick capture from my last session.', NULL, NULL, 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1044, 2, 109, 'Artwork', 'Fan art of Dota 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1045, 2, 110, 'Artwork', 'Pixel art tribute to Dota 2', 'Digital painting, about six hours.', NULL, NULL, 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1046, 2, 101, 'Artwork', 'Concept sketch inspired by Dota 2', 'Made over a couple of evenings.', NULL, NULL, 0, 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1047, 2, 103, 'Video', 'Dota 2: first impressions', 'Quick overview for newcomers.', NULL, NULL, 0, 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1048, 2, 108, 'Video', 'Dota 2 challenge run, no commentary', 'Unedited run with a short intro.', NULL, NULL, 0, 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1049, 2, 103, 'Video', 'Dota 2 tips in five minutes', 'Recorded over a few sessions.', NULL, NULL, 0, 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1050, 2, 106, 'Guide', 'Co-op guide: playing Dota 2 together', 'How to team up and get the most out of Dota 2 with a partner or a squad.

Split up roles early and talk through objectives before you start.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Dota 2.', 'Co-op', NULL, 0, 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY)
ON DUPLICATE KEY UPDATE title=VALUES(title), body=VALUES(body);
INSERT INTO community_posts (post_id, game_id, account_id, post_type, title, body, guide_category, sub_category, is_pinned, status, created_at, updated_at) VALUES
  (1051, 2, 109, 'Guide', 'Multiplayer guide: playing Dota 2 online', 'How to communicate and coordinate when playing Dota 2 with others.

Agree on roles before you start and keep communication short and clear.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Dota 2.', 'Multiplayer', NULL, 0, 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1052, 2, 107, 'Guide', 'Gameplay basics: how Dota 2 really plays', 'A walkthrough of the core loop and systems in Dota 2.

Understanding the core loop early makes every later decision easier.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Dota 2.', 'Gameplay Basics', NULL, 0, 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1053, 2, 105, 'Guide', 'Best settings, config and mods for Dota 2', 'How to set up graphics, audio, controls and mods for Dota 2.

Start from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, 0, 'published', NOW() - INTERVAL 60 DAY, NOW() - INTERVAL 60 DAY),
  (1054, 2, 101, 'Guide', 'Secrets and hidden content in Dota 2', 'Where to look for the things most players miss in Dota 2.

Check the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, 0, 'published', NOW() - INTERVAL 50 DAY, NOW() - INTERVAL 50 DAY),
  (1055, 2, 102, 'Guide', 'Full walkthrough for Dota 2', 'A start-to-finish route through Dota 2 with notes on the tricky parts.

Follow the route once, then replay it your own way.', 'Walkthroughs', NULL, 0, 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1056, 2, 106, 'Guide', 'Every game mode in Dota 2 explained', 'What each mode in Dota 2 offers and who it is best for.

Try each mode at least once before settling on a favourite.', 'Game Modes', NULL, 0, 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1057, 2, 102, 'Guide', 'Achievement checklist for Dota 2', 'A checklist of achievements in Dota 2 with tips for the hard ones.

Work through the story-related ones first, then the long-term goals.', 'Achievements', NULL, 0, 'published', NOW() - INTERVAL 34 DAY, NOW() - INTERVAL 34 DAY),
  (1058, 2, 105, 'Guide', 'Character guide: who to play in Dota 2', 'Strengths, weaknesses and playstyles of the characters in Dota 2.

Pick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, 0, 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1059, 2, 109, 'Guide', 'Weapons guide for Dota 2', 'A comparison of the weapons in Dota 2 and when to use each.

Learn a few weapons well rather than swapping constantly.', 'Weapons', NULL, 0, 'published', NOW() - INTERVAL 35 DAY, NOW() - INTERVAL 35 DAY),
  (1060, 2, 108, 'Guide', 'Best Workshop content for Dota 2', 'A curated list of community Workshop items worth trying in Dota 2.

Check the ratings and recent comments before subscribing.', 'Workshop', NULL, 0, 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1061, 2, 110, 'Guide', 'Maps and levels guide for Dota 2', 'Routes, landmarks and key locations across the maps in Dota 2.

Learn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, 0, 'published', NOW() - INTERVAL 56 DAY, NOW() - INTERVAL 56 DAY),
  (1062, 2, 106, 'Guide', 'Story and lore explained: Dota 2', 'The plot, world and background of Dota 2, with spoilers marked.

Read item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, 0, 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1063, 2, 103, 'Guide', 'Class guide: choosing your role in Dota 2', 'How the classes in Dota 2 differ and which one fits your playstyle.

Pick a class for its role in the team, then tune it to taste.', 'Classes', NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1064, 2, 106, 'Guide', 'Loot guide: where to find the best gear in Dota 2', 'Where the best rewards come from in Dota 2 and how to farm them efficiently.

Do not hoard everything, decide early what you actually need.', 'Loot', NULL, 0, 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1065, 2, 108, 'Guide', 'Crafting guide for Dota 2', 'Recipes, materials and the crafting priorities in Dota 2.

Craft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, 0, 'published', NOW() - INTERVAL 46 DAY, NOW() - INTERVAL 46 DAY),
  (1066, 2, 110, 'Guide', 'Trading guide for Dota 2', 'How trading and the economy work in Dota 2, and how to avoid bad deals.

Compare prices across several listings and never rush a trade.', 'Trading', NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1067, 3, 104, 'Discussion', 'New to ELDEN RING? Ask your questions here', 'Welcome to the ELDEN RING hub. Ask anything about getting started, controls or progression.

Be kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', 1, 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1068, 3, 104, 'Discussion', 'What do you enjoy most about ELDEN RING?', 'Tell us what keeps you coming back to ELDEN RING.

Favourite moments, features or small details all count.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1069, 3, 103, 'Discussion', 'Which build are you running right now?', 'Curious what everyone is playing at the moment.

Share your build and what you would change about it.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1070, 3, 101, 'Discussion', 'Looking for people to play ELDEN RING with', 'Looking for friendly players to play with in the evenings.

Drop your region and playstyle below.', NULL, 'Looking for Group', 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1071, 3, 109, 'Discussion', 'Performance and technical issues in ELDEN RING', 'Use this thread for crashes, stutter and other technical problems.

Please include your system and what you already tried.', NULL, 'Help & Troubleshooting', 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1072, 3, 109, 'Discussion', 'Suggestions for future updates to ELDEN RING', 'What would you like to see added or changed in ELDEN RING?

Constructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', 0, 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1073, 3, 107, 'Screenshot', 'My favourite moment in ELDEN RING', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1074, 3, 101, 'Screenshot', 'Progress after a long weekend', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1075, 3, 103, 'Screenshot', 'Found this by accident', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1076, 3, 101, 'Screenshot', 'My settings and layout', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1077, 3, 105, 'Artwork', 'Fan art of ELDEN RING', 'Digital painting, about six hours.', NULL, NULL, 0, 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1078, 3, 103, 'Artwork', 'Pixel art tribute to ELDEN RING', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1079, 3, 109, 'Artwork', 'Concept sketch inspired by ELDEN RING', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1080, 3, 109, 'Video', 'ELDEN RING: first impressions', 'Unedited run with a short intro.', NULL, NULL, 0, 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1081, 3, 109, 'Video', 'ELDEN RING challenge run, no commentary', 'Recorded over a few sessions.', NULL, NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1082, 3, 101, 'Video', 'ELDEN RING tips in five minutes', 'Unedited run with a short intro.', NULL, NULL, 0, 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1083, 3, 110, 'Guide', 'Co-op guide: playing ELDEN RING together', 'How to team up and get the most out of ELDEN RING with a partner or a squad.

Split up roles early and talk through objectives before you start.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in ELDEN RING.', 'Co-op', NULL, 0, 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1084, 3, 102, 'Guide', 'Multiplayer guide: playing ELDEN RING online', 'How to communicate and coordinate when playing ELDEN RING with others.

Agree on roles before you start and keep communication short and clear.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in ELDEN RING.', 'Multiplayer', NULL, 0, 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1085, 3, 109, 'Guide', 'Gameplay basics: how ELDEN RING really plays', 'A walkthrough of the core loop and systems in ELDEN RING.

Understanding the core loop early makes every later decision easier.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in ELDEN RING.', 'Gameplay Basics', NULL, 0, 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1086, 3, 104, 'Guide', 'Best settings, config and mods for ELDEN RING', 'How to set up graphics, audio, controls and mods for ELDEN RING.

Start from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, 0, 'published', NOW() - INTERVAL 59 DAY, NOW() - INTERVAL 59 DAY),
  (1087, 3, 110, 'Guide', 'Secrets and hidden content in ELDEN RING', 'Where to look for the things most players miss in ELDEN RING.

Check the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, 0, 'published', NOW() - INTERVAL 48 DAY, NOW() - INTERVAL 48 DAY),
  (1088, 3, 107, 'Guide', 'Full walkthrough for ELDEN RING', 'A start-to-finish route through ELDEN RING with notes on the tricky parts.

Follow the route once, then replay it your own way.', 'Walkthroughs', NULL, 0, 'published', NOW() - INTERVAL 44 DAY, NOW() - INTERVAL 44 DAY),
  (1089, 3, 105, 'Guide', 'Every game mode in ELDEN RING explained', 'What each mode in ELDEN RING offers and who it is best for.

Try each mode at least once before settling on a favourite.', 'Game Modes', NULL, 0, 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1090, 3, 106, 'Guide', 'Achievement checklist for ELDEN RING', 'A checklist of achievements in ELDEN RING with tips for the hard ones.

Work through the story-related ones first, then the long-term goals.', 'Achievements', NULL, 0, 'published', NOW() - INTERVAL 56 DAY, NOW() - INTERVAL 56 DAY),
  (1091, 3, 110, 'Guide', 'Character guide: who to play in ELDEN RING', 'Strengths, weaknesses and playstyles of the characters in ELDEN RING.

Pick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, 0, 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1092, 3, 109, 'Guide', 'Weapons guide for ELDEN RING', 'A comparison of the weapons in ELDEN RING and when to use each.

Learn a few weapons well rather than swapping constantly.', 'Weapons', NULL, 0, 'published', NOW() - INTERVAL 47 DAY, NOW() - INTERVAL 47 DAY),
  (1093, 3, 109, 'Guide', 'Best Workshop content for ELDEN RING', 'A curated list of community Workshop items worth trying in ELDEN RING.

Check the ratings and recent comments before subscribing.', 'Workshop', NULL, 0, 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1094, 3, 110, 'Guide', 'Maps and levels guide for ELDEN RING', 'Routes, landmarks and key locations across the maps in ELDEN RING.

Learn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, 0, 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1095, 3, 102, 'Guide', 'Story and lore explained: ELDEN RING', 'The plot, world and background of ELDEN RING, with spoilers marked.

Read item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, 0, 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1096, 3, 102, 'Guide', 'Class guide: choosing your role in ELDEN RING', 'How the classes in ELDEN RING differ and which one fits your playstyle.

Pick a class for its role in the team, then tune it to taste.', 'Classes', NULL, 0, 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1097, 3, 109, 'Guide', 'Loot guide: where to find the best gear in ELDEN RING', 'Where the best rewards come from in ELDEN RING and how to farm them efficiently.

Do not hoard everything, decide early what you actually need.', 'Loot', NULL, 0, 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1098, 3, 102, 'Guide', 'Crafting guide for ELDEN RING', 'Recipes, materials and the crafting priorities in ELDEN RING.

Craft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, 0, 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1099, 3, 105, 'Guide', 'Trading guide for ELDEN RING', 'How trading and the economy work in ELDEN RING, and how to avoid bad deals.

Compare prices across several listings and never rush a trade.', 'Trading', NULL, 0, 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1100, 4, 110, 'Discussion', 'New to Stardew Valley? Ask your questions here', 'Welcome to the Stardew Valley hub. Ask anything about getting started, controls or progression.

Be kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', 1, 'published', NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 33 DAY)
ON DUPLICATE KEY UPDATE title=VALUES(title), body=VALUES(body);
INSERT INTO community_posts (post_id, game_id, account_id, post_type, title, body, guide_category, sub_category, is_pinned, status, created_at, updated_at) VALUES
  (1101, 4, 108, 'Discussion', 'What do you enjoy most about Stardew Valley?', 'Tell us what keeps you coming back to Stardew Valley.

Favourite moments, features or small details all count.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1102, 4, 103, 'Discussion', 'Show us your setup and daily routine', 'Post your layout, your schedule and what you are working on right now.

Always happy to steal good ideas.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1103, 4, 108, 'Discussion', 'Looking for people to play Stardew Valley with', 'Looking for friendly players to play with in the evenings.

Drop your region and playstyle below.', NULL, 'Looking for Group', 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1104, 4, 105, 'Discussion', 'Performance and technical issues in Stardew Valley', 'Use this thread for crashes, stutter and other technical problems.

Please include your system and what you already tried.', NULL, 'Help & Troubleshooting', 0, 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1105, 4, 108, 'Discussion', 'Suggestions for future updates to Stardew Valley', 'What would you like to see added or changed in Stardew Valley?

Constructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', 0, 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1106, 4, 104, 'Screenshot', 'My favourite moment in Stardew Valley', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1107, 4, 103, 'Screenshot', 'Progress after a long weekend', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1108, 4, 105, 'Screenshot', 'Found this by accident', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1109, 4, 103, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1110, 4, 107, 'Artwork', 'Fan art of Stardew Valley', 'Made over a couple of evenings.', NULL, NULL, 0, 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1111, 4, 107, 'Artwork', 'Pixel art tribute to Stardew Valley', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1112, 4, 110, 'Artwork', 'Concept sketch inspired by Stardew Valley', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1113, 4, 103, 'Video', 'Stardew Valley: first impressions', 'Quick overview for newcomers.', NULL, NULL, 0, 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1114, 4, 105, 'Video', 'Stardew Valley challenge run, no commentary', 'Unedited run with a short intro.', NULL, NULL, 0, 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1115, 4, 102, 'Video', 'Stardew Valley tips in five minutes', 'Quick overview for newcomers.', NULL, NULL, 0, 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1116, 4, 107, 'Guide', 'Co-op guide: playing Stardew Valley together', 'How to team up and get the most out of Stardew Valley with a partner or a squad.

Split up roles early and talk through objectives before you start.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Stardew Valley.', 'Co-op', NULL, 0, 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1117, 4, 110, 'Guide', 'Multiplayer guide: playing Stardew Valley online', 'How to communicate and coordinate when playing Stardew Valley with others.

Agree on roles before you start and keep communication short and clear.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Stardew Valley.', 'Multiplayer', NULL, 0, 'published', NOW() - INTERVAL 50 DAY, NOW() - INTERVAL 50 DAY),
  (1118, 4, 105, 'Guide', 'Gameplay basics: how Stardew Valley really plays', 'A walkthrough of the core loop and systems in Stardew Valley.

Understanding the core loop early makes every later decision easier.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Stardew Valley.', 'Gameplay Basics', NULL, 0, 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1119, 4, 107, 'Guide', 'Best settings, config and mods for Stardew Valley', 'How to set up graphics, audio, controls and mods for Stardew Valley.

Start from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, 0, 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1120, 4, 107, 'Guide', 'Secrets and hidden content in Stardew Valley', 'Where to look for the things most players miss in Stardew Valley.

Check the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, 0, 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1121, 4, 110, 'Guide', 'Full walkthrough for Stardew Valley', 'A start-to-finish route through Stardew Valley with notes on the tricky parts.

Follow the route once, then replay it your own way.', 'Walkthroughs', NULL, 0, 'published', NOW() - INTERVAL 50 DAY, NOW() - INTERVAL 50 DAY),
  (1122, 4, 110, 'Guide', 'Every game mode in Stardew Valley explained', 'What each mode in Stardew Valley offers and who it is best for.

Try each mode at least once before settling on a favourite.', 'Game Modes', NULL, 0, 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1123, 4, 101, 'Guide', 'Achievement checklist for Stardew Valley', 'A checklist of achievements in Stardew Valley with tips for the hard ones.

Work through the story-related ones first, then the long-term goals.', 'Achievements', NULL, 0, 'published', NOW() - INTERVAL 34 DAY, NOW() - INTERVAL 34 DAY),
  (1124, 4, 110, 'Guide', 'Character guide: who to play in Stardew Valley', 'Strengths, weaknesses and playstyles of the characters in Stardew Valley.

Pick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, 0, 'published', NOW() - INTERVAL 45 DAY, NOW() - INTERVAL 45 DAY),
  (1125, 4, 104, 'Guide', 'Weapons guide for Stardew Valley', 'A comparison of the weapons in Stardew Valley and when to use each.

Learn a few weapons well rather than swapping constantly.', 'Weapons', NULL, 0, 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1126, 4, 103, 'Guide', 'Best Workshop content for Stardew Valley', 'A curated list of community Workshop items worth trying in Stardew Valley.

Check the ratings and recent comments before subscribing.', 'Workshop', NULL, 0, 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1127, 4, 108, 'Guide', 'Maps and levels guide for Stardew Valley', 'Routes, landmarks and key locations across the maps in Stardew Valley.

Learn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, 0, 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1128, 4, 107, 'Guide', 'Story and lore explained: Stardew Valley', 'The plot, world and background of Stardew Valley, with spoilers marked.

Read item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, 0, 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1129, 4, 102, 'Guide', 'Class guide: choosing your role in Stardew Valley', 'How the classes in Stardew Valley differ and which one fits your playstyle.

Pick a class for its role in the team, then tune it to taste.', 'Classes', NULL, 0, 'published', NOW() - INTERVAL 44 DAY, NOW() - INTERVAL 44 DAY),
  (1130, 4, 103, 'Guide', 'Loot guide: where to find the best gear in Stardew Valley', 'Where the best rewards come from in Stardew Valley and how to farm them efficiently.

Do not hoard everything, decide early what you actually need.', 'Loot', NULL, 0, 'published', NOW() - INTERVAL 41 DAY, NOW() - INTERVAL 41 DAY),
  (1131, 4, 106, 'Guide', 'Crafting guide for Stardew Valley', 'Recipes, materials and the crafting priorities in Stardew Valley.

Craft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, 0, 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1132, 4, 102, 'Guide', 'Trading guide for Stardew Valley', 'How trading and the economy work in Stardew Valley, and how to avoid bad deals.

Compare prices across several listings and never rush a trade.', 'Trading', NULL, 0, 'published', NOW() - INTERVAL 57 DAY, NOW() - INTERVAL 57 DAY),
  (1133, 5, 102, 'Discussion', 'New to Cyberpunk 2077? Ask your questions here', 'Welcome to the Cyberpunk 2077 hub. Ask anything about getting started, controls or progression.

Be kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', 1, 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1134, 5, 103, 'Discussion', 'What do you enjoy most about Cyberpunk 2077?', 'Tell us what keeps you coming back to Cyberpunk 2077.

Favourite moments, features or small details all count.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1135, 5, 110, 'Discussion', 'Which build are you running right now?', 'Curious what everyone is playing at the moment.

Share your build and what you would change about it.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1136, 5, 110, 'Discussion', 'Looking for people to play Cyberpunk 2077 with', 'Looking for friendly players to play with in the evenings.

Drop your region and playstyle below.', NULL, 'Looking for Group', 0, 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1137, 5, 110, 'Discussion', 'Performance and technical issues in Cyberpunk 2077', 'Use this thread for crashes, stutter and other technical problems.

Please include your system and what you already tried.', NULL, 'Help & Troubleshooting', 0, 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1138, 5, 101, 'Discussion', 'Suggestions for future updates to Cyberpunk 2077', 'What would you like to see added or changed in Cyberpunk 2077?

Constructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', 0, 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1139, 5, 102, 'Screenshot', 'My favourite moment in Cyberpunk 2077', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1140, 5, 107, 'Screenshot', 'Progress after a long weekend', 'Quick capture from my last session.', NULL, NULL, 0, 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1141, 5, 108, 'Screenshot', 'Found this by accident', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1142, 5, 108, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1143, 5, 105, 'Artwork', 'Fan art of Cyberpunk 2077', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1144, 5, 102, 'Artwork', 'Pixel art tribute to Cyberpunk 2077', 'Made over a couple of evenings.', NULL, NULL, 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1145, 5, 110, 'Artwork', 'Concept sketch inspired by Cyberpunk 2077', 'Digital painting, about six hours.', NULL, NULL, 0, 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1146, 5, 102, 'Video', 'Cyberpunk 2077: first impressions', 'Quick overview for newcomers.', NULL, NULL, 0, 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1147, 5, 107, 'Video', 'Cyberpunk 2077 challenge run, no commentary', 'Quick overview for newcomers.', NULL, NULL, 0, 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1148, 5, 109, 'Video', 'Cyberpunk 2077 tips in five minutes', 'Recorded over a few sessions.', NULL, NULL, 0, 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1149, 5, 105, 'Guide', 'Co-op guide: playing Cyberpunk 2077 together', 'How to team up and get the most out of Cyberpunk 2077 with a partner or a squad.

Split up roles early and talk through objectives before you start.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Cyberpunk 2077.', 'Co-op', NULL, 0, 'published', NOW() - INTERVAL 51 DAY, NOW() - INTERVAL 51 DAY),
  (1150, 5, 103, 'Guide', 'Multiplayer guide: playing Cyberpunk 2077 online', 'How to communicate and coordinate when playing Cyberpunk 2077 with others.

Agree on roles before you start and keep communication short and clear.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Cyberpunk 2077.', 'Multiplayer', NULL, 0, 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY)
ON DUPLICATE KEY UPDATE title=VALUES(title), body=VALUES(body);
INSERT INTO community_posts (post_id, game_id, account_id, post_type, title, body, guide_category, sub_category, is_pinned, status, created_at, updated_at) VALUES
  (1151, 5, 102, 'Guide', 'Gameplay basics: how Cyberpunk 2077 really plays', 'A walkthrough of the core loop and systems in Cyberpunk 2077.

Understanding the core loop early makes every later decision easier.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Cyberpunk 2077.', 'Gameplay Basics', NULL, 0, 'published', NOW() - INTERVAL 52 DAY, NOW() - INTERVAL 52 DAY),
  (1152, 5, 108, 'Guide', 'Best settings, config and mods for Cyberpunk 2077', 'How to set up graphics, audio, controls and mods for Cyberpunk 2077.

Start from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, 0, 'published', NOW() - INTERVAL 50 DAY, NOW() - INTERVAL 50 DAY),
  (1153, 5, 106, 'Guide', 'Secrets and hidden content in Cyberpunk 2077', 'Where to look for the things most players miss in Cyberpunk 2077.

Check the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, 0, 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1154, 5, 105, 'Guide', 'Full walkthrough for Cyberpunk 2077', 'A start-to-finish route through Cyberpunk 2077 with notes on the tricky parts.

Follow the route once, then replay it your own way.', 'Walkthroughs', NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1155, 5, 109, 'Guide', 'Every game mode in Cyberpunk 2077 explained', 'What each mode in Cyberpunk 2077 offers and who it is best for.

Try each mode at least once before settling on a favourite.', 'Game Modes', NULL, 0, 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1156, 5, 102, 'Guide', 'Achievement checklist for Cyberpunk 2077', 'A checklist of achievements in Cyberpunk 2077 with tips for the hard ones.

Work through the story-related ones first, then the long-term goals.', 'Achievements', NULL, 0, 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1157, 5, 110, 'Guide', 'Character guide: who to play in Cyberpunk 2077', 'Strengths, weaknesses and playstyles of the characters in Cyberpunk 2077.

Pick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, 0, 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1158, 5, 109, 'Guide', 'Weapons guide for Cyberpunk 2077', 'A comparison of the weapons in Cyberpunk 2077 and when to use each.

Learn a few weapons well rather than swapping constantly.', 'Weapons', NULL, 0, 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1159, 5, 106, 'Guide', 'Best Workshop content for Cyberpunk 2077', 'A curated list of community Workshop items worth trying in Cyberpunk 2077.

Check the ratings and recent comments before subscribing.', 'Workshop', NULL, 0, 'published', NOW() - INTERVAL 38 DAY, NOW() - INTERVAL 38 DAY),
  (1160, 5, 105, 'Guide', 'Maps and levels guide for Cyberpunk 2077', 'Routes, landmarks and key locations across the maps in Cyberpunk 2077.

Learn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, 0, 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1161, 5, 102, 'Guide', 'Story and lore explained: Cyberpunk 2077', 'The plot, world and background of Cyberpunk 2077, with spoilers marked.

Read item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, 0, 'published', NOW() - INTERVAL 59 DAY, NOW() - INTERVAL 59 DAY),
  (1162, 5, 107, 'Guide', 'Class guide: choosing your role in Cyberpunk 2077', 'How the classes in Cyberpunk 2077 differ and which one fits your playstyle.

Pick a class for its role in the team, then tune it to taste.', 'Classes', NULL, 0, 'published', NOW() - INTERVAL 46 DAY, NOW() - INTERVAL 46 DAY),
  (1163, 5, 106, 'Guide', 'Loot guide: where to find the best gear in Cyberpunk 2077', 'Where the best rewards come from in Cyberpunk 2077 and how to farm them efficiently.

Do not hoard everything, decide early what you actually need.', 'Loot', NULL, 0, 'published', NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 33 DAY),
  (1164, 5, 107, 'Guide', 'Crafting guide for Cyberpunk 2077', 'Recipes, materials and the crafting priorities in Cyberpunk 2077.

Craft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, 0, 'published', NOW() - INTERVAL 51 DAY, NOW() - INTERVAL 51 DAY),
  (1165, 5, 104, 'Guide', 'Trading guide for Cyberpunk 2077', 'How trading and the economy work in Cyberpunk 2077, and how to avoid bad deals.

Compare prices across several listings and never rush a trade.', 'Trading', NULL, 0, 'published', NOW() - INTERVAL 59 DAY, NOW() - INTERVAL 59 DAY),
  (1166, 6, 104, 'Discussion', 'New to Slay the Spire 2? Ask your questions here', 'Welcome to the Slay the Spire 2 hub. Ask anything about getting started, controls or progression.

Be kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', 1, 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1167, 6, 110, 'Discussion', 'What do you enjoy most about Slay the Spire 2?', 'Tell us what keeps you coming back to Slay the Spire 2.

Favourite moments, features or small details all count.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1168, 6, 109, 'Discussion', 'What is your go-to strategy right now?', 'Curious what everyone is playing at the moment.

Share your approach and what you would change about it.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1169, 6, 101, 'Discussion', 'Looking for people to play Slay the Spire 2 with', 'Looking for friendly players to play with in the evenings.

Drop your region and playstyle below.', NULL, 'Looking for Group', 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1170, 6, 104, 'Discussion', 'Performance and technical issues in Slay the Spire 2', 'Use this thread for crashes, stutter and other technical problems.

Please include your system and what you already tried.', NULL, 'Help & Troubleshooting', 0, 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1171, 6, 108, 'Discussion', 'Suggestions for future updates to Slay the Spire 2', 'What would you like to see added or changed in Slay the Spire 2?

Constructive ideas only please, and upvote the ones you agree with.', NULL, 'Early Access Feedback', 0, 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1172, 6, 103, 'Screenshot', 'My favourite moment in Slay the Spire 2', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1173, 6, 107, 'Screenshot', 'Progress after a long weekend', 'Quick capture from my last session.', NULL, NULL, 0, 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1174, 6, 109, 'Screenshot', 'Found this by accident', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1175, 6, 105, 'Screenshot', 'My settings and layout', 'Quick capture from my last session.', NULL, NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1176, 6, 104, 'Artwork', 'Fan art of Slay the Spire 2', 'Made over a couple of evenings.', NULL, NULL, 0, 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1177, 6, 105, 'Artwork', 'Pixel art tribute to Slay the Spire 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1178, 6, 105, 'Artwork', 'Concept sketch inspired by Slay the Spire 2', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1179, 6, 105, 'Video', 'Slay the Spire 2: first impressions', 'Recorded over a few sessions.', NULL, NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1180, 6, 109, 'Video', 'Slay the Spire 2 challenge run, no commentary', 'Quick overview for newcomers.', NULL, NULL, 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1181, 6, 104, 'Video', 'Slay the Spire 2 tips in five minutes', 'Quick overview for newcomers.', NULL, NULL, 0, 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1182, 6, 108, 'Guide', 'Co-op guide: playing Slay the Spire 2 together', 'How to team up and get the most out of Slay the Spire 2 with a partner or a squad.

Split up roles early and talk through objectives before you start.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Slay the Spire 2.', 'Co-op', NULL, 0, 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1183, 6, 105, 'Guide', 'Multiplayer guide: playing Slay the Spire 2 online', 'How to communicate and coordinate when playing Slay the Spire 2 with others.

Agree on roles before you start and keep communication short and clear.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Slay the Spire 2.', 'Multiplayer', NULL, 0, 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1184, 6, 101, 'Guide', 'Gameplay basics: how Slay the Spire 2 really plays', 'A walkthrough of the core loop and systems in Slay the Spire 2.

Understanding the core loop early makes every later decision easier.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Slay the Spire 2.', 'Gameplay Basics', NULL, 0, 'published', NOW() - INTERVAL 38 DAY, NOW() - INTERVAL 38 DAY),
  (1185, 6, 101, 'Guide', 'Best settings, config and mods for Slay the Spire 2', 'How to set up graphics, audio, controls and mods for Slay the Spire 2.

Start from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1186, 6, 106, 'Guide', 'Secrets and hidden content in Slay the Spire 2', 'Where to look for the things most players miss in Slay the Spire 2.

Check the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, 0, 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1187, 6, 101, 'Guide', 'Full walkthrough for Slay the Spire 2', 'A start-to-finish route through Slay the Spire 2 with notes on the tricky parts.

Follow the route once, then replay it your own way.', 'Walkthroughs', NULL, 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1188, 6, 108, 'Guide', 'Every game mode in Slay the Spire 2 explained', 'What each mode in Slay the Spire 2 offers and who it is best for.

Try each mode at least once before settling on a favourite.', 'Game Modes', NULL, 0, 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1189, 6, 101, 'Guide', 'Achievement checklist for Slay the Spire 2', 'A checklist of achievements in Slay the Spire 2 with tips for the hard ones.

Work through the story-related ones first, then the long-term goals.', 'Achievements', NULL, 0, 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1190, 6, 107, 'Guide', 'Character guide: who to play in Slay the Spire 2', 'Strengths, weaknesses and playstyles of the characters in Slay the Spire 2.

Pick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, 0, 'published', NOW() - INTERVAL 48 DAY, NOW() - INTERVAL 48 DAY),
  (1191, 6, 102, 'Guide', 'Weapons guide for Slay the Spire 2', 'A comparison of the weapons in Slay the Spire 2 and when to use each.

Learn a few weapons well rather than swapping constantly.', 'Weapons', NULL, 0, 'published', NOW() - INTERVAL 60 DAY, NOW() - INTERVAL 60 DAY),
  (1192, 6, 101, 'Guide', 'Best Workshop content for Slay the Spire 2', 'A curated list of community Workshop items worth trying in Slay the Spire 2.

Check the ratings and recent comments before subscribing.', 'Workshop', NULL, 0, 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1193, 6, 105, 'Guide', 'Maps and levels guide for Slay the Spire 2', 'Routes, landmarks and key locations across the maps in Slay the Spire 2.

Learn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1194, 6, 104, 'Guide', 'Story and lore explained: Slay the Spire 2', 'The plot, world and background of Slay the Spire 2, with spoilers marked.

Read item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, 0, 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1195, 6, 105, 'Guide', 'Class guide: choosing your role in Slay the Spire 2', 'How the classes in Slay the Spire 2 differ and which one fits your playstyle.

Pick a class for its role in the team, then tune it to taste.', 'Classes', NULL, 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1196, 6, 102, 'Guide', 'Loot guide: where to find the best gear in Slay the Spire 2', 'Where the best rewards come from in Slay the Spire 2 and how to farm them efficiently.

Do not hoard everything, decide early what you actually need.', 'Loot', NULL, 0, 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1197, 6, 103, 'Guide', 'Crafting guide for Slay the Spire 2', 'Recipes, materials and the crafting priorities in Slay the Spire 2.

Craft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, 0, 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1198, 6, 106, 'Guide', 'Trading guide for Slay the Spire 2', 'How trading and the economy work in Slay the Spire 2, and how to avoid bad deals.

Compare prices across several listings and never rush a trade.', 'Trading', NULL, 0, 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1199, 7, 104, 'Discussion', 'New to Rain World? Ask your questions here', 'Welcome to the Rain World hub. Ask anything about getting started, controls or progression.

Be kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', 1, 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1200, 7, 110, 'Discussion', 'What do you enjoy most about Rain World?', 'Tell us what keeps you coming back to Rain World.

Favourite moments, features or small details all count.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY)
ON DUPLICATE KEY UPDATE title=VALUES(title), body=VALUES(body);
INSERT INTO community_posts (post_id, game_id, account_id, post_type, title, body, guide_category, sub_category, is_pinned, status, created_at, updated_at) VALUES
  (1201, 7, 107, 'Discussion', 'What is the hardest challenge you have beaten?', 'Tell us how long it took and what finally worked.

Bonus points for the strangest strategy that still got the job done.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1202, 7, 107, 'Discussion', 'Looking for people to play Rain World with', 'Looking for friendly players to play with in the evenings.

Drop your region and playstyle below.', NULL, 'Looking for Group', 0, 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1203, 7, 103, 'Discussion', 'Performance and technical issues in Rain World', 'Use this thread for crashes, stutter and other technical problems.

Please include your system and what you already tried.', NULL, 'Help & Troubleshooting', 0, 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1204, 7, 110, 'Discussion', 'Suggestions for future updates to Rain World', 'What would you like to see added or changed in Rain World?

Constructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1205, 7, 103, 'Screenshot', 'My favourite moment in Rain World', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1206, 7, 109, 'Screenshot', 'Progress after a long weekend', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1207, 7, 106, 'Screenshot', 'Found this by accident', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1208, 7, 102, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1209, 7, 102, 'Artwork', 'Fan art of Rain World', 'Made over a couple of evenings.', NULL, NULL, 0, 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1210, 7, 110, 'Artwork', 'Pixel art tribute to Rain World', 'Made over a couple of evenings.', NULL, NULL, 0, 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1211, 7, 101, 'Artwork', 'Concept sketch inspired by Rain World', 'Digital painting, about six hours.', NULL, NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1212, 7, 101, 'Video', 'Rain World: first impressions', 'Recorded over a few sessions.', NULL, NULL, 0, 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1213, 7, 104, 'Video', 'Rain World challenge run, no commentary', 'Recorded over a few sessions.', NULL, NULL, 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1214, 7, 106, 'Video', 'Rain World tips in five minutes', 'Unedited run with a short intro.', NULL, NULL, 0, 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1215, 7, 104, 'Guide', 'Co-op guide: playing Rain World together', 'How to team up and get the most out of Rain World with a partner or a squad.

Split up roles early and talk through objectives before you start.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Rain World.', 'Co-op', NULL, 0, 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1216, 7, 108, 'Guide', 'Multiplayer guide: playing Rain World online', 'How to communicate and coordinate when playing Rain World with others.

Agree on roles before you start and keep communication short and clear.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Rain World.', 'Multiplayer', NULL, 0, 'published', NOW() - INTERVAL 59 DAY, NOW() - INTERVAL 59 DAY),
  (1217, 7, 108, 'Guide', 'Gameplay basics: how Rain World really plays', 'A walkthrough of the core loop and systems in Rain World.

Understanding the core loop early makes every later decision easier.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Rain World.', 'Gameplay Basics', NULL, 0, 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1218, 7, 102, 'Guide', 'Best settings, config and mods for Rain World', 'How to set up graphics, audio, controls and mods for Rain World.

Start from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, 0, 'published', NOW() - INTERVAL 44 DAY, NOW() - INTERVAL 44 DAY),
  (1219, 7, 106, 'Guide', 'Secrets and hidden content in Rain World', 'Where to look for the things most players miss in Rain World.

Check the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, 0, 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1220, 7, 106, 'Guide', 'Full walkthrough for Rain World', 'A start-to-finish route through Rain World with notes on the tricky parts.

Follow the route once, then replay it your own way.', 'Walkthroughs', NULL, 0, 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1221, 7, 102, 'Guide', 'Every game mode in Rain World explained', 'What each mode in Rain World offers and who it is best for.

Try each mode at least once before settling on a favourite.', 'Game Modes', NULL, 0, 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1222, 7, 101, 'Guide', 'Achievement checklist for Rain World', 'A checklist of achievements in Rain World with tips for the hard ones.

Work through the story-related ones first, then the long-term goals.', 'Achievements', NULL, 0, 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1223, 7, 102, 'Guide', 'Character guide: who to play in Rain World', 'Strengths, weaknesses and playstyles of the characters in Rain World.

Pick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, 0, 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1224, 7, 103, 'Guide', 'Weapons guide for Rain World', 'A comparison of the weapons in Rain World and when to use each.

Learn a few weapons well rather than swapping constantly.', 'Weapons', NULL, 0, 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1225, 7, 109, 'Guide', 'Best Workshop content for Rain World', 'A curated list of community Workshop items worth trying in Rain World.

Check the ratings and recent comments before subscribing.', 'Workshop', NULL, 0, 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1226, 7, 109, 'Guide', 'Maps and levels guide for Rain World', 'Routes, landmarks and key locations across the maps in Rain World.

Learn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, 0, 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1227, 7, 101, 'Guide', 'Story and lore explained: Rain World', 'The plot, world and background of Rain World, with spoilers marked.

Read item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, 0, 'published', NOW() - INTERVAL 48 DAY, NOW() - INTERVAL 48 DAY),
  (1228, 7, 103, 'Guide', 'Class guide: choosing your role in Rain World', 'How the classes in Rain World differ and which one fits your playstyle.

Pick a class for its role in the team, then tune it to taste.', 'Classes', NULL, 0, 'published', NOW() - INTERVAL 46 DAY, NOW() - INTERVAL 46 DAY),
  (1229, 7, 103, 'Guide', 'Loot guide: where to find the best gear in Rain World', 'Where the best rewards come from in Rain World and how to farm them efficiently.

Do not hoard everything, decide early what you actually need.', 'Loot', NULL, 0, 'published', NOW() - INTERVAL 48 DAY, NOW() - INTERVAL 48 DAY),
  (1230, 7, 104, 'Guide', 'Crafting guide for Rain World', 'Recipes, materials and the crafting priorities in Rain World.

Craft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, 0, 'published', NOW() - INTERVAL 42 DAY, NOW() - INTERVAL 42 DAY),
  (1231, 7, 110, 'Guide', 'Trading guide for Rain World', 'How trading and the economy work in Rain World, and how to avoid bad deals.

Compare prices across several listings and never rush a trade.', 'Trading', NULL, 0, 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1232, 8, 103, 'Discussion', 'New to Hollow Knight? Ask your questions here', 'Welcome to the Hollow Knight hub. Ask anything about getting started, controls or progression.

Be kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', 1, 'published', NOW() - INTERVAL 39 DAY, NOW() - INTERVAL 39 DAY),
  (1233, 8, 105, 'Discussion', 'What do you enjoy most about Hollow Knight?', 'Tell us what keeps you coming back to Hollow Knight.

Favourite moments, features or small details all count.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1234, 8, 108, 'Discussion', 'What is the hardest challenge you have beaten?', 'Tell us how long it took and what finally worked.

Bonus points for the strangest strategy that still got the job done.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1235, 8, 104, 'Discussion', 'Looking for people to play Hollow Knight with', 'Looking for friendly players to play with in the evenings.

Drop your region and playstyle below.', NULL, 'Looking for Group', 0, 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1236, 8, 108, 'Discussion', 'Performance and technical issues in Hollow Knight', 'Use this thread for crashes, stutter and other technical problems.

Please include your system and what you already tried.', NULL, 'Help & Troubleshooting', 0, 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1237, 8, 105, 'Discussion', 'Suggestions for future updates to Hollow Knight', 'What would you like to see added or changed in Hollow Knight?

Constructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', 0, 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1238, 8, 108, 'Screenshot', 'My favourite moment in Hollow Knight', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1239, 8, 110, 'Screenshot', 'Progress after a long weekend', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1240, 8, 107, 'Screenshot', 'Found this by accident', 'Quick capture from my last session.', NULL, NULL, 0, 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1241, 8, 102, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1242, 8, 108, 'Artwork', 'Fan art of Hollow Knight', 'Digital painting, about six hours.', NULL, NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1243, 8, 108, 'Artwork', 'Pixel art tribute to Hollow Knight', 'Digital painting, about six hours.', NULL, NULL, 0, 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1244, 8, 107, 'Artwork', 'Concept sketch inspired by Hollow Knight', 'Made over a couple of evenings.', NULL, NULL, 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1245, 8, 102, 'Video', 'Hollow Knight: first impressions', 'Recorded over a few sessions.', NULL, NULL, 0, 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1246, 8, 106, 'Video', 'Hollow Knight challenge run, no commentary', 'Unedited run with a short intro.', NULL, NULL, 0, 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1247, 8, 110, 'Video', 'Hollow Knight tips in five minutes', 'Quick overview for newcomers.', NULL, NULL, 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1248, 8, 107, 'Guide', 'Co-op guide: playing Hollow Knight together', 'How to team up and get the most out of Hollow Knight with a partner or a squad.

Split up roles early and talk through objectives before you start.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight.', 'Co-op', NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1249, 8, 104, 'Guide', 'Multiplayer guide: playing Hollow Knight online', 'How to communicate and coordinate when playing Hollow Knight with others.

Agree on roles before you start and keep communication short and clear.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight.', 'Multiplayer', NULL, 0, 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1250, 8, 106, 'Guide', 'Gameplay basics: how Hollow Knight really plays', 'A walkthrough of the core loop and systems in Hollow Knight.

Understanding the core loop early makes every later decision easier.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight.', 'Gameplay Basics', NULL, 0, 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY)
ON DUPLICATE KEY UPDATE title=VALUES(title), body=VALUES(body);
INSERT INTO community_posts (post_id, game_id, account_id, post_type, title, body, guide_category, sub_category, is_pinned, status, created_at, updated_at) VALUES
  (1251, 8, 102, 'Guide', 'Best settings, config and mods for Hollow Knight', 'How to set up graphics, audio, controls and mods for Hollow Knight.

Start from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, 0, 'published', NOW() - INTERVAL 57 DAY, NOW() - INTERVAL 57 DAY),
  (1252, 8, 106, 'Guide', 'Secrets and hidden content in Hollow Knight', 'Where to look for the things most players miss in Hollow Knight.

Check the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, 0, 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1253, 8, 105, 'Guide', 'Full walkthrough for Hollow Knight', 'A start-to-finish route through Hollow Knight with notes on the tricky parts.

Follow the route once, then replay it your own way.', 'Walkthroughs', NULL, 0, 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1254, 8, 106, 'Guide', 'Every game mode in Hollow Knight explained', 'What each mode in Hollow Knight offers and who it is best for.

Try each mode at least once before settling on a favourite.', 'Game Modes', NULL, 0, 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY),
  (1255, 8, 110, 'Guide', 'Achievement checklist for Hollow Knight', 'A checklist of achievements in Hollow Knight with tips for the hard ones.

Work through the story-related ones first, then the long-term goals.', 'Achievements', NULL, 0, 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1256, 8, 107, 'Guide', 'Character guide: who to play in Hollow Knight', 'Strengths, weaknesses and playstyles of the characters in Hollow Knight.

Pick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, 0, 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1257, 8, 102, 'Guide', 'Weapons guide for Hollow Knight', 'A comparison of the weapons in Hollow Knight and when to use each.

Learn a few weapons well rather than swapping constantly.', 'Weapons', NULL, 0, 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1258, 8, 101, 'Guide', 'Best Workshop content for Hollow Knight', 'A curated list of community Workshop items worth trying in Hollow Knight.

Check the ratings and recent comments before subscribing.', 'Workshop', NULL, 0, 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1259, 8, 101, 'Guide', 'Maps and levels guide for Hollow Knight', 'Routes, landmarks and key locations across the maps in Hollow Knight.

Learn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, 0, 'published', NOW() - INTERVAL 57 DAY, NOW() - INTERVAL 57 DAY),
  (1260, 8, 108, 'Guide', 'Story and lore explained: Hollow Knight', 'The plot, world and background of Hollow Knight, with spoilers marked.

Read item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, 0, 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1261, 8, 108, 'Guide', 'Class guide: choosing your role in Hollow Knight', 'How the classes in Hollow Knight differ and which one fits your playstyle.

Pick a class for its role in the team, then tune it to taste.', 'Classes', NULL, 0, 'published', NOW() - INTERVAL 39 DAY, NOW() - INTERVAL 39 DAY),
  (1262, 8, 101, 'Guide', 'Loot guide: where to find the best gear in Hollow Knight', 'Where the best rewards come from in Hollow Knight and how to farm them efficiently.

Do not hoard everything, decide early what you actually need.', 'Loot', NULL, 0, 'published', NOW() - INTERVAL 35 DAY, NOW() - INTERVAL 35 DAY),
  (1263, 8, 106, 'Guide', 'Crafting guide for Hollow Knight', 'Recipes, materials and the crafting priorities in Hollow Knight.

Craft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, 0, 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1264, 8, 105, 'Guide', 'Trading guide for Hollow Knight', 'How trading and the economy work in Hollow Knight, and how to avoid bad deals.

Compare prices across several listings and never rush a trade.', 'Trading', NULL, 0, 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1265, 9, 106, 'Discussion', 'New to Hollow Knight: Silksong? Ask your questions here', 'Welcome to the Hollow Knight: Silksong hub. Ask anything about getting started, controls or progression.

Be kind to newcomers and search before you post, your question may already be answered.', NULL, 'General Discussions', 1, 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1266, 9, 107, 'Discussion', 'What do you enjoy most about Hollow Knight: Silksong?', 'Tell us what keeps you coming back to Hollow Knight: Silksong.

Favourite moments, features or small details all count.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1267, 9, 101, 'Discussion', 'What is the hardest challenge you have beaten?', 'Tell us how long it took and what finally worked.

Bonus points for the strangest strategy that still got the job done.', NULL, 'General Discussions', 0, 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1268, 9, 102, 'Discussion', 'Looking for people to play Hollow Knight: Silksong with', 'Looking for friendly players to play with in the evenings.

Drop your region and playstyle below.', NULL, 'Looking for Group', 0, 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1269, 9, 107, 'Discussion', 'Performance and technical issues in Hollow Knight: Silksong', 'Use this thread for crashes, stutter and other technical problems.

Please include your system and what you already tried.', NULL, 'Help & Troubleshooting', 0, 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1270, 9, 108, 'Discussion', 'Suggestions for future updates to Hollow Knight: Silksong', 'What would you like to see added or changed in Hollow Knight: Silksong?

Constructive ideas only please, and upvote the ones you agree with.', NULL, 'Feedback & Suggestions', 0, 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1271, 9, 107, 'Screenshot', 'My favourite moment in Hollow Knight: Silksong', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1272, 9, 106, 'Screenshot', 'Progress after a long weekend', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1273, 9, 108, 'Screenshot', 'Found this by accident', 'Still cannot believe this happened.', NULL, NULL, 0, 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1274, 9, 106, 'Screenshot', 'My settings and layout', 'Had to share this one.', NULL, NULL, 0, 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1275, 9, 108, 'Artwork', 'Fan art of Hollow Knight: Silksong', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1276, 9, 104, 'Artwork', 'Pixel art tribute to Hollow Knight: Silksong', 'Traditional ink, scanned and cleaned up.', NULL, NULL, 0, 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1277, 9, 103, 'Artwork', 'Concept sketch inspired by Hollow Knight: Silksong', 'Made over a couple of evenings.', NULL, NULL, 0, 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1278, 9, 109, 'Video', 'Hollow Knight: Silksong: first impressions', 'Unedited run with a short intro.', NULL, NULL, 0, 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1279, 9, 107, 'Video', 'Hollow Knight: Silksong challenge run, no commentary', 'Recorded over a few sessions.', NULL, NULL, 0, 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1280, 9, 105, 'Video', 'Hollow Knight: Silksong tips in five minutes', 'Recorded over a few sessions.', NULL, NULL, 0, 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1281, 9, 110, 'Guide', 'Co-op guide: playing Hollow Knight: Silksong together', 'How to team up and get the most out of Hollow Knight: Silksong with a partner or a squad.

Split up roles early and talk through objectives before you start.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight: Silksong.', 'Co-op', NULL, 0, 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1282, 9, 107, 'Guide', 'Multiplayer guide: playing Hollow Knight: Silksong online', 'How to communicate and coordinate when playing Hollow Knight: Silksong with others.

Agree on roles before you start and keep communication short and clear.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight: Silksong.', 'Multiplayer', NULL, 0, 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1283, 9, 105, 'Guide', 'Gameplay basics: how Hollow Knight: Silksong really plays', 'A walkthrough of the core loop and systems in Hollow Knight: Silksong.

Understanding the core loop early makes every later decision easier.

## Step by step

Work through it in small steps and check your progress as you go.
- Start with the basics
- Change one thing at a time
- Come back to it once you have more experience

## Common mistakes

Rushing ahead and skipping the fundamentals is the most common mistake in Hollow Knight: Silksong.', 'Gameplay Basics', NULL, 0, 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1284, 9, 108, 'Guide', 'Best settings, config and mods for Hollow Knight: Silksong', 'How to set up graphics, audio, controls and mods for Hollow Knight: Silksong.

Start from the defaults, then change one thing at a time so you can tell what helped.', 'Modding Or Configuration', NULL, 0, 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1285, 9, 107, 'Guide', 'Secrets and hidden content in Hollow Knight: Silksong', 'Where to look for the things most players miss in Hollow Knight: Silksong.

Check the edges of every area and revisit places after you gain new abilities.', 'Secrets', NULL, 0, 'published', NOW() - INTERVAL 52 DAY, NOW() - INTERVAL 52 DAY),
  (1286, 9, 104, 'Guide', 'Full walkthrough for Hollow Knight: Silksong', 'A start-to-finish route through Hollow Knight: Silksong with notes on the tricky parts.

Follow the route once, then replay it your own way.', 'Walkthroughs', NULL, 0, 'published', NOW() - INTERVAL 56 DAY, NOW() - INTERVAL 56 DAY),
  (1287, 9, 104, 'Guide', 'Every game mode in Hollow Knight: Silksong explained', 'What each mode in Hollow Knight: Silksong offers and who it is best for.

Try each mode at least once before settling on a favourite.', 'Game Modes', NULL, 0, 'published', NOW() - INTERVAL 35 DAY, NOW() - INTERVAL 35 DAY),
  (1288, 9, 106, 'Guide', 'Achievement checklist for Hollow Knight: Silksong', 'A checklist of achievements in Hollow Knight: Silksong with tips for the hard ones.

Work through the story-related ones first, then the long-term goals.', 'Achievements', NULL, 0, 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY),
  (1289, 9, 102, 'Guide', 'Character guide: who to play in Hollow Knight: Silksong', 'Strengths, weaknesses and playstyles of the characters in Hollow Knight: Silksong.

Pick the character that matches how you like to play, not just the strongest one.', 'Characters', NULL, 0, 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1290, 9, 107, 'Guide', 'Weapons guide for Hollow Knight: Silksong', 'A comparison of the weapons in Hollow Knight: Silksong and when to use each.

Learn a few weapons well rather than swapping constantly.', 'Weapons', NULL, 0, 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1291, 9, 106, 'Guide', 'Best Workshop content for Hollow Knight: Silksong', 'A curated list of community Workshop items worth trying in Hollow Knight: Silksong.

Check the ratings and recent comments before subscribing.', 'Workshop', NULL, 0, 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1292, 9, 105, 'Guide', 'Maps and levels guide for Hollow Knight: Silksong', 'Routes, landmarks and key locations across the maps in Hollow Knight: Silksong.

Learn one map thoroughly before moving on to the next.', 'Maps Or Levels', NULL, 0, 'published', NOW() - INTERVAL 40 DAY, NOW() - INTERVAL 40 DAY),
  (1293, 9, 105, 'Guide', 'Story and lore explained: Hollow Knight: Silksong', 'The plot, world and background of Hollow Knight: Silksong, with spoilers marked.

Read item and environment descriptions, they carry most of the lore.', 'Story Or Lore', NULL, 0, 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1294, 9, 109, 'Guide', 'Class guide: choosing your role in Hollow Knight: Silksong', 'How the classes in Hollow Knight: Silksong differ and which one fits your playstyle.

Pick a class for its role in the team, then tune it to taste.', 'Classes', NULL, 0, 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1295, 9, 109, 'Guide', 'Loot guide: where to find the best gear in Hollow Knight: Silksong', 'Where the best rewards come from in Hollow Knight: Silksong and how to farm them efficiently.

Do not hoard everything, decide early what you actually need.', 'Loot', NULL, 0, 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1296, 9, 102, 'Guide', 'Crafting guide for Hollow Knight: Silksong', 'Recipes, materials and the crafting priorities in Hollow Knight: Silksong.

Craft what you need now and save rare materials for later upgrades.', 'Crafting', NULL, 0, 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1297, 9, 105, 'Guide', 'Trading guide for Hollow Knight: Silksong', 'How trading and the economy work in Hollow Knight: Silksong, and how to avoid bad deals.

Compare prices across several listings and never rush a trade.', 'Trading', NULL, 0, 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY)
ON DUPLICATE KEY UPDATE title=VALUES(title), body=VALUES(body);

INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1001, 1001, 109, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1002, 1001, 110, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1003, 1001, 110, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1004, 1001, 110, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1005, 1004, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1006, 1004, 105, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1007, 1004, 107, 'Nicely written!', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1008, 1005, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1009, 1005, 108, 'Nicely written!', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1010, 1005, 110, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1011, 1005, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1012, 1006, 110, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1013, 1006, 102, 'Bookmarked for later.', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1014, 1006, 110, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1015, 1007, 108, 'Bookmarked for later.', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1016, 1007, 104, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1017, 1007, 101, 'Nicely written!', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1018, 1007, 110, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1019, 1009, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1020, 1009, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1021, 1009, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1022, 1010, 105, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1023, 1010, 103, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1024, 1011, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1025, 1012, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1026, 1012, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1027, 1012, 102, 'Nicely written!', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1028, 1013, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1029, 1013, 108, 'Nicely written!', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1030, 1014, 102, 'Nicely written!', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1031, 1014, 107, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1032, 1015, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1033, 1015, 104, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1034, 1015, 110, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1035, 1016, 101, 'Nicely written!', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1036, 1017, 103, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 39 DAY, NOW() - INTERVAL 39 DAY),
  (1037, 1017, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 39 DAY, NOW() - INTERVAL 39 DAY),
  (1038, 1017, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 38 DAY, NOW() - INTERVAL 38 DAY),
  (1039, 1018, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1040, 1019, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1041, 1020, 102, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1042, 1020, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1043, 1020, 101, 'Bookmarked for later.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1044, 1021, 108, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1045, 1021, 108, 'Bookmarked for later.', 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1046, 1022, 110, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 41 DAY, NOW() - INTERVAL 41 DAY),
  (1047, 1023, 110, 'Nicely written!', 'published', NOW() - INTERVAL 41 DAY, NOW() - INTERVAL 41 DAY),
  (1048, 1023, 102, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 39 DAY, NOW() - INTERVAL 39 DAY),
  (1049, 1023, 104, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 41 DAY, NOW() - INTERVAL 41 DAY),
  (1050, 1025, 101, 'Nicely written!', 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1051, 1025, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1052, 1025, 109, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1053, 1026, 105, 'Bookmarked for later.', 'published', NOW() - INTERVAL 42 DAY, NOW() - INTERVAL 42 DAY),
  (1054, 1026, 107, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 45 DAY, NOW() - INTERVAL 45 DAY),
  (1055, 1026, 105, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 44 DAY, NOW() - INTERVAL 44 DAY),
  (1056, 1027, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1057, 1027, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1058, 1027, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1059, 1028, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1060, 1028, 104, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1061, 1028, 102, 'Nicely written!', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1062, 1028, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1063, 1030, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1064, 1030, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1065, 1031, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1066, 1032, 102, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1067, 1034, 103, 'Bookmarked for later.', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1068, 1034, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1069, 1034, 102, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1070, 1034, 103, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1071, 1035, 105, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1072, 1035, 101, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1073, 1035, 101, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1074, 1036, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1075, 1036, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1076, 1036, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1077, 1036, 108, 'Nicely written!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1078, 1037, 105, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1079, 1037, 106, 'Nicely written!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1080, 1037, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1081, 1037, 106, 'Nicely written!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1082, 1038, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1083, 1038, 101, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1084, 1041, 110, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1085, 1041, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1086, 1042, 107, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1087, 1044, 107, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1088, 1044, 103, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1089, 1044, 101, 'Bookmarked for later.', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1090, 1044, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1091, 1046, 105, 'Nicely written!', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1092, 1046, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1093, 1046, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1094, 1046, 101, 'Nicely written!', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1095, 1047, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1096, 1047, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1097, 1047, 104, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1098, 1048, 108, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1099, 1048, 103, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1100, 1048, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1101, 1048, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1102, 1050, 105, 'Nicely written!', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1103, 1050, 102, 'Bookmarked for later.', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1104, 1050, 104, 'Bookmarked for later.', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1105, 1050, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1106, 1051, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1107, 1052, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1108, 1052, 101, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1109, 1053, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 58 DAY, NOW() - INTERVAL 58 DAY),
  (1110, 1053, 103, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 57 DAY, NOW() - INTERVAL 57 DAY),
  (1111, 1054, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 47 DAY, NOW() - INTERVAL 47 DAY),
  (1112, 1054, 109, 'Nicely written!', 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1113, 1054, 109, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 50 DAY, NOW() - INTERVAL 50 DAY),
  (1114, 1054, 106, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1115, 1055, 101, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1116, 1055, 106, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1117, 1055, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1118, 1055, 110, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1119, 1056, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1120, 1056, 105, 'Nicely written!', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1121, 1056, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1122, 1057, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 33 DAY),
  (1123, 1057, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1124, 1057, 106, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 34 DAY, NOW() - INTERVAL 34 DAY),
  (1125, 1057, 102, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1126, 1058, 103, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1127, 1059, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 32 DAY, NOW() - INTERVAL 32 DAY),
  (1128, 1059, 106, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 34 DAY, NOW() - INTERVAL 34 DAY),
  (1129, 1060, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 52 DAY, NOW() - INTERVAL 52 DAY),
  (1130, 1061, 104, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1131, 1061, 110, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1132, 1061, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1133, 1062, 108, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1134, 1062, 109, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1135, 1063, 102, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1136, 1063, 110, 'Nicely written!', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1137, 1063, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1138, 1063, 109, 'Nicely written!', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1139, 1065, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 45 DAY, NOW() - INTERVAL 45 DAY),
  (1140, 1065, 106, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 44 DAY, NOW() - INTERVAL 44 DAY),
  (1141, 1065, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 45 DAY, NOW() - INTERVAL 45 DAY),
  (1142, 1065, 105, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 44 DAY, NOW() - INTERVAL 44 DAY),
  (1143, 1066, 107, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1144, 1066, 108, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1145, 1066, 101, 'Nicely written!', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1146, 1066, 102, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1147, 1067, 108, 'Bookmarked for later.', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1148, 1067, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1149, 1067, 104, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1150, 1067, 103, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1151, 1068, 103, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1152, 1068, 110, 'Nicely written!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1153, 1068, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1154, 1068, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1155, 1069, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1156, 1069, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1157, 1069, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1158, 1069, 108, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1159, 1070, 103, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1160, 1070, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1161, 1070, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1162, 1071, 105, 'Bookmarked for later.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1163, 1071, 101, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1164, 1071, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1165, 1072, 110, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1166, 1072, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1167, 1072, 103, 'Bookmarked for later.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1168, 1072, 103, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1169, 1074, 104, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1170, 1074, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1171, 1074, 104, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1172, 1075, 106, 'Nicely written!', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1173, 1075, 107, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1174, 1075, 110, 'Nicely written!', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1175, 1075, 103, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1176, 1077, 103, 'Bookmarked for later.', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1177, 1078, 103, 'Nicely written!', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1178, 1078, 101, 'Nicely written!', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1179, 1078, 103, 'Nicely written!', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1180, 1080, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1181, 1080, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1182, 1083, 106, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1183, 1083, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1184, 1084, 107, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1185, 1084, 103, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1186, 1084, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1187, 1085, 107, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1188, 1085, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1189, 1085, 108, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1190, 1086, 102, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 59 DAY, NOW() - INTERVAL 59 DAY),
  (1191, 1087, 102, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 47 DAY, NOW() - INTERVAL 47 DAY),
  (1192, 1088, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 44 DAY, NOW() - INTERVAL 44 DAY),
  (1193, 1089, 106, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1194, 1089, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1195, 1090, 103, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 56 DAY, NOW() - INTERVAL 56 DAY),
  (1196, 1090, 103, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1197, 1090, 108, 'Bookmarked for later.', 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY),
  (1198, 1092, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 47 DAY, NOW() - INTERVAL 47 DAY),
  (1199, 1092, 108, 'Bookmarked for later.', 'published', NOW() - INTERVAL 45 DAY, NOW() - INTERVAL 45 DAY),
  (1200, 1093, 102, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1201, 1093, 101, 'Bookmarked for later.', 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1202, 1093, 101, 'Bookmarked for later.', 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1203, 1093, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1204, 1094, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 51 DAY, NOW() - INTERVAL 51 DAY),
  (1205, 1094, 101, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY),
  (1206, 1094, 103, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1207, 1095, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1208, 1096, 109, 'Nicely written!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1209, 1096, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1210, 1096, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1211, 1096, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1212, 1097, 107, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1213, 1097, 104, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1214, 1098, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1215, 1098, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1216, 1098, 104, 'Nicely written!', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1217, 1098, 101, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1218, 1099, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1219, 1100, 101, 'Bookmarked for later.', 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1220, 1100, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 32 DAY, NOW() - INTERVAL 32 DAY),
  (1221, 1100, 102, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1222, 1100, 104, 'Bookmarked for later.', 'published', NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 33 DAY),
  (1223, 1101, 102, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1224, 1101, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1225, 1101, 104, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1226, 1102, 105, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1227, 1102, 105, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1228, 1102, 104, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1229, 1102, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1230, 1103, 101, 'Nicely written!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1231, 1103, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1232, 1103, 102, 'Nicely written!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1233, 1103, 102, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1234, 1104, 101, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1235, 1104, 102, 'Nicely written!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1236, 1104, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1237, 1104, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1238, 1106, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1239, 1106, 104, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1240, 1106, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1241, 1106, 102, 'Nicely written!', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1242, 1107, 103, 'Bookmarked for later.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1243, 1108, 108, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1244, 1109, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1245, 1109, 108, 'Nicely written!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1246, 1109, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1247, 1109, 109, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1248, 1111, 106, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1249, 1111, 110, 'Nicely written!', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1250, 1111, 105, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1251, 1111, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1252, 1112, 103, 'Nicely written!', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1253, 1112, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1254, 1112, 106, 'Nicely written!', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1255, 1112, 108, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1256, 1113, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1257, 1113, 102, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1258, 1113, 110, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1259, 1113, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1260, 1114, 107, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1261, 1115, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1262, 1116, 108, 'Nicely written!', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1263, 1116, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1264, 1117, 108, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 48 DAY, NOW() - INTERVAL 48 DAY),
  (1265, 1117, 106, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1266, 1117, 110, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 50 DAY, NOW() - INTERVAL 50 DAY),
  (1267, 1118, 104, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1268, 1118, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1269, 1118, 103, 'Nicely written!', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1270, 1119, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 35 DAY, NOW() - INTERVAL 35 DAY),
  (1271, 1120, 106, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 34 DAY, NOW() - INTERVAL 34 DAY),
  (1272, 1120, 103, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 35 DAY, NOW() - INTERVAL 35 DAY),
  (1273, 1121, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1274, 1122, 108, 'Nicely written!', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1275, 1123, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 34 DAY, NOW() - INTERVAL 34 DAY),
  (1276, 1123, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 32 DAY, NOW() - INTERVAL 32 DAY),
  (1277, 1123, 105, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1278, 1123, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 32 DAY, NOW() - INTERVAL 32 DAY),
  (1279, 1124, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1280, 1124, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 44 DAY, NOW() - INTERVAL 44 DAY),
  (1281, 1124, 107, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 42 DAY, NOW() - INTERVAL 42 DAY),
  (1282, 1124, 110, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1283, 1125, 110, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 51 DAY, NOW() - INTERVAL 51 DAY),
  (1284, 1125, 101, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1285, 1125, 104, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY),
  (1286, 1125, 110, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 51 DAY, NOW() - INTERVAL 51 DAY),
  (1287, 1126, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1288, 1126, 101, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1289, 1126, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1290, 1127, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1291, 1127, 104, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1292, 1127, 101, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1293, 1127, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1294, 1129, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 41 DAY, NOW() - INTERVAL 41 DAY),
  (1295, 1131, 103, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1296, 1132, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 56 DAY, NOW() - INTERVAL 56 DAY),
  (1297, 1132, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1298, 1132, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1299, 1132, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1300, 1133, 101, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1301, 1133, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1302, 1133, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1303, 1133, 102, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1304, 1134, 110, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1305, 1134, 107, 'Nicely written!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1306, 1134, 104, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1307, 1134, 102, 'Nicely written!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1308, 1135, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1309, 1135, 110, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1310, 1135, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1311, 1135, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1312, 1136, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1313, 1136, 107, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1314, 1137, 103, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1315, 1137, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1316, 1137, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1317, 1138, 110, 'Nicely written!', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1318, 1139, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1319, 1139, 108, 'Nicely written!', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1320, 1140, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1321, 1140, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1322, 1140, 106, 'Nicely written!', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1323, 1143, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1324, 1143, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1325, 1143, 107, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1326, 1143, 105, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1327, 1144, 103, 'Nicely written!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1328, 1145, 108, 'Nicely written!', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1329, 1145, 110, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1330, 1145, 103, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1331, 1145, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1332, 1149, 106, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 48 DAY, NOW() - INTERVAL 48 DAY),
  (1333, 1149, 101, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 48 DAY, NOW() - INTERVAL 48 DAY),
  (1334, 1149, 103, 'Nicely written!', 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1335, 1150, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1336, 1150, 108, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 34 DAY, NOW() - INTERVAL 34 DAY),
  (1337, 1150, 108, 'Nicely written!', 'published', NOW() - INTERVAL 34 DAY, NOW() - INTERVAL 34 DAY),
  (1338, 1150, 103, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1339, 1151, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 51 DAY, NOW() - INTERVAL 51 DAY),
  (1340, 1152, 110, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1341, 1152, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1342, 1152, 105, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 50 DAY, NOW() - INTERVAL 50 DAY),
  (1343, 1152, 104, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 47 DAY, NOW() - INTERVAL 47 DAY),
  (1344, 1153, 102, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1345, 1153, 110, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1346, 1153, 109, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1347, 1155, 102, 'Nicely written!', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1348, 1155, 104, 'Bookmarked for later.', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1349, 1155, 106, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1350, 1155, 103, 'Bookmarked for later.', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1351, 1156, 105, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1352, 1156, 104, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1353, 1156, 103, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1354, 1157, 110, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1355, 1159, 105, 'Nicely written!', 'published', NOW() - INTERVAL 35 DAY, NOW() - INTERVAL 35 DAY),
  (1356, 1160, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1357, 1161, 105, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 59 DAY, NOW() - INTERVAL 59 DAY),
  (1358, 1163, 105, 'Nicely written!', 'published', NOW() - INTERVAL 32 DAY, NOW() - INTERVAL 32 DAY),
  (1359, 1163, 101, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 33 DAY),
  (1360, 1165, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 59 DAY, NOW() - INTERVAL 59 DAY),
  (1361, 1166, 101, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1362, 1166, 105, 'Bookmarked for later.', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1363, 1166, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1364, 1166, 110, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1365, 1167, 108, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1366, 1167, 106, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1367, 1167, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1368, 1168, 107, 'Nicely written!', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1369, 1168, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1370, 1169, 101, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1371, 1169, 108, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1372, 1169, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1373, 1169, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1374, 1170, 104, 'Nicely written!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1375, 1170, 101, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1376, 1171, 103, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1377, 1171, 103, 'Nicely written!', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1378, 1172, 107, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1379, 1172, 107, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1380, 1173, 104, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1381, 1173, 106, 'Nicely written!', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1382, 1175, 102, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1383, 1176, 110, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1384, 1176, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1385, 1178, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1386, 1178, 107, 'Nicely written!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1387, 1178, 106, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1388, 1180, 104, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1389, 1181, 110, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1390, 1181, 105, 'Bookmarked for later.', 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1391, 1182, 108, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1392, 1182, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1393, 1183, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY),
  (1394, 1183, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 52 DAY, NOW() - INTERVAL 52 DAY),
  (1395, 1183, 109, 'Nicely written!', 'published', NOW() - INTERVAL 54 DAY, NOW() - INTERVAL 54 DAY),
  (1396, 1186, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1397, 1187, 102, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1398, 1187, 101, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1399, 1187, 110, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1400, 1187, 104, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1401, 1189, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1402, 1189, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1403, 1191, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 59 DAY, NOW() - INTERVAL 59 DAY),
  (1404, 1191, 102, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 60 DAY, NOW() - INTERVAL 60 DAY),
  (1405, 1192, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1406, 1195, 107, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1407, 1196, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 31 DAY, NOW() - INTERVAL 31 DAY),
  (1408, 1196, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1409, 1196, 110, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1410, 1197, 108, 'Bookmarked for later.', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1411, 1197, 102, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1412, 1197, 110, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1413, 1198, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1414, 1198, 110, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1415, 1198, 110, 'Nicely written!', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1416, 1199, 108, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1417, 1199, 103, 'Nicely written!', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1418, 1199, 102, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1419, 1199, 106, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1420, 1200, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1421, 1200, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1422, 1200, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1423, 1200, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1424, 1201, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1425, 1202, 103, 'Bookmarked for later.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1426, 1202, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1427, 1202, 109, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1428, 1202, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1429, 1203, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1430, 1203, 107, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1431, 1203, 103, 'Bookmarked for later.', 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1432, 1204, 101, 'Nicely written!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1433, 1205, 101, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1434, 1206, 108, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1435, 1208, 109, 'Nicely written!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1436, 1208, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1437, 1208, 105, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1438, 1208, 102, 'Bookmarked for later.', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1439, 1209, 104, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1440, 1210, 107, 'Nicely written!', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1441, 1210, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1442, 1211, 103, 'Nicely written!', 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1443, 1211, 110, 'Nicely written!', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1444, 1211, 102, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1445, 1211, 104, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1446, 1213, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1447, 1213, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1448, 1213, 104, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1449, 1213, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1450, 1215, 102, 'Nicely written!', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1451, 1215, 101, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1452, 1218, 105, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1453, 1220, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1454, 1220, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1455, 1220, 101, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1456, 1220, 105, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1457, 1222, 103, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1458, 1223, 103, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1459, 1223, 102, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1460, 1224, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1461, 1224, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 36 DAY, NOW() - INTERVAL 36 DAY),
  (1462, 1224, 102, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1463, 1224, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 36 DAY, NOW() - INTERVAL 36 DAY),
  (1464, 1225, 102, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1465, 1225, 103, 'Nicely written!', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1466, 1225, 103, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1467, 1226, 104, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1468, 1226, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1469, 1226, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1470, 1227, 105, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 47 DAY, NOW() - INTERVAL 47 DAY),
  (1471, 1227, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 46 DAY, NOW() - INTERVAL 46 DAY),
  (1472, 1228, 103, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1473, 1228, 105, 'Nicely written!', 'published', NOW() - INTERVAL 46 DAY, NOW() - INTERVAL 46 DAY),
  (1474, 1229, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 46 DAY, NOW() - INTERVAL 46 DAY),
  (1475, 1229, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 45 DAY, NOW() - INTERVAL 45 DAY),
  (1476, 1229, 101, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 46 DAY, NOW() - INTERVAL 46 DAY),
  (1477, 1229, 108, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 48 DAY, NOW() - INTERVAL 48 DAY),
  (1478, 1230, 101, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 40 DAY, NOW() - INTERVAL 40 DAY),
  (1479, 1230, 101, 'Bookmarked for later.', 'published', NOW() - INTERVAL 40 DAY, NOW() - INTERVAL 40 DAY),
  (1480, 1230, 107, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 40 DAY, NOW() - INTERVAL 40 DAY),
  (1481, 1231, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1482, 1231, 105, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1483, 1231, 104, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1484, 1232, 107, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 36 DAY, NOW() - INTERVAL 36 DAY),
  (1485, 1232, 102, 'Bookmarked for later.', 'published', NOW() - INTERVAL 39 DAY, NOW() - INTERVAL 39 DAY),
  (1486, 1232, 110, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 36 DAY, NOW() - INTERVAL 36 DAY),
  (1487, 1232, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1488, 1234, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1489, 1235, 107, 'Nicely written!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1490, 1236, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1491, 1236, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1492, 1237, 101, 'Bookmarked for later.', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1493, 1237, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1494, 1237, 104, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1495, 1237, 103, 'Bookmarked for later.', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1496, 1238, 110, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1497, 1238, 110, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1498, 1238, 102, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1499, 1239, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1500, 1239, 103, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1501, 1239, 101, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1502, 1240, 103, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1503, 1240, 103, 'Bookmarked for later.', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1504, 1240, 103, 'Nicely written!', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1505, 1240, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1506, 1241, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1507, 1241, 107, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1508, 1241, 103, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1509, 1242, 108, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1510, 1242, 105, 'Nicely written!', 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1511, 1242, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1512, 1243, 107, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 8 DAY, NOW() - INTERVAL 8 DAY),
  (1513, 1243, 106, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1514, 1243, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 11 DAY, NOW() - INTERVAL 11 DAY),
  (1515, 1243, 104, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1516, 1244, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1517, 1244, 103, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1518, 1244, 102, 'Bookmarked for later.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1519, 1245, 110, 'Nicely written!', 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1520, 1247, 103, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1521, 1247, 108, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1522, 1248, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 23 DAY),
  (1523, 1248, 102, 'Nicely written!', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1524, 1249, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1525, 1249, 101, 'Nicely written!', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1526, 1252, 105, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1527, 1252, 110, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1528, 1252, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1529, 1252, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 21 DAY, NOW() - INTERVAL 21 DAY),
  (1530, 1253, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1531, 1253, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1532, 1253, 102, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 42 DAY, NOW() - INTERVAL 42 DAY),
  (1533, 1253, 104, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 43 DAY, NOW() - INTERVAL 43 DAY),
  (1534, 1254, 101, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 51 DAY, NOW() - INTERVAL 51 DAY),
  (1535, 1254, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 52 DAY, NOW() - INTERVAL 52 DAY),
  (1536, 1254, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY),
  (1537, 1255, 102, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1538, 1255, 101, 'Bookmarked for later.', 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1539, 1255, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 22 DAY, NOW() - INTERVAL 22 DAY),
  (1540, 1257, 108, 'Nicely written!', 'published', NOW() - INTERVAL 24 DAY, NOW() - INTERVAL 24 DAY),
  (1541, 1257, 104, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1542, 1258, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1543, 1259, 103, 'Bookmarked for later.', 'published', NOW() - INTERVAL 57 DAY, NOW() - INTERVAL 57 DAY),
  (1544, 1259, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 57 DAY, NOW() - INTERVAL 57 DAY),
  (1545, 1259, 110, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1546, 1259, 102, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 55 DAY, NOW() - INTERVAL 55 DAY),
  (1547, 1260, 104, 'Nicely written!', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1548, 1261, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 39 DAY, NOW() - INTERVAL 39 DAY),
  (1549, 1261, 109, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1550, 1261, 103, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1551, 1261, 105, 'Nicely written!', 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1552, 1262, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 33 DAY),
  (1553, 1262, 109, 'Nicely written!', 'published', NOW() - INTERVAL 35 DAY, NOW() - INTERVAL 35 DAY),
  (1554, 1263, 109, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1555, 1263, 103, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1556, 1264, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 37 DAY, NOW() - INTERVAL 37 DAY),
  (1557, 1264, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 36 DAY, NOW() - INTERVAL 36 DAY),
  (1558, 1265, 107, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1559, 1265, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1560, 1265, 106, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1561, 1265, 110, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1562, 1266, 109, 'Nicely written!', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1563, 1266, 105, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1564, 1266, 102, 'Bookmarked for later.', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1565, 1266, 102, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1566, 1267, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1567, 1267, 108, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1568, 1267, 109, 'Nicely written!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1569, 1268, 101, 'Nicely written!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1570, 1268, 105, 'Bookmarked for later.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1571, 1268, 107, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1572, 1268, 104, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
  (1573, 1269, 106, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1574, 1269, 102, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1575, 1269, 110, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 13 DAY, NOW() - INTERVAL 13 DAY),
  (1576, 1269, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1577, 1270, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1578, 1270, 102, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1579, 1271, 105, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1580, 1271, 103, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 9 DAY, NOW() - INTERVAL 9 DAY),
  (1581, 1271, 109, 'Bookmarked for later.', 'published', NOW() - INTERVAL 7 DAY, NOW() - INTERVAL 7 DAY),
  (1582, 1272, 101, 'Nicely written!', 'published', NOW() - INTERVAL 4 DAY, NOW() - INTERVAL 4 DAY),
  (1583, 1272, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1584, 1272, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1585, 1272, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
  (1586, 1273, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1587, 1273, 102, 'Bookmarked for later.', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1588, 1273, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1589, 1273, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 15 DAY, NOW() - INTERVAL 15 DAY),
  (1590, 1274, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
  (1591, 1274, 107, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY),
  (1592, 1275, 106, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1593, 1275, 107, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1594, 1275, 105, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1595, 1275, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1596, 1276, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1597, 1276, 104, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1598, 1276, 102, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
  (1599, 1277, 101, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1600, 1277, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1601, 1277, 101, 'Bookmarked for later.', 'published', NOW() - INTERVAL 26 DAY, NOW() - INTERVAL 26 DAY),
  (1602, 1277, 101, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1603, 1278, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
  (1604, 1278, 110, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1605, 1279, 110, 'Bookmarked for later.', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1606, 1279, 104, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1607, 1279, 108, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1608, 1279, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1609, 1280, 106, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1610, 1281, 108, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 20 DAY, NOW() - INTERVAL 20 DAY),
  (1611, 1282, 105, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1612, 1282, 105, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
  (1613, 1282, 103, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 27 DAY, NOW() - INTERVAL 27 DAY),
  (1614, 1283, 103, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
  (1615, 1283, 102, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 12 DAY, NOW() - INTERVAL 12 DAY),
  (1616, 1284, 105, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1617, 1284, 104, 'Bookmarked for later.', 'published', NOW() - INTERVAL 49 DAY, NOW() - INTERVAL 49 DAY),
  (1618, 1285, 103, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 51 DAY, NOW() - INTERVAL 51 DAY),
  (1619, 1285, 104, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 52 DAY, NOW() - INTERVAL 52 DAY),
  (1620, 1286, 106, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 56 DAY, NOW() - INTERVAL 56 DAY),
  (1621, 1287, 102, 'Nicely written!', 'published', NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 33 DAY),
  (1622, 1287, 110, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 33 DAY),
  (1623, 1287, 108, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 33 DAY, NOW() - INTERVAL 33 DAY),
  (1624, 1287, 105, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 35 DAY, NOW() - INTERVAL 35 DAY),
  (1625, 1288, 107, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 50 DAY, NOW() - INTERVAL 50 DAY),
  (1626, 1288, 108, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY),
  (1627, 1288, 106, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 52 DAY, NOW() - INTERVAL 52 DAY),
  (1628, 1288, 105, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 52 DAY, NOW() - INTERVAL 52 DAY),
  (1629, 1290, 107, 'Bookmarked for later.', 'published', NOW() - INTERVAL 53 DAY, NOW() - INTERVAL 53 DAY),
  (1630, 1291, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1631, 1291, 102, 'Nicely written!', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1632, 1291, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY),
  (1633, 1291, 107, 'Nicely written!', 'published', NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 16 DAY),
  (1634, 1292, 101, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 38 DAY, NOW() - INTERVAL 38 DAY),
  (1635, 1292, 102, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 39 DAY, NOW() - INTERVAL 39 DAY),
  (1636, 1292, 101, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 40 DAY, NOW() - INTERVAL 40 DAY),
  (1637, 1293, 106, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 5 DAY, NOW() - INTERVAL 5 DAY),
  (1638, 1293, 108, 'Nicely written!', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1639, 1293, 103, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
  (1640, 1294, 109, 'Great post, thanks for sharing!', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1641, 1294, 103, 'Does this still work after the latest patch?', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1642, 1294, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1643, 1294, 101, 'Looking forward to more of this.', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1644, 1295, 104, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1645, 1295, 106, 'Nicely written!', 'published', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
  (1646, 1296, 103, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1647, 1296, 108, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1648, 1296, 104, 'This helped a lot, thank you.', 'published', NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 28 DAY),
  (1649, 1296, 109, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 29 DAY, NOW() - INTERVAL 29 DAY),
  (1650, 1297, 105, 'Nicely written!', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
INSERT INTO community_post_comments (comment_id, post_id, account_id, content, status, created_at, updated_at) VALUES
  (1651, 1297, 106, 'Bookmarked for later.', 'published', NOW() - INTERVAL 19 DAY, NOW() - INTERVAL 19 DAY),
  (1652, 1297, 110, 'Thanks everyone for the feedback!', 'published', NOW() - INTERVAL 17 DAY, NOW() - INTERVAL 17 DAY)
ON DUPLICATE KEY UPDATE content=VALUES(content);
