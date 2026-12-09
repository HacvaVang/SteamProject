-- Run once on an EXISTING game_store database (MariaDB / XAMPP) to add the
-- discussion sub-forum column used by the community hub.
-- Fresh installs get this column from schema.sql and do not need this file.
USE game_store;
ALTER TABLE community_posts
  ADD COLUMN IF NOT EXISTS sub_category VARCHAR(80) NULL AFTER guide_category;
