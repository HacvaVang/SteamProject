<?php
/* Standalone admin layout. Expects $adminContent and, from the view:
   $adminPage, $adminCrumb (array), $adminHeading, $adminActions, $isAdmin.
   Optional: $styles / $scripts (extra files for one page). */
require_once __DIR__ . '/../../../Helpers/functions.php';

$adminPage    = $adminPage ?? '';
$adminCrumb   = $adminCrumb ?? [];
$adminHeading = $adminHeading ?? 'Quản trị';
$adminActions = $adminActions ?? [];   // each: [label, href, isPrimary]
$isAdmin      = !empty($isAdmin);
?>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= e($pageTitle ?? 'Steam Admin') ?></title>

    <link rel="stylesheet" href="/public/assets/css/admin.css">
    <?php foreach ($styles ?? [] as $css): ?>
        <link rel="stylesheet" href="<?= e($css) ?>">
    <?php endforeach; ?>
</head>
<body class="adminBody">

<div class="adminProductsWrap">
    <?php require __DIR__ . '/../partials/sidebar.php'; ?>

    <div class="adminDashboardMain">
        <?php require __DIR__ . '/../partials/topbar.php'; ?>

        <main class="adminDashboardContent">
            <?= $adminContent ?? '' ?>
        </main>
    </div>
</div>

<script src="/public/assets/js/admin.js" defer></script>
<?php foreach ($scripts ?? [] as $js): ?>
    <script src="<?= e($js) ?>" defer></script>
<?php endforeach; ?>

</body>
</html>