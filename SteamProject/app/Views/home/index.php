<?php
require_once __DIR__ . '/../../Helpers/product_data.php';
require_once __DIR__ . '/../../Helpers/functions.php';
require_once __DIR__ . '/../../Helpers/settings_data.php';
$styles = ['/public/assets/css/home.css', '/public/assets/css/home-hero.css'];
$scripts = ['/public/assets/js/home.js'];
$settings = getSettings();
$products = getStoreProducts();
$slides = array_slice($products, 0, 5);
$newItems = array_slice($products, 0, 8);
$topItems = array_slice(array_reverse($products), 0, 5);
$categories = [
  ['name'=>'Hành động','tag'=>'Hành động'],['name'=>'Phiêu lưu','tag'=>'Phiêu lưu'],
  ['name'=>'Chiến thuật','tag'=>'Chiến thuật'],['name'=>'Indie','tag'=>'Indie'],
  ['name'=>'Chơi miễn phí','tag'=>'Chơi miễn phí'],['name'=>'Nhập vai','tag'=>'Nhập vai (RPG)']
];
if (!function_exists('homePrice')) {
    function homePrice($item) { $p=(int)($item['price']??0); return $p > 0 ? number_format($p, 0, ',', '.') . ' đ' : 'Miễn phí'; }
}
if (!function_exists('homeImage')) {
    function homeImage($item) { return resolveProductImage((string)($item['image']??''), (string)($item['id']??'')); }
}
?>
<div class="home-page">
  <header class="home-hero" <?php if ($settings['hero_image'] !== ''): ?>style="--home-hero-image: url('<?= e($settings['hero_image']) ?>')"<?php endif; ?>>
    <p class="home-eyebrow"><?= e($settings['site_name']) ?></p>
    <h1><?= e($settings['hero_title']) ?></h1>
    <p><?= e($settings['hero_subtitle']) ?></p>
    <div class="home-hero-actions"><a href="/products" class="btn-blue">Khám phá cửa hàng</a><a href="/contact" class="btn-blue home-action-secondary">Liên hệ hỗ trợ</a></div>
  </header>
  <form class="home-search" action="/products" method="get" role="search">
    <input type="search" name="q" maxlength="100" placeholder="Tìm kiếm game..." aria-label="Tìm kiếm game"><button type="submit">Tìm kiếm</button>
  </form>
  <section class="home-section" aria-labelledby="featured-heading">
    <h2 class="home-title" id="featured-heading">Nổi bật &amp; Đề xuất</h2>
    <?php if (!$slides): ?><p class="home-empty">Chưa có sản phẩm.</p><?php else: ?>
    <div class="slider" id="homeSlider">
      <button type="button" class="slider-btn prev" aria-label="Sản phẩm trước">&#8249;</button>
      <div class="slider-track">
        <?php foreach ($slides as $i => $item): $img=homeImage($item); ?>
        <article class="slide<?= $i===0?' active':'' ?>">
          <a class="slide-img" href="/product?id=<?= e($item['id']) ?>">
            <?php if ($img): ?><img src="<?= e($img) ?>" alt="<?= e($item['name']) ?>" loading="<?= $i===0?'eager':'lazy' ?>"><?php else: ?><div class="no-img"></div><?php endif; ?>
          </a><div class="slide-info"><h3><?= e($item['name']) ?></h3><p><?= e($item['summary']??'') ?></p>
          <strong class="slide-price"><?= e(homePrice($item)) ?></strong><a class="btn-blue" href="/product?id=<?= e($item['id']) ?>">Xem chi tiết</a></div>
        </article><?php endforeach; ?>
      </div>
      <button type="button" class="slider-btn next" aria-label="Sản phẩm tiếp">&#8250;</button>
      <div class="slider-dots"><?php foreach ($slides as $i => $_): ?><button type="button" class="dot<?= $i===0?' active':'' ?>" aria-label="Slide <?= $i+1 ?>"></button><?php endforeach; ?></div>
    </div><?php endif; ?>
  </section>
  <section class="home-section"><h2 class="home-title">Duyệt theo danh mục</h2><div class="cat-grid">
    <?php foreach ($categories as $cat): ?><a class="cat-box" href="/products?tag=<?= rawurlencode($cat['tag']) ?>"><?= e($cat['name']) ?></a><?php endforeach; ?>
  </div></section>
  <section class="home-section"><div class="home-head"><h2 class="home-title">Mới &amp; thịnh hành</h2><a href="/products">Xem tất cả</a></div>
    <div class="card-grid"><?php foreach ($newItems as $item): $img=homeImage($item); ?>
      <a class="card" href="/product?id=<?= e($item['id']) ?>"><div class="card-img">
        <?php if ($img): ?><img src="<?= e($img) ?>" alt="<?= e($item['name']) ?>" loading="lazy"><?php else: ?><div class="no-img"></div><?php endif; ?>
      </div><div class="card-body"><div class="card-name"><?= e($item['name']) ?></div><div class="card-price"><?= e(homePrice($item)) ?></div></div></a>
    <?php endforeach; ?></div>
  </section>
  <section class="home-section home-two-col"><div><h2 class="home-title">Bán chạy</h2>
    <?php foreach ($topItems as $i=>$item): $img=homeImage($item); ?><a class="row-item" href="/product?id=<?= e($item['id']) ?>">
      <span class="row-rank"><?= $i+1 ?></span><span class="row-thumb"><?php if($img): ?><img src="<?= e($img) ?>" alt="" loading="lazy"><?php else: ?><span class="no-img"></span><?php endif; ?></span>
      <span class="row-name"><?= e($item['name']) ?></span><span class="row-price"><?= e(homePrice($item)) ?></span></a><?php endforeach; ?>
  </div><aside class="home-side"><h2 class="home-title">Về <?= e($settings['site_name']) ?></h2><div class="side-box">
      <p><?= nl2br(e($settings['intro'])) ?></p><a class="btn-blue" href="/about">Giới thiệu</a></div>
      <div class="side-box"><h3>Cần hỗ trợ?</h3><p><?= e($settings['phone']) ?> · <?= e($settings['open_hours']) ?></p><a class="btn-blue" href="/contact">Liên hệ</a></div>
  </aside></section>
</div>
