<?php
$pagination = $pagination ?? [];
$page = max(1, (int) ($pagination['page'] ?? 1));
$pages = max(1, (int) ($pagination['pages'] ?? 1));
$total = max(0, (int) ($pagination['total'] ?? 0));
$perPage = max(1, (int) ($pagination['perPage'] ?? 10));
$parameter = (string) ($pagination['parameter'] ?? 'page');
$action = (string) ($pagination['action'] ?? '');
$params = is_array($pagination['params'] ?? null) ? $pagination['params'] : [];
$pageUrl = static function (int $target) use ($action, $params, $parameter): string {
    return $action . '?' . http_build_query(array_merge($params, [$parameter => $target]));
};
$first = $total === 0 ? 0 : (($page - 1) * $perPage) + 1;
$last = min($page * $perPage, $total);
$startPage = max(1, min($page - 2, $pages - 4));
$endPage = min($pages, $startPage + 4);
?>
<?php if ($pages > 1): ?>
    <nav class="pageNav" aria-label="Pagination">
        <span class="pageNavInfo">Showing <?= $first ?>–<?= $last ?> of <?= $total ?></span>
        <div class="pageNavLinks">
            <?php if ($page > 1): ?>
                <a class="pageNavLink" href="<?= e($pageUrl($page - 1)) ?>" rel="prev">Previous</a>
            <?php endif; ?>
            <?php for ($number = $startPage; $number <= $endPage; $number++): ?>
                <a class="pageNavLink<?= $number === $page ? ' is-current' : '' ?>" href="<?= e($pageUrl($number)) ?>" <?= $number === $page ? 'aria-current="page"' : '' ?>><?= $number ?></a>
            <?php endfor; ?>
            <?php if ($page < $pages): ?>
                <a class="pageNavLink" href="<?= e($pageUrl($page + 1)) ?>" rel="next">Next</a>
            <?php endif; ?>
        </div>
    </nav>
<?php endif; ?>
