<?php
require_once __DIR__ . '/../../Helpers/product_data.php';
require_once __DIR__ . '/../../Helpers/functions.php';

$styles  = ['/public/assets/css/home.css'];
$scripts = ['/public/assets/js/home.js'];

// Lấy sản phẩm từ products.json
$products = getStoreProducts();

// 5 sản phẩm đầu cho slider, còn lại cho các mục bên dưới
$slides   = array_slice($products, 0, 5);
$newItems = array_slice($products, 0, 8);
$topItems = array_slice(array_reverse($products), 0, 5);

// Danh mục (tĩnh)
$categories = [
    ['name' => 'Hành động',  'tag' => 'Hành động'],
    ['name' => 'Phiêu lưu',  'tag' => 'Phiêu lưu'],
    ['name' => 'Chiến thuật', 'tag' => 'Chiến thuật'],
    ['name' => 'Indie',      'tag' => 'Indie'],
    ['name' => 'Chơi miễn phí', 'tag' => 'Chơi miễn phí'],
    ['name' => 'Nhập vai',   'tag' => 'Nhập vai (RPG)'],
];

// Hàm nhỏ để lấy giá và ảnh cho gọn
function homePrice($item)
{
    $price = (int) ($item['price'] ?? 0);
    return $price > 0 ? number_format($price, 0, ',', '.') . ' đ' : 'Miễn phí';
}

function homeImage($item)
{
    return resolveProductImage((string) ($item['image'] ?? ''), (string) ($item['id'] ?? ''));
}
?>

<div class="home-page">

    <!-- Thanh tìm kiếm -->
    <form class="home-search" action="/products" method="get" role="search">
        <input type="search" name="q" maxlength="100" placeholder="Tìm kiếm game..." aria-label="Tìm kiếm game">
        <button type="submit">Tìm kiếm</button>
    </form>

    <!-- ========== 1. Carousel nổi bật ========== -->
    <section class="home-section">
        <h2 class="home-title">Nổi bật &amp; Đề xuất</h2>

        <?php if (empty($slides)): ?>
            <p class="home-empty">Chưa có sản phẩm nào.</p>
        <?php else: ?>
        <div class="slider" id="homeSlider">
            <button type="button" class="slider-btn prev" aria-label="Trước">&#8249;</button>

            <div class="slider-track">
                <?php foreach ($slides as $i => $item): ?>
                    <?php $img = homeImage($item); ?>
                    <div class="slide<?= $i === 0 ? ' active' : '' ?>">
                        <a class="slide-img" href="/product?id=<?= e($item['id']) ?>">
                            <?php if ($img !== ''): ?>
                                <img src="<?= e($img) ?>" alt="<?= e($item['name']) ?>">
                            <?php else: ?>
                                <div class="no-img"></div>
                            <?php endif; ?>
                        </a>
                        <div class="slide-info">
                            <h3><?= e($item['name']) ?></h3>
                            <p><?= e($item['summary'] ?? '') ?></p>
                            <div class="slide-price"><?= e(homePrice($item)) ?></div>
                            <a class="btn-blue" href="/product?id=<?= e($item['id']) ?>">Xem chi tiết</a>
                        </div>
                    </div>
                <?php endforeach; ?>
            </div>

            <button type="button" class="slider-btn next" aria-label="Sau">&#8250;</button>

            <div class="slider-dots">
                <?php foreach ($slides as $i => $item): ?>
                    <button type="button" class="dot<?= $i === 0 ? ' active' : '' ?>" aria-label="Slide <?= $i + 1 ?>"></button>
                <?php endforeach; ?>
            </div>
        </div>
        <?php endif; ?>
    </section>

    <!-- ========== 2. Duyệt theo danh mục ========== -->
    <section class="home-section">
        <h2 class="home-title">Duyệt theo danh mục</h2>
        <div class="cat-grid">
            <?php foreach ($categories as $cat): ?>
                <a class="cat-box" href="/products?tag=<?= urlencode($cat['tag']) ?>"><?= e($cat['name']) ?></a>
            <?php endforeach; ?>
        </div>
    </section>

    <!-- ========== 3. Mới & nổi bật (lưới) ========== -->
    <section class="home-section">
        <div class="home-head">
            <h2 class="home-title">Mới &amp; thịnh hành</h2>
            <a href="/products">Xem tất cả</a>
        </div>

        <div class="card-grid">
            <?php foreach ($newItems as $item): ?>
                <?php $img = homeImage($item); ?>
                <a class="card" href="/product?id=<?= e($item['id']) ?>">
                    <div class="card-img">
                        <?php if ($img !== ''): ?>
                            <img src="<?= e($img) ?>" alt="<?= e($item['name']) ?>">
                        <?php else: ?>
                            <div class="no-img"></div>
                        <?php endif; ?>
                    </div>
                    <div class="card-body">
                        <div class="card-name"><?= e($item['name']) ?></div>
                        <div class="card-price"><?= e(homePrice($item)) ?></div>
                    </div>
                </a>
            <?php endforeach; ?>
        </div>
    </section>

    <!-- ========== 4. Bán chạy (danh sách) + Cộng đồng ========== -->
    <section class="home-section home-two-col">
        <div>
            <h2 class="home-title">Bán chạy nhất</h2>
            <?php foreach ($topItems as $n => $item): ?>
                <?php $img = homeImage($item); ?>
                <a class="row-item" href="/product?id=<?= e($item['id']) ?>">
                    <span class="row-rank"><?= $n + 1 ?></span>
                    <div class="row-thumb">
                        <?php if ($img !== ''): ?>
                            <img src="<?= e($img) ?>" alt="<?= e($item['name']) ?>">
                        <?php else: ?>
                            <div class="no-img"></div>
                        <?php endif; ?>
                    </div>
                    <span class="row-name"><?= e($item['name']) ?></span>
                    <span class="row-price"><?= e(homePrice($item)) ?></span>
                </a>
            <?php endforeach; ?>
        </div>

        <aside class="home-side">
            <h2 class="home-title">Cộng đồng</h2>
            <div class="side-box">
                <h3>Tin tức &amp; thảo luận</h3>
                <p>Xem tin mới, hướng dẫn, đánh giá và thảo luận từ người chơi.</p>
                <a class="btn-blue" href="/news">Vào Community Hub</a>
            </div>
            <div class="side-box">
                <h3>Cần hỗ trợ?</h3>
                <p>Xem các câu hỏi thường gặp hoặc đặt câu hỏi cho cộng đồng.</p>
                <a class="btn-blue" href="/faq">FAQ</a>
                <a class="btn-blue" href="/qa">Hỏi đáp</a>
            </div>
        </aside>
    </section>

</div>
