<?php
require_once __DIR__ . '/functions.php';
require_once dirname(__DIR__, 2) . '/database/game_store_database/database/db_connect.php';

function qaDb(): PDO
{
    return getAppDatabaseConnection();
}

function getQaData(): array
{
    $db = qaDb();
    $questions = $db->query('SELECT * FROM qa_questions ORDER BY id')->fetchAll();
    $answers = $db->query('SELECT * FROM qa_answers ORDER BY id')->fetchAll();
    $data = [];
    foreach ($questions as $q) {
        $id = (int) $q['id'];
        $data[$id] = ['title' => $q['title'], 'body' => $q['body'], 'author' => $q['author'],
            'date' => $q['created_at'], 'views' => (int) $q['views'], 'votes' => (int) $q['votes'],
            'tags' => json_decode($q['tags_json'], true) ?: [], 'status' => $q['status'], 'answers' => []];
    }
    foreach ($answers as $a) {
        $qid = (int) $a['question_id'];
        if (!isset($data[$qid])) { continue; }
        $data[$qid]['answers'][] = ['id' => (int) $a['id'], 'body' => $a['body'], 'author' => $a['author'],
            'date' => $a['created_at'], 'votes' => (int) $a['votes'], 'accepted' => (bool) $a['accepted'], 'status' => $a['status']];
    }
    return $data;
}

function saveQaData(array $data): bool
{
    $db = qaDb();
    try {
        $db->beginTransaction();
        $db->exec('DELETE FROM qa_answers');
        $db->exec('DELETE FROM qa_questions');
        $qInsert = $db->prepare('INSERT INTO qa_questions (id,title,body,author,created_at,views,votes,tags_json,status) VALUES (?,?,?,?,?,?,?,?,?)');
        $aInsert = $db->prepare('INSERT INTO qa_answers (id,question_id,body,author,created_at,votes,accepted,status) VALUES (?,?,?,?,?,?,?,?)');
        foreach ($data as $qid => $q) {
            $qInsert->execute([(int) $qid, $q['title'], $q['body'], $q['author'], $q['date'], (int) ($q['views'] ?? 0),
                (int) ($q['votes'] ?? 0), json_encode($q['tags'] ?? [], JSON_UNESCAPED_UNICODE), $q['status']]);
            foreach ($q['answers'] ?? [] as $a) {
                $aInsert->execute([(int) ($a['id'] ?? 0), (int) $qid, $a['body'], $a['author'], $a['date'],
                    (int) ($a['votes'] ?? 0), !empty($a['accepted']) ? 1 : 0, $a['status']]);
            }
        }
        $db->commit(); return true;
    } catch (Throwable $error) {
        if ($db->inTransaction()) { $db->rollBack(); }
        error_log('Q&A database save failed: ' . $error->getMessage()); return false;
    }
}

function qaStatusLabel(string $status): string
{
    return ['pending' => 'Chờ duyệt', 'approved' => 'Đã duyệt', 'rejected' => 'Đã từ chối'][$status] ?? $status;
}
function qaStatusPill(string $status): string
{
    $class = ['pending' => 'is-pending', 'approved' => 'is-completed', 'rejected' => 'is-cancelled'][$status] ?? 'is-neutral';
    return '<span class="adminStatusPill ' . $class . '">' . e(qaStatusLabel($status)) . '</span>';
}
function qa_actions($status, $qid, $aid, $tab, $from = 'list')
{
    $buttons = [];
    if ($status !== 'approved') { $buttons[] = ['approve', 'Duyệt', 'adminButtonPrimary']; }
    if ($status !== 'rejected') { $buttons[] = ['reject', $status === 'approved' ? 'Gỡ bài' : 'Từ chối', 'adminButtonSecondary']; }
    $buttons[] = ['delete', 'Xóa', 'adminButtonDanger'];
    $warn = (int) $aid === 0 ? 'Xóa câu hỏi này và toàn bộ câu trả lời?' : 'Xóa câu trả lời này?';
    foreach ($buttons as $b) {
        $confirm = $b[0] === 'delete' ? ' data-confirm="' . e($warn) . '"' : '';
        echo '<form method="POST" action="' . e(BASE_URL) . '/admin/qa" class="inlineDeleteForm"' . $confirm . '>'
           . '<input type="hidden" name="action" value="' . $b[0] . '"><input type="hidden" name="qid" value="' . (int) $qid . '">'
           . '<input type="hidden" name="aid" value="' . (int) $aid . '"><input type="hidden" name="tab" value="' . e($tab) . '">'
           . '<input type="hidden" name="from" value="' . e($from) . '"><button type="submit" class="adminButton adminButtonSmall ' . $b[2] . '">' . $b[1] . '</button></form>';
    }
}
