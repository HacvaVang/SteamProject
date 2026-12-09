<?php
/* Expects $adminContent and optional page metadata, styles, scripts, and toolbar actions. */
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';

$adminPage        = $adminPage ?? $activeMenu ?? '';
$adminCrumb       = $adminCrumb ?? [];
$adminHeading     = $adminHeading ?? $pageTitle ?? 'Quản trị';
$adminActions     = $adminActions ?? [];
$adminActionsHtml = $adminActionsHtml ?? '';
$adminBackLink    = $adminBackLink ?? ['label' => 'Quay lại Store', 'href' => '/products'];
$isAdmin          = !empty($isAdmin);
$styles = is_array($styles ?? null) ? $styles : [];
$scripts = is_array($scripts ?? null) ? $scripts : [];
$layoutStyles = array_values(array_unique(array_merge(['/public/assets/css/admin.css'], $styles)));
$layoutScripts = array_values(array_unique(array_merge(['/public/assets/js/admin.js'], $scripts)));
if (in_array($adminPage, ['products', 'orders'], true)) {
    $layoutScripts[] = '/public/assets/js/store-cookie-api.js';
}
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="<?= e(csrf_token()) ?>">
    <title><?= e($pageTitle ?? 'Steam Admin') ?></title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700&display=swap">
    <link rel="stylesheet" href="/public/assets/libraries/tailadmin/style.css">
    <?php foreach ($layoutStyles as $css): ?>
        <link rel="stylesheet" href="<?= e($css) ?>">
    <?php endforeach; ?>
</head>
<body class="adminBody bg-gray-50 text-gray-800" x-data="{ sidebarToggle: false }">
    <div class="flex h-screen overflow-hidden">
        <?php require __DIR__ . '/../partials/sidebar.php'; ?>

        <div
            x-cloak
            x-show="sidebarToggle"
            class="fixed inset-0 z-99 bg-gray-900/50 backdrop-blur-xs xl:hidden"
            aria-hidden="true"
            @click="sidebarToggle = false"
            x-transition.opacity
        ></div>

        <div class="relative flex min-w-0 flex-1 flex-col overflow-x-hidden overflow-y-auto">
            <main id="main-content">
                <?php require __DIR__ . '/../partials/topbar.php'; ?>

                <div class="adminDashboardContent mx-auto w-full max-w-(--breakpoint-2xl) pb-20 md:pb-6">
                    <?= $adminContent ?? '' ?>
                </div>
            </main>
        </div>
    </div>

    <script src="/public/assets/libraries/tailadmin/alpine.min.js" defer></script>
    <?php foreach ($layoutScripts as $js): ?>
        <script src="<?= e($js) ?>" defer></script>
    <?php endforeach; ?>
</body>
</html>
