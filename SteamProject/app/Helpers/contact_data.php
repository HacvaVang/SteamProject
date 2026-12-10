<?php
/** Customer inquiries; MySQL preferred, JSON fallback for local preview. */
require_once __DIR__ . '/settings_data.php';

function contactStatuses(): array
{
    return ['unread' => 'Chưa đọc', 'read' => 'Đã đọc', 'replied' => 'Đã phản hồi'];
}
function getContactsFile(): string { return dirname(__DIR__) . '/Data/contacts.json'; }
function normalizeContactRecord(array $row): array
{
    $row['name'] = (string) ($row['name'] ?? '');
    $row['email'] = (string) ($row['email'] ?? '');
    $row['phone'] = (string) ($row['phone'] ?? '');
    $row['subject'] = (string) ($row['subject'] ?? '');
    $row['message'] = (string) ($row['message'] ?? '');
    $row['status'] = isset(contactStatuses()[$row['status'] ?? '']) ? $row['status'] : 'unread';
    $row['date'] = (string) ($row['date'] ?? $row['created_at'] ?? $row['created'] ?? '');
    return $row;
}
function getContacts(): array
{
    $db = siteContentDatabase();
    if ($db) {
        try {
            $rows = [];
            foreach ($db->query('SELECT id, name, email, phone, subject, message, status, created_at AS `date` FROM site_contact_messages ORDER BY id DESC') as $row) {
                $rows[(int) $row['id']] = normalizeContactRecord($row);
            }
            return $rows;
        } catch (Throwable $exception) { error_log('[site-content] Contact read: ' . $exception->getMessage()); return []; }
    }
    $file = getContactsFile();
    if (!is_file($file)) { return []; }
    $decoded = json_decode((string) file_get_contents($file), true);
    $rows = [];
    foreach (is_array($decoded) ? $decoded : [] as $key => $entry) {
        if (is_array($entry) && ctype_digit((string) $key)) { $rows[(int) $key] = normalizeContactRecord($entry); }
    }
    return $rows;
}
function updateContactsJson(callable $change): bool
{
    $file = getContactsFile();
    if (!is_dir(dirname($file)) && !mkdir(dirname($file), 0775, true) && !is_dir(dirname($file))) { return false; }
    $fp = fopen($file, 'c+');
    if (!$fp) { return false; }
    try {
        if (!flock($fp, LOCK_EX)) { return false; }
        rewind($fp);
        $data = json_decode((string) stream_get_contents($fp), true);
        if (!is_array($data)) { $data = []; }
        $updated = $change($data);
        if ($updated === false) { return false; }
        $encoded = json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        if ($encoded === false) { return false; }
        rewind($fp);
        if (!ftruncate($fp, 0)) { return false; }
        $written = fwrite($fp, $encoded . PHP_EOL);
        fflush($fp);
        return $written !== false;
    } finally { flock($fp, LOCK_UN); fclose($fp); }
}
function saveContacts(array $data): bool
{
    $db = siteContentDatabase();
    if ($db) {
        try {
            $db->beginTransaction();
            $db->exec('DELETE FROM site_contact_messages');
            $stmt = $db->prepare('INSERT INTO site_contact_messages (id, name, email, phone, subject, message, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)');
            foreach ($data as $id => $c) {
                $c = normalizeContactRecord($c);
                $stmt->execute([(int) $id, $c['name'], $c['email'], $c['phone'], $c['subject'], $c['message'], $c['status'], $c['date'] ?: date('Y-m-d H:i:s')]);
            }
            $db->commit(); return true;
        } catch (Throwable $exception) {
            if ($db->inTransaction()) { $db->rollBack(); }
            error_log('[site-content] Contact write: ' . $exception->getMessage()); return false;
        }
    }
    return updateContactsJson(static function (&$all) use ($data) { $all = $data; return true; });
}
function addContact(array $c): bool
{
    $db = siteContentDatabase();
    if ($db) {
        try {
            $stmt = $db->prepare('INSERT INTO site_contact_messages (name,email,phone,subject,message,status) VALUES (:name,:email,:phone,:subject,:message,\'unread\')');
            return $stmt->execute([':name' => $c['name'], ':email' => $c['email'], ':phone' => $c['phone'], ':subject' => $c['subject'], ':message' => $c['message']]);
        } catch (Throwable $exception) { error_log('[site-content] Add contact: ' . $exception->getMessage()); return false; }
    }
    return updateContactsJson(static function (&$all) use ($c) {
        $id = $all ? max(array_map('intval', array_keys($all))) + 1 : 1;
        $all[$id] = normalizeContactRecord($c + ['status' => 'unread', 'date' => date('Y-m-d H:i:s')]);
        return true;
    });
}
function findContact(int $id): ?array
{
    if ($id <= 0) { return null; }
    $db = siteContentDatabase();
    if ($db) {
        $stmt = $db->prepare('SELECT id,name,email,phone,subject,message,status,created_at AS `date` FROM site_contact_messages WHERE id=:id');
        $stmt->execute([':id' => $id]);
        $row = $stmt->fetch();
        return is_array($row) ? normalizeContactRecord($row) : null;
    }
    return getContacts()[$id] ?? null;
}
function updateContactStatus(int $id, string $status): bool
{
    if ($id <= 0 || !isset(contactStatuses()[$status])) { return false; }
    $db = siteContentDatabase();
    if ($db) {
        $stmt = $db->prepare('UPDATE site_contact_messages SET status=:status WHERE id=:id');
        return $stmt->execute([':status' => $status, ':id' => $id]) && $stmt->rowCount() > 0;
    }
    return updateContactsJson(static function (&$data) use ($id, $status) {
        if (!isset($data[$id])) { return false; }
        $data[$id]['status'] = $status; return true;
    });
}
function deleteContact(int $id): bool
{
    if ($id <= 0) { return false; }
    $db = siteContentDatabase();
    if ($db) {
        $stmt = $db->prepare('DELETE FROM site_contact_messages WHERE id=:id');
        return $stmt->execute([':id' => $id]) && $stmt->rowCount() > 0;
    }
    return updateContactsJson(static function (&$data) use ($id) {
        if (!isset($data[$id])) { return false; }
        unset($data[$id]); return true;
    });
}
function contactCounts(): array
{
    $totals = ['all' => 0, 'unread' => 0, 'read' => 0, 'replied' => 0];
    $db = siteContentDatabase();
    if ($db) {
        foreach ($db->query('SELECT status,COUNT(*) AS total FROM site_contact_messages GROUP BY status') as $r) {
            $status = (string) $r['status'];
            if (isset($totals[$status])) { $totals[$status] = (int) $r['total']; $totals['all'] += (int) $r['total']; }
        }
    } else {
        foreach (getContacts() as $c) { $totals['all']++; $totals[$c['status']]++; }
    }
    return $totals;
}
function contactList(string $status, string $search, int $page, int $perPage = 8): array
{
    $perPage = max(1, min(50, $perPage));
    $search = trim(mb_substr($search, 0, 100));
    $db = siteContentDatabase();
    if ($db) {
        $where = [];
        $params = [];
        if (isset(contactStatuses()[$status])) { $where[] = 'status = :status'; $params[':status'] = $status; }
        if ($search !== '') {
            $where[] = '(name LIKE :q1 OR email LIKE :q2 OR subject LIKE :q3)';
            $pattern = '%' . str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $search) . '%';
            $params[':q1'] = $pattern; $params[':q2'] = $pattern; $params[':q3'] = $pattern;
        }
        $whereSql = $where ? ' WHERE ' . implode(' AND ', $where) : '';
        $count = $db->prepare('SELECT COUNT(*) FROM site_contact_messages' . $whereSql);
        $count->execute($params);
        $total = (int) $count->fetchColumn();
        $pages = max(1, (int) ceil($total / $perPage));
        $page = min(max(1, $page), $pages);
        $stmt = $db->prepare('SELECT id,name,email,phone,subject,message,status,created_at AS `date` FROM site_contact_messages' . $whereSql . ' ORDER BY id DESC LIMIT :lim OFFSET :offset');
        foreach ($params as $name => $value) { $stmt->bindValue($name, $value); }
        $stmt->bindValue(':lim', $perPage, PDO::PARAM_INT);
        $stmt->bindValue(':offset', ($page - 1) * $perPage, PDO::PARAM_INT);
        $stmt->execute();
        $rows = [];
        foreach ($stmt->fetchAll() as $r) { $rows[(int) $r['id']] = normalizeContactRecord($r); }
        return ['rows' => $rows, 'total' => $total, 'page' => $page, 'pages' => $pages];
    }
    $all = getContacts(); krsort($all);
    $rows = array_filter($all, static function ($r) use ($status, $search) {
        return ($status === 'all' || $r['status'] === $status)
            && ($search === '' || mb_stripos($r['name'] . ' ' . $r['email'] . ' ' . $r['subject'], $search) !== false);
    });
    $total = count($rows); $pages = max(1, (int) ceil($total / $perPage)); $page = min(max(1, $page), $pages);
    return ['rows' => array_slice($rows, ($page - 1) * $perPage, $perPage, true), 'total' => $total, 'page' => $page, 'pages' => $pages];
}
