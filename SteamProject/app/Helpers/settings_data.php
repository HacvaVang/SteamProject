<?php
/* Thông tin chung của website (logo, sđt, địa chỉ...). Lưu ở app/Data/settings.json.
   Sau này thay bằng bảng settings trong MySQL. */
require_once __DIR__ . '/functions.php';

function getSettingsFile(): string
{
    return dirname(__DIR__) . '/Data/settings.json';
}

function defaultSettings(): array
{
    return [
        'site_name'     => 'Steam Project',
        'logo'          => '/public/assets/images/utils/logo_steam.svg',
        'hero_image'    => '',
        'hero_title'    => 'Welcome to Steam',
        'hero_subtitle' => 'Khám phá, mua và chơi hàng ngàn tựa game.',
        'intro'         => 'Nền tảng khám phá và mua game được xây dựng cho bài tập lớn Lập trình web.',
        'phone'         => '0123456789',
        'email'         => 'support@steamproject.local',
        'address'       => '268 Lý Thường Kiệt, Quận 10, TP.HCM',
        'open_hours'    => 'Thứ 2 - Thứ 6: 8:00 - 17:00',
        'facebook'      => '',
        'footer_text'   => '© 2026 SteamProject. Educational project.',
    ];
}

function getSettings(): array
{
    $file  = getSettingsFile();
    $saved = [];
    if (is_file($file)) {
        $decoded = json_decode((string) file_get_contents($file), true);
        if (is_array($decoded)) {
            $saved = $decoded;
        }
    }
    return array_merge(defaultSettings(), $saved);   // thiếu key nào thì lấy mặc định
}

function saveSettings(array $data): bool
{
    $file = getSettingsFile();
    $dir  = dirname($file);
    if (!is_dir($dir) && !mkdir($dir, 0775, true) && !is_dir($dir)) {
        return false;
    }
    $json = json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    return $json !== false && file_put_contents($file, $json . PHP_EOL, LOCK_EX) !== false;
}