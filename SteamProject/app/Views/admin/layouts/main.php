<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/contact_data.php';

$unread = 0;
foreach (getContacts() as $c) {
    if ($c['status'] === 'unread') { $unread++; }
}

$menu = [
    ['settings', '/admin/settings', 'Thông tin trang'],
    ['contacts', '/admin/contacts', 'Liên hệ khách hàng'],
    ['products', '/admin/products', 'Sản phẩm'],
    ['qa',       '/admin/qa',       'Hỏi / đáp'],
    ['faqs',     '/admin/faqs',     'FAQ'],
];
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= e($pageTitle ?? 'Admin') ?></title>

    <!-- TailAdmin: kiểm tra lại tên file trong thư mục bạn đã cài (style.css / bundle.js) -->
    <link rel="stylesheet" href="/public/assets/libraries/tailadmin/style.css">
    <link rel="stylesheet" href="/public/assets/css/admin.css">
    <?php foreach ($styles ?? [] as $css): ?>
        <link rel="stylesheet" href="<?= e($css) ?>">
    <?php endforeach; ?>
    <script defer src="/public/assets/libraries/tailadmin/alpine.min.js"></script>
</head>
<body x-data="{ sidebarToggle: false }" class="bg-whiter text-base font-normal text-bodydark">

<div class="flex h-screen overflow-hidden">

    <!-- Sidebar -->
    <aside class="absolute left-0 top-0 z-9999 flex h-screen w-72.5 flex-col overflow-y-hidden bg-black duration-300 ease-linear lg:static lg:translate-x-0"
           :class="sidebarToggle ? 'translate-x-0' : '-translate-x-full'">
        <div class="px-6 py-5.5">
            <a href="/admin/settings"><img src="/public/assets/images/utils/logo_steam.svg" alt="Steam" style="width:140px"></a>
        </div>
        <nav class="px-4 py-4">
            <h3 class="mb-4 ml-4 text-sm font-medium text-bodydark2">QUẢN TRỊ</h3>
            <ul class="mb-6 flex flex-col gap-1.5">
                <?php foreach ($menu as $m): ?>
                    <li>
                        <a href="<?= $m[1] ?>"
                           class="group relative flex items-center gap-2.5 rounded-sm px-4 py-2 font-medium text-bodydark1 duration-300 ease-in-out hover:bg-graydark <?= ($activeMenu ?? '') === $m[0] ? 'bg-graydark' : '' ?>">
                            <?= e($m[2]) ?>
                            <?php if ($m[0] === 'contacts' && $unread > 0): ?>
                                <span class="rounded-full bg-danger px-2 text-xs text-white"><?= $unread ?></span>
                            <?php endif; ?>
                        </a>
                    </li>
                <?php endforeach; ?>
                <li>
                    <a href="/" class="flex items-center gap-2.5 rounded-sm px-4 py-2 font-medium text-bodydark1 hover:bg-graydark">← Xem website</a>
                </li>
            </ul>
        </nav>
    </aside>

    <!-- Nội dung -->
    <div class="relative flex flex-1 flex-col overflow-y-auto overflow-x-hidden">
        <header class="sticky top-0 z-999 flex w-full bg-white drop-shadow-1">
            <div class="flex flex-grow items-center justify-between px-4 py-4 shadow-2 md:px-6">
                <button class="rounded-sm border border-stroke bg-white px-3 py-1 lg:hidden"
                        @click.stop="sidebarToggle = !sidebarToggle" aria-label="Menu">☰</button>
                <h1 class="text-title-md2 font-semibold text-black"><?= e($pageTitle ?? '') ?></h1>
                <span class="text-sm text-black">Admin</span>
            </div>
        </header>

        <main>
            <div class="mx-auto max-w-screen-2xl p-4 md:p-6 2xl:p-10">
                <?= $content ?? '' ?>
            </div>
        </main>
    </div>
</div>

<?php foreach ($scripts ?? [] as $js): ?>
    <script src="<?= e($js) ?>" defer></script>
<?php endforeach; ?>
</body>
</html>