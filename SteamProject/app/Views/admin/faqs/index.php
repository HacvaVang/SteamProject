<?php
require_once __DIR__ . '/../../../Helpers/product_data.php';   // isAdminUser()
require_once __DIR__ . '/../../../Helpers/functions.php';
if (!isAdminUser($_SESSION['user'] ?? null)) {
    http_response_code(403);
    require __DIR__ . '/../partials/locked.php';
    return;
}
require_once __DIR__ . '/../../../Helpers/admin_ui.php';
require_once __DIR__ . '/../../../Helpers/faq_data.php';

$adminPage    = 'faq';
$adminCrumb   = ['FAQ'];
$adminHeading = 'Quản lý FAQ';
$adminActions = [
    ['Xem trang FAQ', '/app/Views/faq/index.php', false],
    ['Mở Store', '/products', true],
];

$data        = getFaqData();
$categories  = $data['categories'];
$sessionUser = $currentUser ?? ($_SESSION['user'] ?? null);
$isAdmin     = isAdminUser($sessionUser);

$error = '';
$form  = ['id' => 0, 'title' => '', 'cat' => $categories[0], 'body' => ''];

/* ---- Handle add / edit / delete ---- */
if ($isAdmin && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = (string) ($_POST['action'] ?? '');

    if ($action === 'save') {
        $form = [
            'id'    => (int) ($_POST['id'] ?? 0),
            'title' => trim((string) ($_POST['title'] ?? '')),
            'cat'   => (string) ($_POST['cat'] ?? ''),
            'body'  => trim((string) ($_POST['body'] ?? '')),
        ];
        $titleLen = mb_strlen($form['title']);
        $bodyLen  = mb_strlen($form['body']);
        $isEdit   = $form['id'] > 0;

        if ($titleLen < 5 || $titleLen > 150) {
            $error = 'Tiêu đề phải từ 5 đến 150 ký tự.';
        } elseif (!in_array($form['cat'], $categories, true)) {
            $error = 'Vui lòng chọn danh mục hợp lệ.';
        } elseif ($bodyLen < 10 || $bodyLen > 5000) {
            $error = 'Nội dung phải từ 10 đến 5000 ký tự.';
        } elseif ($isEdit && !isset($data['faqs'][$form['id']])) {
            $error = 'Bài viết đang sửa không còn tồn tại.';
        } else {
            $blocks = faqTextToBody($form['body']);

            if (!$blocks) {
                $error = 'Nội dung không được để trống.';
            } else {
                if (!$isEdit) {
                    $form['id'] = $data['faqs'] ? max(array_keys($data['faqs'])) + 1 : 1;
                }
                $data['faqs'][$form['id']] = [
                    'title'   => $form['title'],
                    'cat'     => $form['cat'],
                    'updated' => date('Y-m-d'),
                    'body'    => $blocks,
                ];
                ksort($data['faqs']);

                $msg = saveFaqData($data) ? ($isEdit ? 'saved' : 'created') : 'error';
                header('Location: ' . BASE_URL . '/admin/faqs?msg=' . $msg);
                exit;
            }
        }
    } elseif ($action === 'delete') {
        $delId = (int) ($_POST['id'] ?? 0);
        $msg   = 'error';
        if (isset($data['faqs'][$delId])) {
            unset($data['faqs'][$delId]);
            $msg = saveFaqData($data) ? 'deleted' : 'error';
        }
        header('Location: ' . BASE_URL . '/admin/faqs?msg=' . $msg);
        exit;
    }
}

/* ---- Load an article into the form when editing ---- */
$editId = (int) ($_GET['edit'] ?? 0);
if ($isAdmin && $error === '' && $editId > 0 && isset($data['faqs'][$editId])) {
    $f    = $data['faqs'][$editId];
    $form = ['id' => $editId, 'title' => $f['title'], 'cat' => $f['cat'], 'body' => faqBodyToText($f['body'])];
}

/* ---- Search + stats ---- */
$search  = trim(mb_substr((string) ($_GET['q'] ?? ''), 0, 100));
$visible = array_filter($data['faqs'], function ($f) use ($search) {
    return $search === '' || mb_stripos($f['title'], $search) !== false;
});
$recent = count(array_filter($data['faqs'], function ($f) {
    return strtotime($f['updated']) >= strtotime('-30 days');
}));

$stats = [
    ['label' => 'Tổng bài viết',    'value' => count($data['faqs']), 'note' => 'Bài trong trung tâm hỗ trợ', 'tone' => 'Blue',   'icon' => 'doc'],
    ['label' => 'Danh mục',         'value' => count($categories),   'note' => 'Nhóm câu hỏi',               'tone' => 'Green',  'icon' => 'tag'],
    ['label' => 'Cập nhật gần đây', 'value' => $recent,              'note' => 'Trong 30 ngày qua',          'tone' => 'Orange', 'icon' => 'clock'],
    ['label' => 'Kết quả tìm kiếm', 'value' => count($visible),      'note' => 'Bài phù hợp bộ lọc',         'tone' => 'Purple', 'icon' => 'zoom'],
];

