-- Run once on an existing game_store database before deploying account registration.
USE game_store;
ALTER TABLE users ADD COLUMN phone_number VARCHAR(20) NULL AFTER email;
