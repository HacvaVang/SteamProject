<?php
require_once __DIR__ . '/../../../Helpers/product_data.php';   // isAdminUser()
require_once __DIR__ . '/../../../Helpers/functions.php';
if (!isAdminUser($_SESSION['user'] ?? null)) {
    http_response_code(403);
    require __DIR__ . '/../partials/locked.php';
    return;
}
require_once __DIR__ . '/../../../Helpers/admin_ui.php';
require_once __DIR__ . '/../../../Helpers/qa_data.php';

$styles  = ['/public/assets/css/admin.css'];
$scripts = ['/public/assets/js/admin.js'];

$adminPage    = 'qa';
$adminCrumb   = ['Q&A'];
$adminHeading = 'Kiểm duyệt Q&A';
$adminActions = [
    ['Xem trang Q&A', '/app/Views/qa/index.php', false],
    ['Mở Store', '/products', true],
];

$data        = getQaData();
$sessionUser = $currentUser ?? ($_SESSION['user'] ?? null);
$isAdmin     = isAdminUser($sessionUser);

$statuses = ['pending' => 'Chờ duyệt', 'approved' => 'Đã duyệt', 'rejected' => 'Đã từ chối'];
$tab = $_GET['status'] ?? 'pending';
if (!isset($statuses[$tab])) { $tab = 'pending'; }

/* ---- Handle a moderation action, then redirect back (POST/redirect/GET) ---- */
if ($isAdmin && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = (string) ($_POST['action'] ?? '');
    $qid    = (int) ($_POST['qid'] ?? 0);
    $aid    = (int) ($_POST['aid'] ?? 0);          // 0 = the action targets the question itself
    $back   = (string) ($_POST['tab'] ?? 'pending');
    if (!isset($statuses[$back])) { $back = 'pending'; }

    $newStatus = ['approve' => 'approved', 'reject' => 'rejected'][$action] ?? null;
    $done = false;

    if (isset($data[$qid]) && ($newStatus !== null || $action === 'delete')) {
        if ($aid === 0) {
            if ($action === 'delete') { unset($data[$qid]); }   // also removes its answers
            else { $data[$qid]['status'] = $newStatus; }
            $done = true;
        } else {
            foreach ($data[$qid]['answers'] as $i => $a) {
                if ((int) ($a['id'] ?? 0) !== $aid) { continue; }
                if ($action === 'delete') { unset($data[$qid]['answers'][$i]); }
                else { $data[$qid]['answers'][$i]['status'] = $newStatus; }
                $data[$qid]['answers'] = array_values($data[$qid]['answers']);
                $done = true;
                break;
            }
        }
    }

    $msg = ($done && saveQaData($data)) ? ($action === 'delete' ? 'deleted' : $newStatus) : 'error';

    /* Return to the detail page if the action came from there (unless the question was deleted). */
    if (($_POST['from'] ?? '') === 'detail' && isset($data[$qid])) {
        $url = BASE_URL . '/admin/qa/detail?id=' . $qid . '&msg=' . $msg;
    } else {
        $url = BASE_URL . '/admin/qa?status=' . $back . '&msg=' . $msg;
    }
    header('Location: ' . $url);
    exit;
}

$notices = [
    'approved' => 'Đã duyệt và hiển thị công khai.',
    'rejected' => 'Đã từ chối / gỡ bài.',
    'deleted'  => 'Đã xóa.',
];
$msg = (string) ($_GET['msg'] ?? '');

/* ---- Build the lists for the current tab ---- */
$questions = array_filter($data, function ($q) use ($tab) { return $q['status'] === $tab; });

$answers = [];
$totalAnswers = 0;
foreach ($data as $qid => $q) {
    foreach ($q['answers'] as $a) {
        $totalAnswers++;
        if ($a['status'] === $tab) {
            $answers[] = ['qid' => $qid, 'question' => $q, 'answer' => $a];
        }
    }
}

function qa_count($data, $status) {
    $n = 0;
    foreach ($data as $q) {
        if ($q['status'] === $status) { $n++; }
        foreach ($q['answers'] as $a) {
            if ($a['status'] === $status) { $n++; }
        }
    }
    return $n;
}

$stats = [
    ['label' => 'Chờ duyệt',   'value' => qa_count($data, 'pending'),  'note' => 'Câu hỏi và trả lời mới',  'tone' => 'Orange', 'icon' => 'clock'],
    ['label' => 'Đã duyệt',    'value' => qa_count($data, 'approved'), 'note' => 'Đang hiển thị công khai', 'tone' => 'Green',  'icon' => 'check'],
    ['label' => 'Đã từ chối',  'value' => qa_count($data, 'rejected'), 'note' => 'Đã bị ẩn',                'tone' => 'Red',    'icon' => 'x'],
    ['label' => 'Câu trả lời', 'value' => $totalAnswers,               'note' => 'Tổng số trong hệ thống',  'tone' => 'Blue',   'icon' => 'chat'],
];
?>

