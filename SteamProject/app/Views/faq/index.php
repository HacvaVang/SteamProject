<?php
require __DIR__ . '/../../Helpers/functions.php';
require_once __DIR__ . '/../../Helpers/faq_data.php';
$data = getFaqData();

$title  = 'Steam Support - FAQ';
$styles = ['/public/assets/css/support.css'];
$scripts = [];

$cat = $_GET['cat'] ?? '';
$q   = trim(substr($_GET['q'] ?? '', 0, 100));
if (!in_array($cat, $data['categories'], true)) { $cat = ''; }

$faqs = array_filter($data['faqs'], function ($f) use ($cat, $q) {
    return ($cat === '' || $f['cat'] === $cat)
        && ($q === '' || stripos($f['title'], $q) !== false);
});
$faqTotal = count($faqs);
$perPage = 10;
$pageCount = max(1, (int) ceil($faqTotal / $perPage));
$requestedPage = filter_var($_GET['page'] ?? 1, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$page = min($pageCount, $requestedPage === false ? 1 : (int) $requestedPage);
$faqs = array_slice($faqs, ($page - 1) * $perPage, $perPage, true);
$paginationParams = array_filter(['cat' => $cat, 'q' => $q], static fn(string $value): bool => $value !== '');
$pagination = ['page' => $page, 'pages' => $pageCount, 'total' => $faqTotal, 'perPage' => $perPage, 'action' => '/faq', 'params' => $paginationParams];

function faq_count($faqs, $cat) {
    return count(array_filter($faqs, function ($f) use ($cat) { return $f['cat'] === $cat; }));
}

ob_start();
?>

<div class="support-page">

    <p class="breadcrumb">
        <a href="/">Home</a> &gt; Support &gt; FAQ
    </p>
    <h1 class="support-title">Frequently Asked Questions</h1>

    <div class="support-grid">

        <div class="support-main">

            <form class="support-search" method="get" role="search">
                <?php if ($cat !== ''): ?>
                    <input type="hidden" name="cat" value="<?= e($cat) ?>">
                <?php endif; ?>
                <input type="search" name="q" value="<?= e($q) ?>" maxlength="100"
                       placeholder="Search the FAQ" aria-label="Search the FAQ">
                <button type="submit">Search</button>
            </form>

            <div class="cat-tiles">
                <a class="cat-tile<?= $cat === '' ? ' active' : '' ?>" href="?">
                    <span>All</span><small><?= count($data['faqs']) ?> articles</small>
                </a>
                <?php foreach ($data['categories'] as $c): ?>
                    <a class="cat-tile<?= $cat === $c ? ' active' : '' ?>" href="?cat=<?= urlencode($c) ?>">
                        <span><?= e($c) ?></span><small><?= faq_count($data['faqs'], $c) ?> articles</small>
                    </a>
                <?php endforeach; ?>
            </div>

            <h2 class="list-heading">
                <?= $cat !== '' ? e($cat) : 'All articles' ?>
                <?= $q !== '' ? ' matching "' . e($q) . '"' : '' ?>
            </h2>

            <?php if (!$faqs): ?>
                <p class="empty">No articles found.</p>
            <?php endif; ?>

            <?php foreach ($faqs as $id => $faq): ?>
                <a class="faq-row" href="/faq/detail?id=<?= (int) $id ?>">
                    <span class="faq-row-title"><?= e($faq['title']) ?></span>
                    <span class="faq-row-cat"><?= e($faq['cat']) ?></span>
                </a>
            <?php endforeach; ?>
            <?php require __DIR__ . '/../partials/pagination.php'; ?>

        </div>

        <?php require __DIR__ . '/../partials/support-help.html'; ?>

    </div>
</div>

<?php
$content = ob_get_clean();

require __DIR__ . '/../layouts/main.php';
