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

$styles  = ['/public/assets/css/admin-products.css'];
$scripts = ['/public/assets/js/admin.js'];

$data        = getQaData();
$sessionUser = $currentUser ?? ($_SESSION['user'] ?? null);
$isAdmin     = isAdminUser($sessionUser);

$id = (int) ($_GET['id'] ?? 0);
$q  = $data[$id] ?? null;

$adminPage    = 'qa';
$adminCrumb   = ['Q&A', 'Câu hỏi #' . $id];
$adminHeading = 'Chi tiết câu hỏi';
$adminActions = [['← Danh sách kiểm duyệt', '/admin/qa', false]];
if ($q && $q['status'] === 'approved') {
    $adminActions[] = ['Xem trang công khai', '/app/Views/qa/detail.php?id=' . $id, true];
}

$notices = [
    'approved' => 'Đã duyệt và hiển thị công khai.',
    'rejected' => 'Đã từ chối / gỡ bài.',
    'deleted'  => 'Đã xóa.',
];
$msg = (string) ($_GET['msg'] ?? '');

if ($isAdmin && !$q) { http_response_code(404); }
?>

<?php if (!$isAdmin): ?>

    <?php require __DIR__ . '/../partials/locked.php'; ?>

<?php elseif (!$q): ?>

    <section class="adminCard">
        <h2 class="adminFormHeading">Không tìm thấy câu hỏi</h2>
        <p class="adminCardMeta">Câu hỏi có thể đã bị xóa.</p>
        <div class="adminFormFooter">
            <span></span>
            <a class="adminButton adminButtonPrimary" href="<?= e(BASE_URL) ?>/admin/qa">Về trang kiểm duyệt</a>
        </div>
    </section>

<?php else: ?>

    <?php if (isset($notices[$msg])): ?>
        <div class="adminAlertSuccess" role="status"><?= e($notices[$msg]) ?></div>
    <?php elseif ($msg === 'error'): ?>
        <div class="adminAlertError" role="alert">Không thể hoàn tất thao tác.</div>
    <?php endif; ?>

    <!-- Question -->
    <section class="adminCard">
        <div class="adminCardTitle">
            <h2 class="adminFormHeading"><?= e($q['title']) ?></h2>
            <?= qaStatusPill($q['status']) ?>
        </div>
        <p class="adminCardMeta">
            <?= e($q['author']) ?> &middot; <?= e(format_date($q['date'])) ?>
            &middot; <?= (int) $q['views'] ?> lượt xem &middot; <?= (int) $q['votes'] ?> bình chọn
        </p>
        <p class="adminBodyText"><?= e($q['body']) ?></p>
        <?php if ($q['tags']): ?>
            <div class="adminProductTags">
                <?php foreach ($q['tags'] as $t): ?><span><?= e($t) ?></span><?php endforeach; ?>
            </div>
        <?php endif; ?>

        <div class="adminFormFooter">
            <span class="adminFormHint">Xóa câu hỏi sẽ xóa luôn toàn bộ câu trả lời.</span>
            <div class="adminRowActions"><?php qa_actions($q['status'], $id, 0, $q['status'], 'detail'); ?></div>
        </div>
    </section>

    <!-- Answers (all statuses) -->
    <section class="adminCatalogPanel" aria-label="Câu trả lời">
        <div class="adminPanelHeader adminCatalogHeader">
            <div>
                <h2 class="adminFormHeading">Câu trả lời (<?= count($q['answers']) ?>)</h2>
                <p>Hiển thị mọi trạng thái để bạn kiểm duyệt cả luồng thảo luận.</p>
            </div>
        </div>

        <div class="adminTableWrap">
            <table class="adminTable">
                <thead>
                    <tr><th>Câu trả lời</th><th>Bình chọn</th><th>Trạng thái</th><th></th></tr>
                </thead>
                <tbody>
                    <?php foreach ($q['answers'] as $a): ?>
                        <tr class="adminProductRow">
                            <td class="adminCellMain">
                                <span class="adminCellTitle"><?= e($a['author']) ?></span>
                                <?php if (!empty($a['accepted'])): ?><span class="adminStatusPill is-completed">Được chấp nhận</span><?php endif; ?>
                                <span class="adminCellMeta"><?= e(format_date($a['date'])) ?></span>
                                <p class="adminBodyText"><?= e($a['body']) ?></p>
                            </td>
                            <td><?= (int) $a['votes'] ?></td>
                            <td><?= qaStatusPill($a['status']) ?></td>
                            <td><div class="adminRowActions"><?php qa_actions($a['status'], $id, $a['id'] ?? 0, $q['status'], 'detail'); ?></div></td>
                        </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
            <?php if (!$q['answers']): ?>
                <p class="adminEmptyState">Câu hỏi này chưa có câu trả lời.</p>
            <?php endif; ?>
        </div>
    </section>

<?php endif; ?>
