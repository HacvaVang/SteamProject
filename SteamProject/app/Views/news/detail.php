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
      <ul id="detailTabs" class="detailTabs"></ul>
    </div>
    <div id="crumbs" class="crumbs"></div>

    <div id="article"><p class="mutedText">Loading post...</p></div>

    <section class="comments" id="comments" aria-labelledby="commentsTitle">
      <div class="cmtHead">
        <h2 id="commentsTitle"><span id="commentCount">0</span> Comments</h2>
        <span id="commentPager" class="pager"></span>
      </div>
      <div id="commentList"></div>

      <form id="commentForm" class="replyBox" novalidate>
        <label for="commentText">Add a comment</label>
        <textarea id="commentText" class="form-control" rows="3" maxlength="500" placeholder="Add a comment (3-500 characters)"></textarea>
        <p id="commentError" class="errorText" role="alert"></p>
        <button type="submit" class="btn btn-success">Post comment</button>
        <span class="mutedText ml-2">Only signed-in members can comment.</span>
      </form>
    </section>
</div>
<?php
$content = ob_get_clean();
