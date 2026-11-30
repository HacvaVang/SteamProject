<?php
/* Admin topbar. Expects $adminCrumb (array of strings), $adminHeading, $adminActions. */
require_once __DIR__ . '/../../../Helpers/functions.php';
?>
<header class="adminTopbar">
    <div>
        <p class="adminBreadcrumb">Admin<?php foreach ($adminCrumb as $crumb): ?><span>/</span><?= e($crumb) ?><?php endforeach; ?></p>
        <h1><?= e($adminHeading) ?></h1>
    </div>
    <div class="adminTopbarActions">
        <?php foreach ($adminActions as $act): ?>
            <a class="adminButton <?= !empty($act[2]) ? 'adminButtonPrimary' : 'adminButtonSecondary' ?>"
               href="<?= e($act[1]) ?>"><?= e($act[0]) ?></a>
        <?php endforeach; ?>
    </div>
</header>