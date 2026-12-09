<?php
require_once __DIR__ . '/functions.php';
require_once dirname(__DIR__, 2) . '/database/game_store_database/database/db_connect.php';

function faqDb(): PDO
{
    return getAppDatabaseConnection();
}

function getFaqData(): array
{
    $rows = faqDb()->query('SELECT id, title, category, body_json, updated_at FROM faq_articles ORDER BY id')->fetchAll();
    $faqs = [];
    $categories = ['Account', 'Purchases & Refunds', 'Steam Client', 'Community'];
    foreach ($rows as $row) {
        $id = (int) $row['id'];
        $category = (string) $row['category'];
        $faqs[$id] = ['title' => $row['title'], 'cat' => $category,
            'body' => json_decode($row['body_json'], true) ?: [], 'updated' => $row['updated_at']];
        if (!in_array($category, $categories, true)) { $categories[] = $category; }
    }
    return ['faqs' => $faqs, 'categories' => $categories];
}

function saveFaqData(array $data): bool
{
    $db = faqDb();
    try {
        $db->beginTransaction();
        $exists = $db->query('SELECT id FROM faq_articles')->fetchAll(PDO::FETCH_COLUMN);
        $keep = [];
        $insert = $db->prepare('INSERT INTO faq_articles (title, category, body_json) VALUES (?, ?, ?)');
        $update = $db->prepare('UPDATE faq_articles SET title = ?, category = ?, body_json = ? WHERE id = ?');
        foreach (($data['faqs'] ?? []) as $id => $faq) {
            $body = json_encode($faq['body'] ?? [], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
            if ($body === false) { throw new RuntimeException('Invalid FAQ body.'); }
            $params = [(string) $faq['title'], (string) $faq['cat'], $body];
            if (in_array((int) $id, array_map('intval', $exists), true)) {
                $update->execute([...$params, (int) $id]); $keep[] = (int) $id;
            } else {
                $insert->execute($params); $keep[] = (int) $db->lastInsertId();
            }
        }
        $delete = $db->prepare('DELETE FROM faq_articles WHERE id = ?');
        foreach ($exists as $id) { if (!in_array((int) $id, $keep, true)) { $delete->execute([(int) $id]); } }
        $db->commit();
        return true;
    } catch (Throwable $error) {
        if ($db->inTransaction()) { $db->rollBack(); }
        error_log('FAQ database save failed: ' . $error->getMessage());
        return false;
    }
}

function faqBodyToText(array $blocks): string
{
    $out = [];
    foreach ($blocks as $b) {
        if (isset($b['h'])) { $out[] = '# ' . $b['h']; }
        elseif (isset($b['p'])) { $out[] = $b['p']; }
        elseif (isset($b['ul'])) { $out[] = implode("\n", array_map(fn($i) => '- ' . $i, $b['ul'])); }
        elseif (isset($b['ol'])) { $lines = []; foreach (array_values($b['ol']) as $n => $i) { $lines[] = ($n + 1) . '. ' . $i; } $out[] = implode("\n", $lines); }
    }
    return implode("\n\n", $out);
}

function faqTextToBody(string $text): array
{
    $blocks = []; $type = null; $buf = [];
    $flush = function () use (&$blocks, &$type, &$buf) {
        if ($type === 'p') { $blocks[] = ['p' => implode(' ', $buf)]; }
        elseif ($type !== null) { $blocks[] = [$type => $buf]; }
        $type = null; $buf = [];
    };
    foreach (explode("\n", str_replace("\r", '', $text)) as $line) {
        $line = trim($line); if ($line === '') { $flush(); continue; }
        if (preg_match('/^#\s+(.+)$/', $line, $m)) { $flush(); $blocks[] = ['h' => $m[1]]; continue; }
        if (preg_match('/^-\s+(.+)$/', $line, $m)) { $kind = 'ul'; }
        elseif (preg_match('/^\d+\.\s+(.+)$/', $line, $m)) { $kind = 'ol'; }
        else { $kind = 'p'; $m = [1 => $line]; }
        if ($type !== $kind) { $flush(); $type = $kind; }
        $buf[] = $m[1];
    }
    $flush(); return $blocks;
}
