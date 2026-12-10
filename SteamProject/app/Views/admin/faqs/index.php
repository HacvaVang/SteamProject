<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/admin_ui.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';

$adminPage    = 'faq';
$adminCrumb   = ['FAQ'];
$adminHeading = 'Quản lý FAQ';
$adminActions = [
    ['Xem trang FAQ', '/faq', false],
    ['Mở Store', '/products', true],
];

$notices = [
    'created' => 'Đã thêm bài viết.',
    'saved'   => 'Đã lưu thay đổi.',
    'deleted' => 'Đã xóa bài viết.',
];
?>

    <?php if (isset($notices[$msg])): ?>
        <div class="adminAlertSuccess" role="status"><?= e($notices[$msg]) ?></div>
    <?php elseif ($msg === 'error'): ?>
        <div class="adminAlertError" role="alert">Không thể hoàn tất thao tác.</div>
    <?php endif; ?>

    <?php require __DIR__ . '/../partials/stats.php'; ?>

    <!-- Add / edit form -->
    <form method="POST" action="<?= e(BASE_URL) ?>/admin/faqs" class="adminProductForm" id="faqForm">
        <?= csrf_field() ?>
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
                                <a class="adminCellTitle" href="/faq/detail?id=<?= (int) $id ?>"><?= e($faq['title']) ?></a>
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
                                        <?= csrf_field() ?>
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
        <?php require __DIR__ . '/../../partials/pagination.php'; ?>
    </section>