<?php if (!$isAdmin): ?>

    <?php require __DIR__ . '/../partials/locked.php'; ?>

<?php else: ?>

    <?php if (isset($notices[$msg])): ?>
        <div class="adminAlertSuccess" role="status"><?= e($notices[$msg]) ?></div>
    <?php elseif ($msg === 'error'): ?>
        <div class="adminAlertError" role="alert">Không thể hoàn tất thao tác.</div>
    <?php endif; ?>

    <?php require __DIR__ . '/../partials/stats.php'; ?>

    <!-- Questions -->
    <section class="adminCatalogPanel" aria-label="Câu hỏi">
        <nav class="adminCommerceTabs" aria-label="Lọc theo trạng thái">
            <?php foreach ($statuses as $key => $label): ?>
                <a href="?status=<?= $key ?>" class="<?= $tab === $key ? 'is-active' : '' ?>">
                    <?= e($label) ?> <span><?= qa_count($data, $key) ?></span>
                </a>
            <?php endforeach; ?>
        </nav>

        <div class="adminPanelHeader adminCatalogHeader">
            <div>
                <h2 class="adminFormHeading">Câu hỏi (<?= count($questions) ?>)</h2>
                <p>Câu hỏi ở trạng thái "<?= e($statuses[$tab]) ?>".</p>
            </div>
        </div>

        <div class="adminTableWrap">
            <table class="adminTable">
                <thead>
                    <tr><th>Câu hỏi</th><th>Trả lời</th><th>Trạng thái</th><th></th></tr>
                </thead>
                <tbody>
                    <?php foreach ($questions as $qid => $q): ?>
                        <tr class="adminProductRow">
                            <td class="adminCell1">
                                <a class="adminCellTitle" href="<?= e(BASE_URL) ?>/admin/qa/detail?id=<?= (int) $qid ?>"><?= e($q['title']) ?></a>
                                <span class="adminCellMeta"><?= e($q['author']) ?> &middot; <?= e(format_date($q['date'])) ?></span>
                                <p class="adminBodyText"><?= e($q['body']) ?></p>
                                <?php if ($q['tags']): ?>
                                    <div class="adminProductTags">
                                        <?php foreach ($q['tags'] as $t): ?><span><?= e($t) ?></span><?php endforeach; ?>
                                    </div>
                                <?php endif; ?>
                            </td>
                            <td class="adminCell2"><?= count($q['answers']) ?></td>
                            <td class="adminCell3"><?= qaStatusPill($q['status']) ?></td>
                            <td class="adminCell4"><div class="adminRowActions"><?php qa_actions($q['status'], $qid, 0, $tab); ?></div></td>
                        </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
            <?php if (!$questions): ?>
                <p class="adminEmptyState">Không có câu hỏi nào.</p>
            <?php endif; ?>
        </div>
    </section>

    <!-- Answers -->
    <section class="adminCatalogPanel" aria-label="Câu trả lời">
        <div class="adminPanelHeader adminCatalogHeader">
            <div>
                <h2 class="adminFormHeading">Câu trả lời (<?= count($answers) ?>)</h2>
                <p>Câu trả lời ở trạng thái "<?= e($statuses[$tab]) ?>".</p>
            </div>
        </div>

        <div class="adminTableWrap">
            <table class="adminTable">
                <thead>
                    <tr><th>Câu trả lời</th><th>Bình chọn</th><th>Trạng thái</th><th></th></tr>
                </thead>
                <tbody>
                    <?php foreach ($answers as $row): $a = $row['answer']; ?>
                        <tr class="adminProductRow">
                            <td class="adminCell1">
                                <span class="adminCellMeta">
                                    Trong: <a class="adminCellLink" href="<?= e(BASE_URL) ?>/admin/qa/detail?id=<?= (int) $row['qid'] ?>"><?= e($row['question']['title']) ?></a>
                                </span>
                                <span class="adminCellTitle"><?= e($a['author']) ?></span>
                                <span class="adminCellMeta"><?= e(format_date($a['date'])) ?></span>
                                <p class="adminBodyText"><?= e($a['body']) ?></p>
                            </td>
                            <td class="adminCell2"><?= (int) $a['votes'] ?></td>
                            <td class="adminCell3"><?= qaStatusPill($a['status']) ?></td>
                            <td class="adminCell4"><div class="adminRowActions"><?php qa_actions($a['status'], $row['qid'], $a['id'] ?? 0, $tab); ?></div></td>
                        </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
            <?php if (!$answers): ?>
                <p class="adminEmptyState">Không có câu trả lời nào.</p>
            <?php endif; ?>
        </div>
    </section>

<?php endif; ?>
