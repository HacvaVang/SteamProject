<?php
require_once __DIR__ . '/../../Helpers/product_data.php';

$styles = ['/public/assets/css/product.css'];
$scripts = [
    '/public/assets/js/product.js',
    '/public/assets/js/catalog-search.js',
];

$isLoggedIn = currentAuthenticatedUser() !== null;
$rawQuery = is_string($_GET['q'] ?? null) ? trim($_GET['q']) : '';
$searchQuery = htmlspecialchars($rawQuery, ENT_QUOTES, 'UTF-8');
$rawTag = is_string($_GET['tag'] ?? null) ? trim($_GET['tag']) : '';
$tagQuery = htmlspecialchars($rawTag, ENT_QUOTES, 'UTF-8');

$allProducts = getStoreProducts(is_array($products ?? null) ? $products : []);
$normalizedTag = normalizeCatalogSearchText($rawTag);
$tagMatches = $normalizedTag === ''
    ? $allProducts
    : array_values(array_filter($allProducts, static function (array $item) use ($normalizedTag): bool {
        foreach (is_array($item['tags'] ?? null) ? $item['tags'] : [] as $tag) {
            if (normalizeCatalogSearchText((string) $tag) === $normalizedTag) {
                return true;
            }
        }
        return false;
    }));
$tagMatchedIds = array_fill_keys(array_map(
    static fn(array $item): string => (string) ($item['id'] ?? $item['game_id'] ?? ''),
    $tagMatches
), true);
$availableTagsByKey = [];
foreach ($allProducts as $item) {
    foreach (is_array($item['tags'] ?? null) ? $item['tags'] : [] as $tag) {
        if (!is_scalar($tag)) {
            continue;
        }
        $tag = trim((string) $tag);
        $tagKey = normalizeCatalogSearchText($tag);
        if ($tagKey !== '' && !isset($availableTagsByKey[$tagKey])) {
            $availableTagsByKey[$tagKey] = $tag;
        }
    }
}
$availableTags = array_values($availableTagsByKey);
sort($availableTags, SORT_NATURAL | SORT_FLAG_CASE);
$searchMatches = $tagMatches;

if ($rawQuery !== '') {
    $searchTokens = preg_split('/\s+/', normalizeCatalogSearchText($rawQuery), -1, PREG_SPLIT_NO_EMPTY) ?: [];
    $searchMatches = array_values(array_filter($tagMatches, static function (array $item) use ($searchTokens): bool {
        $haystack = normalizeCatalogSearchText(implode(' ', [
            (string) ($item['game_id'] ?? $item['id'] ?? ''),
            (string) ($item['name'] ?? ''),
            (string) ($item['summary'] ?? ''),
            (string) ($item['description'] ?? ''),
            implode(' ', is_array($item['tags'] ?? null) ? $item['tags'] : []),
            (string) ($item['base_price'] ?? ''),
            number_format((float) ($item['base_price'] ?? 0), 0, '.', '.'),
            (string) ($item['final_price'] ?? ''),
            number_format((float) ($item['final_price'] ?? 0), 0, '.', '.'),
        ]));
        foreach ($searchTokens as $token) {
            if (strpos($haystack, $token) === false) {
                return false;
            }
        }
        return true;
    }));
}

