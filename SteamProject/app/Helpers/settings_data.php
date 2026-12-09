<?php
/** Site settings shared by public pages and admin tools. */
require_once __DIR__ . '/functions.php';

function siteContentDatabase(): ?PDO
{
    static $checked = false, $db = null;
    if ($checked) { return $db; }
    $checked = true;
    $connectionFile = dirname(__DIR__, 2) . '/database/game_store_database/database/db_connect.php';
    if (!is_file($connectionFile)) { return null; }
    require_once $connectionFile;
    if (!function_exists('getAppDatabaseConnection')) { return null; }
    try {
        $candidate = getAppDatabaseConnection();
        // Both tables are required: never split settings and messages across two stores.
        $candidate->query('SELECT 1 FROM member1_site_settings LIMIT 1');
        $candidate->query('SELECT 1 FROM member1_contacts LIMIT 1');
        $db = $candidate;
    } catch (Throwable $exception) {
        error_log('[site-content] MySQL tables unavailable: ' . $exception->getMessage());
    }
    return $db;
}

function getSettingsFile(): string
{
    return dirname(__DIR__) . '/Data/settings.json';
}

function defaultSettings(): array
{
    return [
        'site_name' => 'Steam Project',
        'logo' => '/public/assets/images/utils/logo_steam.svg',
        'hero_image' => '',
        'hero_title' => 'Welcome to Steam',
        'hero_subtitle' => 'Khám phá, mua và chơi những tựa game yêu thích.',
        'intro' => 'SteamProject là nền tảng khám phá và mua game được xây dựng cho đồ án Lập trình web.',
        'phone' => '0123456789',
        'email' => 'support@steamproject.local',
        'address' => '268 Lý Thường Kiệt, Quận 10, TP.HCM',
        'open_hours' => 'Thứ 2 - Thứ 6: 8:00 - 17:00',
        'facebook' => '',
        'footer_text' => '© 2026 SteamProject. Educational project.',
    ];
}

function getSettings(): array
{
    $saved = [];
    $db = siteContentDatabase();
    if ($db) {
        try {
            foreach ($db->query('SELECT setting_key, setting_value FROM member1_site_settings') as $row) {
                $saved[(string) $row['setting_key']] = (string) $row['setting_value'];
            }
        } catch (Throwable $exception) { error_log('[site-content] Settings read: ' . $exception->getMessage()); }
    } else {
        $file = getSettingsFile();
        if (is_file($file)) {
            $decoded = json_decode((string) file_get_contents($file), true);
            if (is_array($decoded)) { $saved = $decoded; }
        }
    }
    // Accept old ZIP keys without breaking the current main branch schema.
    if (!isset($saved['hero_subtitle']) && isset($saved['slogan'])) { $saved['hero_subtitle'] = $saved['slogan']; }
    if (!isset($saved['hero_image']) && isset($saved['banner'])) { $saved['hero_image'] = $saved['banner']; }
    if (!isset($saved['open_hours']) && isset($saved['work_hours'])) { $saved['open_hours'] = $saved['work_hours']; }
    return array_replace(defaultSettings(), array_intersect_key($saved, defaultSettings()));
}

function saveSettings(array $data): bool
{
    $valid = array_intersect_key($data, defaultSettings());
    $db = siteContentDatabase();
    if ($db) {
        try {
            $db->beginTransaction();
            $statement = $db->prepare('INSERT INTO member1_site_settings (setting_key, setting_value) VALUES (:k, :v) ON DUPLICATE KEY UPDATE setting_value=VALUES(setting_value)');
            foreach ($valid as $key => $value) {
                $statement->execute([':k' => $key, ':v' => (string) $value]);
            }
            $db->commit();
            return true;
        } catch (Throwable $exception) {
            if ($db->inTransaction()) { $db->rollBack(); }
            error_log('[site-content] Settings write: ' . $exception->getMessage());
            return false;
        }
    }
    $file = getSettingsFile();
    if (!is_dir(dirname($file)) && !mkdir(dirname($file), 0775, true) && !is_dir(dirname($file))) { return false; }
    $encoded = json_encode($valid, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    return $encoded !== false && file_put_contents($file, $encoded . PHP_EOL, LOCK_EX) !== false;
}
