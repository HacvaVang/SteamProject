<?php
/* Admin sidebar. Expects $adminPage (nav key) and $isAdmin. */
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/admin_ui.php';

/* key => [label, path, icon] */
$adminNav = [
    'products' => ['Sản phẩm', '/admin/products', 'grid'],
    'news'     => ['Tin tức', '/admin/news', 'news'],
    'qa'       => ['Q&A', '/admin/qa', 'chat'],
    'orders'   => ['Giỏ hàng & đơn hàng', '/admin/orders', 'orders'],
    'faq'      => ['FAQ', '/admin/faqs', 'faq'],
];
$adminPage = $adminPage ?? '';
$isAdmin   = !empty($isAdmin);
?>
<aside class="adminSidebar" aria-label="Điều hướng quản trị">
    <a class="adminBrand" href="<?= e(BASE_URL) ?>/admin/products">
        <span class="adminBrandMark" aria-hidden="true">S</span>
        <span class="adminBrandText"><strong>Steam</strong><small>ADMIN PANEL</small></span>
    </a>

    <p class="adminNavLabel">MENU</p>
    <nav class="adminSidebarNav">
        <?php foreach ($adminNav as $key => [$label, $path, $icon]): ?>
            <a class="adminNavLink<?= $adminPage === $key ? ' is-active' : '' ?>"
               href="<?= e(BASE_URL . $path) ?>"<?= $adminPage === $key ? ' aria-current="page"' : '' ?>>
                <?= adminIcon($icon) ?>
                <span><?= e($label) ?></span>
            </a>
        <?php endforeach; ?>
    </nav>

    <div class="adminSidebarBottom">
        <a class="adminNavLink" href="<?= e(BASE_URL) ?>/products">
            <?= adminIcon('home') ?>
            <span>Quay lại Store</span>
        </a>
        <div class="adminSidebarUser">
            <span class="adminAvatar" aria-hidden="true">A</span>
            <span>
                <strong><?= $isAdmin ? 'Administrator' : 'Guest' ?></strong>
                <small><?= $isAdmin ? 'Quản trị viên' : 'Chưa có quyền Admin' ?></small>
            </span>
        </div>
    </div>
</aside>