$searchMatchedIds = array_fill_keys(array_map(
    static fn(array $item): string => (string) ($item['id'] ?? $item['game_id'] ?? ''),
    $searchMatches
), true);
$catalogCount = count($searchMatches);
$pageSize = 12;
$pageCount = max(1, (int) ceil($catalogCount / $pageSize));
$requestedPage = filter_var($_GET['page'] ?? 1, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$currentPage = $requestedPage === false ? 1 : min((int) $requestedPage, $pageCount);
$products = array_slice($searchMatches, ($currentPage - 1) * $pageSize, $pageSize);
$paginationUrl = static function (int $page) use ($rawQuery, $rawTag): string {
    $parameters = ['page' => $page];
    if ($rawQuery !== '') {
        $parameters['q'] = $rawQuery;
    }
    if ($rawTag !== '') {
        $parameters['tag'] = $rawTag;
    }
    return '/products?' . http_build_query($parameters);
};
$featuredProducts = array_slice($allProducts, 0, 6);
?>
<section
  class="storeCatalog"
  aria-label="Danh sách sản phẩm"
  data-logged-in="<?= $isLoggedIn ? '1' : '0' ?>"
  data-login-url="/login"
  data-cart-url="/cart"
  data-cart-sync-url="/cart/sync"
>
  <header class="storeBanner">
    <div>
      <h1 class="storeBannerTitle">Cửa hàng sản phẩm</h1>
      <p class="storeBannerSub">Khám phá sản phẩm nổi bật hoặc tìm kiếm toàn bộ danh sách bên dưới</p>
    </div>
  </header>

  <section class="featuredCarousel" aria-label="Sản phẩm nổi bật" data-carousel>
    <div class="fcHeader">
      <h2 class="fcHeading">Sản phẩm nổi bật</h2>
      <div class="fcControls">
        <button type="button" class="fcNavBtn" data-carousel-prev aria-label="Sản phẩm trước">&#8249;</button>
        <button type="button" class="fcNavBtn" data-carousel-next aria-label="Sản phẩm tiếp">&#8250;</button>
      </div>
    </div>

    <div class="fcViewport" data-carousel-track>
      <?php foreach ($featuredProducts as $item): ?>
        <?php
        $id = htmlspecialchars((string) ($item['id'] ?? ''), ENT_QUOTES, 'UTF-8');
        $name = htmlspecialchars((string) ($item['name'] ?? 'Sản phẩm'), ENT_QUOTES, 'UTF-8');
        $basePriceNum = (int) ($item['base_price'] ?? 0);
        $priceNum = (int) ($item['final_price'] ?? $item['price'] ?? 0);
        $priceText = number_format($priceNum, 0, ',', '.') . ' đ';
        $basePriceText = number_format($basePriceNum, 0, ',', '.') . ' đ';
        $discount = (float) ($item['discount_check'] ?? 0);
        $rating = $item['rating'];
        $ratingText = $rating === null
            ? 'Chưa có đánh giá'
            : number_format((float) $rating, 1, ',', '.') . ' / 5 (' . (int) $item['review_count'] . ')';
        $imgSrc = resolveProductImage((string) ($item['image'] ?? ''), (string) ($item['id'] ?? ''));
        ?>
        <article class="fcItem">
          <a href="/product?id=<?= $id ?>" class="fcCard">
            <div class="fcThumb">
              <?php if ($imgSrc !== ''): ?>
                <img src="<?= htmlspecialchars($imgSrc, ENT_QUOTES, 'UTF-8') ?>" alt="<?= $name ?>" class="fcImg">
              <?php else: ?>
                <div class="fcPlaceholder"></div>
              <?php endif; ?>
            </div>
            <div class="fcMeta">
              <strong class="fcName"><?= $name ?></strong>
              <span class="fcPrice">
                <?php if ($discount > 0): ?><del><?= $basePriceText ?></del><?php endif; ?>
                <strong><?= $priceText ?></strong>
                <?php if ($discount > 0): ?><span class="catalogDiscount">-<?= rtrim(rtrim(number_format($discount, 2, ',', '.'), '0'), ',') ?>%</span><?php endif; ?>
              </span>
              <span class="productRating"><?= htmlspecialchars($ratingText, ENT_QUOTES, 'UTF-8') ?></span>
            </div>
          </a>
        </article>
      <?php endforeach; ?>
    </div>
  </section>

  <section class="catalogSection" aria-label="Tất cả sản phẩm" data-server-pagination>
    <div class="catalogTop">
      <h2 class="catalogHeading">Tất cả sản phẩm</h2>
      <span class="catalogCount"><?= $catalogCount ?> sản phẩm</span>
    </div>

    <form method="GET" action="/products" class="filterForm" role="search">
      <div class="filterBox">
        <?php if ($rawTag !== ''): ?>
          <input type="hidden" name="tag" value="<?= $tagQuery ?>">
        <?php endif; ?>
        <input
          type="search"
          name="q"
          value="<?= $searchQuery ?>"
          placeholder="Tìm kiếm sản phẩm theo từ khóa..."
          class="filterInput"
          aria-label="Từ khóa sản phẩm"
        >
        <button type="submit" class="filterSubmit">Tìm kiếm</button>
      </div>
    </form>
    <nav class="catalogTagFilters" aria-label="Lọc sản phẩm theo tag" data-tag-filter>
      <div class="catalogTagOptions" id="catalogTagOptions" data-tag-options>
        <span class="catalogTagFiltersLabel">Tag:</span>
        <a
          class="productTag catalogTagChip<?= $normalizedTag === '' ? ' is-active' : '' ?>"
          href="/products<?= $rawQuery === '' ? '' : '?q=' . rawurlencode($rawQuery) ?>"
          data-tag-chip
          <?= $normalizedTag === '' ? 'aria-current="true"' : '' ?>
        >Tất cả</a>
        <?php foreach ($availableTags as $tag): ?>
          <?php $isActiveTag = normalizeCatalogSearchText($tag) === $normalizedTag; ?>
          <a
            class="productTag catalogTagChip<?= $isActiveTag ? ' is-active' : '' ?>"
            href="/products?tag=<?= rawurlencode($tag) ?><?= $rawQuery === '' ? '' : '&amp;q=' . rawurlencode($rawQuery) ?>"
            data-tag-chip
            <?= $isActiveTag ? 'aria-current="true"' : '' ?>
          ><?= htmlspecialchars($tag, ENT_QUOTES, 'UTF-8') ?></a>
        <?php endforeach; ?>
      </div>
      <button
        class="catalogTagToggle"
        type="button"
        data-tag-toggle
        aria-controls="catalogTagOptions"
        aria-expanded="false"
        hidden
      >Mở rộng tag</button>
    </nav>

    <div class="emptyRow" data-catalog-empty <?= $catalogCount === 0 ? '' : 'hidden' ?>>
      Không tìm thấy sản phẩm nào.
    </div>
    <div class="catalogList" data-catalog-list>
      <?php foreach ($products as $item): ?>
        <?php
        $rawId = (string) ($item['id'] ?? $item['game_id'] ?? '');
        $id = htmlspecialchars($rawId, ENT_QUOTES, 'UTF-8');
        $name = htmlspecialchars((string) ($item['name'] ?? 'Sản phẩm'), ENT_QUOTES, 'UTF-8');
        $summary = htmlspecialchars((string) ($item['summary'] ?? ''), ENT_QUOTES, 'UTF-8');
        $tags = is_array($item['tags'] ?? null) ? $item['tags'] : [];
        $searchText = htmlspecialchars(
            trim(implode(' ', [
                $rawId,
                (string) ($item['name'] ?? ''),
                (string) ($item['summary'] ?? ''),
                (string) ($item['description'] ?? ''),
                implode(' ', $tags),
                (string) ($item['base_price'] ?? ''),
                number_format((float) ($item['base_price'] ?? 0), 0, '.', '.'),
                (string) ($item['final_price'] ?? ''),
                number_format((float) ($item['final_price'] ?? 0), 0, '.', '.'),
                (string) ($item['discount_check'] ?? ''),
                (string) ($item['rating'] ?? ''),
            ])),
            ENT_QUOTES,
            'UTF-8'
        );
        $basePriceNum = (int) ($item['base_price'] ?? 0);
        $priceNum = (int) ($item['final_price'] ?? $item['price'] ?? 0);
        $priceText = number_format($priceNum, 0, ',', '.') . ' đ';
        $basePriceText = number_format($basePriceNum, 0, ',', '.') . ' đ';
        $discount = (float) ($item['discount_check'] ?? 0);
        $rating = $item['rating'];
        $ratingText = $rating === null
            ? 'Chưa có đánh giá'
            : number_format((float) $rating, 1, ',', '.') . ' / 5 (' . (int) $item['review_count'] . ')';
        $imgSrc = resolveProductImage((string) ($item['image'] ?? ''), (string) ($item['id'] ?? ''));
        ?>
        <article
          class="catalogRow"
          data-catalog-item
          data-search="<?= $searchText ?>"
          data-tag-match="<?= isset($tagMatchedIds[$rawId]) ? '1' : '0' ?>"
          <?= isset($searchMatchedIds[$rawId]) ? '' : 'hidden' ?>
        >
          <a href="/product?id=<?= $id ?>" class="catalogThumbLink" aria-label="<?= $name ?>">
            <div class="catalogThumb">
              <?php if ($imgSrc !== ''): ?>
                <img src="<?= htmlspecialchars($imgSrc, ENT_QUOTES, 'UTF-8') ?>" alt="<?= $name ?>" class="catalogImg">
              <?php else: ?>
                <div class="fcPlaceholder"></div>
              <?php endif; ?>
            </div>
          </a>

          <div class="catalogBody">
            <a href="/product?id=<?= $id ?>" class="catalogTitle"><?= $name ?></a>
            <?php if ($summary !== ''): ?>
              <p class="catalogSummary"><?= $summary ?></p>
            <?php endif; ?>
            <p class="productRating"><?= htmlspecialchars($ratingText, ENT_QUOTES, 'UTF-8') ?></p>
            <?php if ($tags !== []): ?>
              <div class="catalogTags" aria-label="Thẻ sản phẩm">
                <?php foreach ($tags as $tag): ?>
                  <a
                    class="productTag"
                    href="/products?tag=<?= rawurlencode((string) $tag) ?>"
                    aria-label="Tìm game theo tag <?= htmlspecialchars((string) $tag, ENT_QUOTES, 'UTF-8') ?>"
                  ><?= htmlspecialchars((string) $tag, ENT_QUOTES, 'UTF-8') ?></a>
                <?php endforeach; ?>
              </div>
            <?php endif; ?>
          </div>

          <div class="catalogAside">
            <span class="catalogPrice"><?= $priceText ?></span>
            <?php if ($discount > 0): ?>
              <span class="catalogOriginalPrice"><?= $basePriceText ?></span>
              <span class="catalogDiscount">-<?= rtrim(rtrim(number_format($discount, 2, ',', '.'), '0'), ',') ?>%</span>
            <?php endif; ?>
            <div class="catalogActions">
              <a href="/product?id=<?= $id ?>" class="catalogDetailBtn">Chi tiết</a>
              <button
                type="button"
                class="catalogAddCartBtn"
                data-add-to-cart
                data-product-id="<?= $id ?>"
                data-product-name="<?= $name ?>"
              >
                Thêm vào giỏ
              </button>
            </div>
          </div>
        </article>
      <?php endforeach; ?>
    </div>
    <?php if ($pageCount > 1): ?>
      <nav class="catalogPagination" aria-label="Phân trang sản phẩm">
        <?php if ($currentPage > 1): ?>
          <a class="filterReset" href="<?= htmlspecialchars($paginationUrl($currentPage - 1), ENT_QUOTES, 'UTF-8') ?>" rel="prev">Trang trước</a>
        <?php endif; ?>
        <span>Trang <?= $currentPage ?> / <?= $pageCount ?> · <?= $catalogCount ?> sản phẩm</span>
        <?php if ($currentPage < $pageCount): ?>
          <a class="filterSubmit" href="<?= htmlspecialchars($paginationUrl($currentPage + 1), ENT_QUOTES, 'UTF-8') ?>" rel="next">Trang sau</a>
        <?php endif; ?>
      </nav>
    <?php endif; ?>
  </section>
</section>
