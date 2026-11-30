<?php
/* Liên hệ của khách. Lưu ở app/Data/contacts.json (key = id).
   status: unread (chưa đọc), read (đã đọc), replied (đã phản hồi) */
require_once __DIR__ . '/functions.php';

function contactStatuses(): array
{
    return ['unread' => 'Chưa đọc', 'read' => 'Đã đọc', 'replied' => 'Đã phản hồi'];
}

function getContactsFile(): string
{
    return dirname(__DIR__) . '/Data/contacts.json';
}

function getContacts(): array
{
    $file = getContactsFile();
    if (is_file($file)) {
        $decoded = json_decode((string) file_get_contents($file), true);
        if (is_array($decoded)) {
            return $decoded;
        }
    }
    return [];
}

function saveContacts(array $data): bool
{
    $file = getContactsFile();
    $dir  = dirname($file);
    if (!is_dir($dir) && !mkdir($dir, 0775, true) && !is_dir($dir)) {
        return false;
    }
    $json = json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    return $json !== false && file_put_contents($file, $json . PHP_EOL, LOCK_EX) !== false;
}

// Khách gửi liên hệ mới -> thêm vào file
function addContact(array $c): bool
{
    $all = getContacts();
    $id  = $all ? max(array_keys($all)) + 1 : 1;
    $all[$id] = [
        'name'    => $c['name'],
        'email'   => $c['email'],
        'phone'   => $c['phone'],
        'subject' => $c['subject'],
        'message' => $c['message'],
        'date'    => date('Y-m-d H:i'),
        'status'  => 'unread',
    ];
    return saveContacts($all);
}