<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
?>
<header class="sticky top-0 z-50 flex w-full shrink-0 border-gray-200 bg-white xl:border-b dark:border-gray-800 dark:bg-gray-900">
    <div class="flex w-full flex-wrap items-center justify-between gap-4 px-4 py-4 md:px-6">
        <div class="flex min-w-0 items-center gap-3">
            <button
                type="button"
                @click.stop="sidebarToggle = !sidebarToggle"
                aria-controls="admin-sidebar"
                aria-label="Bật hoặc tắt thanh điều hướng"
                class="group/button inline-flex size-10 shrink-0 items-center justify-center rounded-[10px] border border-gray-300 bg-transparent text-gray-500 shadow-theme-xs transition-all hover:bg-gray-50 hover:text-gray-800 focus-visible:ring-3 focus-visible:ring-gray-300/50 focus-visible:outline-hidden active:translate-y-px dark:border-gray-700 dark:bg-gray-800 dark:text-gray-400 dark:hover:bg-gray-700/50 dark:hover:text-white"
            >
                <svg class="size-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                    <path d="M4 6h16M4 12h16M4 18h16" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"/>
                </svg>
            </button>

            <div class="min-w-0">
                <p class="truncate text-xs text-gray-500 dark:text-gray-400">
                    Admin<?php foreach ($adminCrumb as $crumb): ?>
                        <span class="px-1 text-gray-300">/</span><?= e($crumb) ?>
                    <?php endforeach; ?>
                </p>
                <h1 class="mt-1 truncate text-lg font-semibold text-gray-800 dark:text-white/90 md:text-xl">
                    <?= e($adminHeading) ?>
                </h1>
            </div>
        </div>

        <div class="flex shrink-0 flex-wrap items-center justify-end gap-2">
            <?php if ($adminActionsHtml !== ''): ?>
                <?= $adminActionsHtml ?>
            <?php else: ?>
                <?php foreach ($adminActions as $act): ?>
                    <a
                        class="adminButton <?= !empty($act[2]) ? 'adminButtonPrimary' : 'adminButtonSecondary' ?>"
                        href="<?= e($act[1]) ?>"
                    ><?= e($act[0]) ?></a>
                <?php endforeach; ?>
            <?php endif; ?>
        </div>
    </div>
</header>
