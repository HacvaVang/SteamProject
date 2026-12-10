-- Import into the EXISTING game_store database used by SteamProject.
-- MySQL 8 / MariaDB 10.4+, utf8mb4. Idempotent.
USE game_store;
CREATE TABLE IF NOT EXISTS site_content_settings (
    setting_key VARCHAR(64) NOT NULL PRIMARY KEY,
    setting_value TEXT NOT NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS site_contact_messages (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(254) NOT NULL,
    phone VARCHAR(15) NOT NULL DEFAULT '',
    subject VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    status ENUM('unread','read','replied') NOT NULL DEFAULT 'unread',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_contact_status_date (status, created_at),
    INDEX idx_contact_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET @legacy_settings_exists = (
    SELECT COUNT(*) FROM information_schema.tables
    WHERE table_schema = DATABASE() AND table_name = 'member1_site_settings'
);
SET @migration_sql = IF(
    @legacy_settings_exists > 0,
    'INSERT IGNORE INTO site_content_settings (setting_key, setting_value, updated_at) SELECT setting_key, setting_value, updated_at FROM member1_site_settings',
    'SELECT 1'
);
PREPARE site_content_migration FROM @migration_sql;
EXECUTE site_content_migration;
DEALLOCATE PREPARE site_content_migration;

SET @legacy_contacts_exists = (
    SELECT COUNT(*) FROM information_schema.tables
    WHERE table_schema = DATABASE() AND table_name = 'member1_contacts'
);
SET @migration_sql = IF(
    @legacy_contacts_exists > 0,
    'INSERT IGNORE INTO site_contact_messages (id, name, email, phone, subject, message, status, created_at) SELECT id, name, email, phone, subject, message, status, created_at FROM member1_contacts',
    'SELECT 1'
);
PREPARE site_content_migration FROM @migration_sql;
EXECUTE site_content_migration;
DEALLOCATE PREPARE site_content_migration;

SET @settings_archive_exists = (
    SELECT COUNT(*) FROM information_schema.tables
    WHERE table_schema = DATABASE() AND table_name = 'site_content_settings_legacy'
);
SET @migration_sql = IF(
    @legacy_settings_exists > 0 AND @settings_archive_exists = 0,
    'RENAME TABLE member1_site_settings TO site_content_settings_legacy',
    'SELECT 1'
);
PREPARE site_content_migration FROM @migration_sql;
EXECUTE site_content_migration;
DEALLOCATE PREPARE site_content_migration;

SET @contacts_archive_exists = (
    SELECT COUNT(*) FROM information_schema.tables
    WHERE table_schema = DATABASE() AND table_name = 'site_contact_messages_legacy'
);
SET @migration_sql = IF(
    @legacy_contacts_exists > 0 AND @contacts_archive_exists = 0,
    'RENAME TABLE member1_contacts TO site_contact_messages_legacy',
    'SELECT 1'
);
PREPARE site_content_migration FROM @migration_sql;
EXECUTE site_content_migration;
DEALLOCATE PREPARE site_content_migration;
