<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/admin_ui.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';

$styles  = ['/public/assets/css/admin.css'];
$scripts = ['/public/assets/js/admin.js'];

$adminPage    = 'qa';
$adminCrumb   = ['Q&A'];
$adminHeading = 'Kiểm duyệt Q&A';
$adminActions = [
    ['Xem trang Q&A', '/qa', false],
    ['Mở Store', '/products', true],
];

$notices = [
    'approved' => 'Đã duyệt và hiển thị công khai.',
    'rejected' => 'Đã từ chối / gỡ bài.',
    'deleted'  => 'Đã xóa.',
];
?>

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
                    <?= e($label) ?> <span><?= (int) $statusCounts[$key] ?></span>
                </a>
            <?php endforeach; ?>
        </nav>

        <div class="adminPanelHeader adminCatalogHeader">
            <div>
                <h2 class="adminFormHeading">Câu hỏi (<?= $questionTotal ?>)</h2>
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
        <?php $pagination = $questionPagination; require __DIR__ . '/../../partials/pagination.php'; ?>
    </section>
    <!-- Answers -->
    <section class="adminCatalogPanel" aria-label="Câu trả lời">
        <div class="adminPanelHeader adminCatalogHeader">
            <div>
                <h2 class="adminFormHeading">Câu trả lời (<?= $answerTotal ?>)</h2>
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
        <?php $pagination = $answerPagination; require __DIR__ . '/../../partials/pagination.php'; ?>
    </section>
