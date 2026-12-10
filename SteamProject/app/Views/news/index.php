<?php
require_once __DIR__ . '/../../Helpers/news_hub.php';

$hub = buildNewsHubPayload();
$hubGame = $hub['game'];
// The hub is opened from a game's store page ("Cộng đồng" button). Without a valid game, go back to the store.
if (!$hubGame && $hub['error'] === '') {
    header('Location: /products', true, 302);
    exit;
}
$vendorStyles = ['https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css'];
$styles = [ASSET_URL . '/assets/css/news.css'];
$scripts = [
    ASSET_URL . '/assets/js/news.js',
];
ob_start();
?>
<script>window.HUB = <?= hubJson($hub) ?>;</script>
<div class="container forumWrap">
    <div class="hubHead">
      <div class="hubHeadTop">
        <h1 id="gameTitle"><?= htmlspecialchars($hubGame['name'] ?? 'Community Hubs', ENT_QUOTES, 'UTF-8') ?></h1>
        <?php if ($hubGame): ?>
          <a class="btn btn-storepage" href="<?= htmlspecialchars($hubGame['storeUrl'], ENT_QUOTES, 'UTF-8') ?>">Store Page</a>
        <?php endif; ?>
      </div>
      <ul id="catTabs" class="detailTabs" aria-label="Content types"></ul>
    </div>

    <div id="hubContent"></div>
</div>

<?php
$content = ob_get_clean();
