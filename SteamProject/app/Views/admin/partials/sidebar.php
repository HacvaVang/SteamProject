<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/admin_ui.php';
require_once __DIR__ . '/../../../Helpers/contact_data.php';

$adminNav = [
    'settings' => ['Thông tin trang', '/admin/settings', 'settings'],
    'about'    => ['Trang About', '/admin/about', 'settings'],
    'contacts' => ['Liên hệ khách hàng', '/admin/contacts', 'contacts'],
    'users'    => ['Thành viên', '/admin/users', 'contacts'],
    'products' => ['Sản phẩm', '/admin/products', 'grid'],
    'news'     => ['Tin tức', '/admin/news', 'news'],
    'qa'       => ['Q&A', '/admin/qa', 'chat'],
    'orders'   => ['Giỏ hàng & đơn hàng', '/admin/orders', 'orders'],
    'faq'      => ['FAQ', '/admin/faqs', 'faq'],
];
$adminPage     = $adminPage ?? $activeMenu ?? '';
$isAdmin       = !empty($isAdmin);
$adminBackLink = $adminBackLink ?? ['label' => 'Quay lại Store', 'href' => '/products'];
$unreadContacts = 0;
foreach (getContacts() as $contact) {
    if (is_array($contact) && ($contact['status'] ?? '') === 'unread') {
        $unreadContacts++;
    }
}
?>
<aside
    id="admin-sidebar"
    :class="sidebarToggle ? 'translate-x-0 xl:w-22.5' : '-translate-x-full rtl:translate-x-full'"
    class="sidebar tailadminSidebar fixed top-0 left-0 z-9999 flex h-screen w-72.5 shrink-0 flex-col border-r border-gray-200 bg-white px-5 transition-all duration-300 xl:static xl:translate-x-0 dark:border-gray-800 dark:bg-black"
    @click.outside="if (window.innerWidth < 1280) sidebarToggle = false"
    aria-label="Điều hướng quản trị"
>
    <div
        :class="sidebarToggle ? 'xl:justify-center' : 'justify-between'"
        class="sidebar-header flex items-center gap-2 pt-5 pb-8"
    >
        <a class="flex min-w-0 items-center gap-3" href="<?= e(BASE_URL) ?>/admin/products">
            <span class="flex size-8 shrink-0 items-center justify-center rounded-lg bg-brand-500 text-lg font-bold text-white" aria-hidden="true">S</span>
            <span :class="sidebarToggle ? 'xl:hidden' : ''" class="flex min-w-0 flex-col">
                <strong class="text-base leading-tight text-gray-800 dark:text-white/90">Steam</strong>
                <small class="mt-1 text-xs font-semibold tracking-widest text-gray-400">ADMIN PANEL</small>
            </span>
        </a>
    </div>

    <div class="no-scrollbar flex flex-1 flex-col overflow-y-auto">
        <p
            :class="sidebarToggle ? 'xl:hidden' : ''"
            class="mb-4 text-xs leading-5 text-gray-400 uppercase"
        >MENU</p>

        <nav aria-label="Menu quản trị">
            <ul class="mb-6 flex flex-col gap-1">
                <?php foreach ($adminNav as $key => [$label, $path, $icon]): ?>
                    <?php $active = $adminPage === $key; ?>
                    <li>
                        <a
                            class="group menu-item <?= $active ? 'menu-item-active' : 'menu-item-inactive' ?>"
                            href="<?= e(BASE_URL . $path) ?>"
                            <?= $active ? 'aria-current="page"' : '' ?>
                        >
                            <?= adminIcon($icon, 'size-5 shrink-0 ' . ($active ? 'menu-item-icon-active' : 'menu-item-icon-inactive')) ?>
                            <span :class="sidebarToggle ? 'xl:hidden' : ''" class="menu-item-text"><?= e($label) ?></span>
                            <?php if ($key === 'contacts' && $unreadContacts > 0): ?>
                                <span :class="sidebarToggle ? 'xl:hidden' : ''" class="adminUnreadBadge"
                                    aria-label="<?= e($unreadContacts . ' liên hệ chưa đọc') ?>"><?= $unreadContacts ?></span>
                            <?php endif; ?>
                        </a>
                    </li>
                <?php endforeach; ?>
            </ul>
        </nav>
    </div>

    <div class="border-t border-gray-200 pt-4 pb-5 dark:border-gray-800">
        <a
            class="group menu-item menu-item-inactive mb-4"
            href="<?= e(BASE_URL . $adminBackLink['href']) ?>"
            title="<?= e($adminBackLink['label']) ?>"
        >
            <?= adminIcon('home', 'size-5 shrink-0 menu-item-icon-inactive') ?>
            <span :class="sidebarToggle ? 'xl:hidden' : ''" class="menu-item-text"><?= e($adminBackLink['label']) ?></span>
        </a>

        <div class="flex items-center gap-3 border-t border-gray-200 pt-4 dark:border-gray-800">
            <span class="flex size-8 shrink-0 items-center justify-center rounded-full bg-brand-50 text-sm font-semibold text-brand-500 dark:bg-brand-500/15" aria-hidden="true">A</span>
            <span :class="sidebarToggle ? 'xl:hidden' : ''" class="flex min-w-0 flex-col">
                <strong class="truncate text-xs text-gray-800 dark:text-white/90"><?= $isAdmin ? 'Administrator' : 'Guest' ?></strong>
                <small class="mt-1 text-xs text-gray-400"><?= $isAdmin ? 'Quản trị viên' : 'Chưa có quyền Admin' ?></small>
            </span>
        </div>
    </div>
</aside>
