<?php
/* Stat cards. Expects $stats = [['label' =>, 'value' =>, 'note' =>, 'tone' =>, 'icon' =>, 'live' => bool], ...] */
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/admin_ui.php';
?>
<section class="adminStats" aria-label="Thống kê">
    <?php foreach ($stats as $s): ?>
        <article class="adminStatCard">
            <span class="adminStatIcon adminStatIcon<?= e($s['tone']) ?>" aria-hidden="true"><?= adminIcon($s['icon']) ?></span>
            <div>
                <span><?= e($s['label']) ?></span>
                <strong<?= !empty($s['live']) ? ' data-catalog-count' : '' ?>><?= e($s['value']) ?></strong>
                <small><?= e($s['note']) ?></small>
            </div>
        </article>
    <?php endforeach; ?>
</section>