$notices = [
    'created' => 'Đã thêm bài viết.',
    'saved'   => 'Đã lưu thay đổi.',
    'deleted' => 'Đã xóa bài viết.',
];
$msg = (string) ($_GET['msg'] ?? '');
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

    <!-- Add / edit form -->
    <form method="POST" action="<?= e(BASE_URL) ?>/admin/faqs" class="adminProductForm" id="faqForm">
        <input type="hidden" name="action" value="save">
        <input type="hidden" name="id" value="<?= (int) $form['id'] ?>">

        <div class="adminPanelHeader">
            <div>
                <h2 class="adminFormHeading"><?= $form['id'] ? 'Sửa bài viết #' . (int) $form['id'] : 'Thêm bài viết mới' ?></h2>
                <p>Nội dung sẽ hiển thị ở trang FAQ công khai.</p>
            </div>
        </div>

        <?php if ($error !== ''): ?>
            <div class="adminAlertError" role="alert"><?= e($error) ?></div>
        <?php endif; ?>

        <div class="adminFormGrid">
            <div class="adminField">
                <label for="faqTitle">Tiêu đề</label>
                <input id="faqTitle" name="title" type="text" required minlength="5" maxlength="150"
                       value="<?= e($form['title']) ?>">
            </div>

            <div class="adminField">
                <label for="faqCat">Danh mục</label>
                <select id="faqCat" name="cat" required>
                    <?php foreach ($categories as $c): ?>
                        <option value="<?= e($c) ?>"<?= $form['cat'] === $c ? ' selected' : '' ?>><?= e($c) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>

            <div class="adminField adminFieldFull">
                <label for="faqBody">Nội dung</label>
                <textarea id="faqBody" name="body" rows="12" required minlength="10" maxlength="5000" class="adminMono"><?= e($form['body']) ?></textarea>
                <p class="adminFieldNote">
                    Các khối cách nhau một dòng trống. Dòng bắt đầu bằng <code># </code> là tiêu đề,
                    <code>- </code> là gạch đầu dòng, <code>1. </code> là bước đánh số. Còn lại là đoạn văn.
                </p>
            </div>
        </div>

        <div class="adminFormFooter">
            <span class="adminFormHint">Tiêu đề và nội dung là bắt buộc.</span>
            <div class="adminRowActions">
                <?php if ($form['id']): ?>
                    <a class="adminButton adminButtonSecondary" href="<?= e(BASE_URL) ?>/admin/faqs">Hủy sửa</a>
                <?php endif; ?>
                <button type="submit" class="adminButton adminButtonPrimary"><?= $form['id'] ? 'Lưu thay đổi' : 'Thêm bài viết' ?></button>
            </div>
        </div>
    </form>

    <!-- Article list -->
    <section class="adminCatalogPanel" aria-label="Danh sách bài viết">
        <div class="adminPanelHeader adminCatalogHeader">
            <div>
                <h2 class="adminFormHeading">Danh sách bài viết</h2>
                <p>Quản lý nội dung và danh mục của từng bài FAQ.</p>
            </div>
        </div>

        <form method="GET" action="<?= e(BASE_URL) ?>/admin/faqs" class="adminSearchForm" role="search">
            <div class="adminSearchBox">
                <?= adminIcon('search') ?>
                <input type="search" name="q" class="adminSearchInput" value="<?= e($search) ?>" maxlength="100"
                       placeholder="Tìm theo tiêu đề bài viết..." aria-label="Tìm bài viết">
            </div>
            <button type="submit" class="adminButton adminButtonSecondary">Tìm kiếm</button>
        </form>

        <div class="adminTableWrap">
            <table class="adminTable">
                <thead>
                    <tr><th>Bài viết</th><th>Danh mục</th><th>Cập nhật</th><th></th></tr>
                </thead>
                <tbody>
                    <?php foreach ($visible as $id => $faq): ?>
                        <tr class="adminProductRow">
                            <td class="adminCellMain">
                                <a class="adminCellTitle" href="/app/Views/faq/detail.php?id=<?= (int) $id ?>"><?= e($faq['title']) ?></a>
                                <span class="adminCellMeta">#<?= (int) $id ?></span>
                            </td>
                            <td><span class="adminStatusPill is-neutral"><?= e($faq['cat']) ?></span></td>
                            <td><?= e(format_date($faq['updated'])) ?></td>
                            <td>
                                <div class="adminRowActions">
                                    <a class="adminButton adminButtonSmall adminButtonSecondary"
                                       href="<?= e(BASE_URL) ?>/admin/faqs?edit=<?= (int) $id ?>#faqForm">Sửa</a>
                                    <form method="POST" action="<?= e(BASE_URL) ?>/admin/faqs" class="inlineDeleteForm"
                                          data-confirm="Xóa bài viết này vĩnh viễn?">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="<?= (int) $id ?>">
                                        <button type="submit" class="adminButton adminButtonSmall adminButtonDanger">Xóa</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
            <?php if (!$visible): ?>
                <p class="adminEmptyState">Không có bài viết nào.</p>
            <?php endif; ?>
        </div>
    </section>

<?php endif; ?>
