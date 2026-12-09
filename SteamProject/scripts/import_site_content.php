<?php
/** Run ONLY after importing database/site_content.sql; reruns skip existing IDs/keys. */
if (PHP_SAPI !== 'cli') { http_response_code(403); exit('CLI only'); }
require_once dirname(__DIR__) . '/database/game_store_database/database/db_connect.php';
$db = getAppDatabaseConnection();
$db->query('SELECT 1 FROM member1_contacts LIMIT 1');
$db->query('SELECT 1 FROM member1_site_settings LIMIT 1');
$settingsFile = dirname(__DIR__) . '/app/Data/settings.json';
$contactsFile = dirname(__DIR__) . '/app/Data/contacts.json';
$settings = is_file($settingsFile) ? json_decode((string) file_get_contents($settingsFile), true) : [];
$contacts = is_file($contactsFile) ? json_decode((string) file_get_contents($contactsFile), true) : [];
$settings = is_array($settings) ? $settings : [];
$contacts = is_array($contacts) ? $contacts : [];
if (!isset($settings['hero_subtitle']) && isset($settings['slogan'])) { $settings['hero_subtitle'] = $settings['slogan']; }
if (!isset($settings['hero_image']) && isset($settings['banner'])) { $settings['hero_image'] = $settings['banner']; }
if (!isset($settings['open_hours']) && isset($settings['work_hours'])) { $settings['open_hours'] = $settings['work_hours']; }
$keys = ['site_name','logo','hero_image','hero_title','hero_subtitle','intro','phone','email','address','open_hours','facebook','footer_text'];
$db->beginTransaction();
try {
    $saveSetting = $db->prepare('INSERT IGNORE INTO member1_site_settings (setting_key,setting_value) VALUES (:k,:v)');
    foreach ($keys as $key) {
        if (isset($settings[$key]) && is_scalar($settings[$key])) { $saveSetting->execute([':k'=>$key, ':v'=>(string) $settings[$key]]); }
    }
    // INSERT IGNORE preserves already-imported records, so running twice won't duplicate old IDs.
    $saveContact = $db->prepare('INSERT IGNORE INTO member1_contacts (id,name,email,phone,subject,message,status,created_at) VALUES (:id,:name,:email,:phone,:subject,:message,:status,:date)');
    $added = 0;
    foreach ($contacts as $id => $c) {
        if (!is_array($c) || !ctype_digit((string) $id)) { continue; }
        $status = in_array($c['status'] ?? '', ['unread','read','replied'], true) ? $c['status'] : 'unread';
        $created = (string) ($c['date'] ?? $c['created'] ?? date('Y-m-d H:i:s'));
        if (preg_match('/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}$/', $created)) { $created .= ':00'; }
        $saveContact->execute([':id'=>(int)$id, ':name'=>(string)($c['name']??''), ':email'=>(string)($c['email']??''),
            ':phone'=>(string)($c['phone']??''), ':subject'=>(string)($c['subject']??''),
            ':message'=>(string)($c['message']??''), ':status'=>$status, ':date'=>$created]);
        $added += $saveContact->rowCount();
    }
    $db->commit();
    echo "Imported $added contacts and ", count($settings), " setting keys.\n";
} catch (Throwable $e) {
    if ($db->inTransaction()) { $db->rollBack(); }
    fwrite(STDERR, "Migration failed: " . $e->getMessage() . "\n"); exit(1);
}
