
<?php
require_once __DIR__ . '/../../Helpers/settings_data.php';
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

require_once __DIR__ . '/../../Helpers/product_data.php';
require_once __DIR__ . '/../../Helpers/csrf.php';

$requestPath = rtrim((string) parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH), '/') ?: '/';
if (strpos($requestPath, '/public/') === 0) {
    $requestPath = substr($requestPath, strlen('/public'));
}
$routeNames = [
    '/' => 'home',
    '/home' => 'home',
    '/products' => 'products',
    '/product' => 'product',
    '/cart' => 'cart',
    '/login' => 'login',
    '/register' => 'register',
    '/admin/products' => 'admin_products',
    '/admin/orders' => 'admin_orders',
    '/user/orders' => 'user',
    '/news' => 'news',
    '/news/detail' => 'news_detail',
    '/about' => 'about',
    '/faq' => 'faq',
    '/faq/detail' => 'faq',
    '/qa' => 'qa',
    '/qa/detail' => 'qa',
    '/user' => 'user',
    '/admin/qa' => 'admin_qa',
    '/admin/faqs' => 'admin_faqs',
    '/contact' => 'contact',
    '/admin' => 'admin'
];
$currRoute = $routeNames[$requestPath] ?? 'home';
$scripts = is_array($scripts ?? null) ? $scripts : [];
if (in_array($currRoute, ['products', 'product', 'cart'], true)) {
    $scripts[] = '/public/assets/js/store-cookie-api.js';
}
$navbarScript = '/public/assets/js/navbar.js';
$navbarScriptFile = dirname(__DIR__, 3) . '/public/assets/js/navbar.js';
if (is_file($navbarScriptFile)) {
    $navbarScript .= '?v=' . (string) filemtime($navbarScriptFile);
}
$scripts[] = $navbarScript;
$scripts = array_values(array_unique($scripts));

$isActive = static function (string $route) use ($currRoute): bool {
    return $currRoute === $route;
};

$loggedInUser = currentAuthenticatedUser();
$isLoggedIn = !empty($loggedInUser);
$isAdmin = isAdminUser($loggedInUser);

$userLabel = $isLoggedIn
    ? htmlspecialchars(
        (string) (is_array($loggedInUser)
            ? ($loggedInUser['name'] ?? $loggedInUser['username'] ?? 'User')
            : $loggedInUser),
        ENT_QUOTES,
        'UTF-8'
    )
    : 'Đăng nhập';
$userHref = BASE_URL . ($isLoggedIn ? '/user' : '/login');
$userRouteKey = $isLoggedIn ? 'user' : 'login';
$safeTitle = htmlspecialchars((string) ($pageTitle ?? 'SteamProject'), ENT_QUOTES, 'UTF-8');
$safeCurrRoute = htmlspecialchars($currRoute, ENT_QUOTES, 'UTF-8');
?>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="<?= e(getSettings()['intro']) ?>">
    <meta name="csrf-token" content="<?= htmlspecialchars(csrf_token(), ENT_QUOTES, 'UTF-8') ?>">
    <title><?= htmlspecialchars($pageTitle ?? 'SteamProject') ?></title>

    <?php foreach ($vendorStyles ?? [] as $css): ?>
        <link rel="stylesheet" href="<?= htmlspecialchars($css) ?>">
    <?php endforeach; ?>

    <link rel="stylesheet" href="/public/assets/css/layout.css">
    <link rel="stylesheet" href="/public/assets/css/style.css">

    <?php foreach ($styles ?? [] as $css): ?>
        <link rel="stylesheet" href="<?= htmlspecialchars($css) ?>">
    <?php endforeach; ?>
</head>
<body>
  <?php require __DIR__ . '/header.php'; ?>

  <main class="content-wrap">
    <?= $content ?? '' ?>
  </main>
  <?php if ($isAdmin): ?>
  <div class="globalSwitchWrap">
    <nav class="modeSwitchBar" aria-label="Chuyển đổi chế độ Admin / Store">
      <span class="modeSwitchLabel">
        Chế độ hiện tại: <strong><?= $isAdmin ? 'Admin' : ($isLoggedIn ? 'User thường' : 'Khách') ?></strong>
      </span>

      <div class="modeSwitchControls">
        <?php if ($isAdmin): ?>
        <a
          href="<?= htmlspecialchars(BASE_URL, ENT_QUOTES, 'UTF-8') ?>/admin/products"
          class="modeSwitchBtn <?= $isActive('admin_products') ? 'is-active' : '' ?>"
        >
          Admin Sản phẩm
        </a>

        <a
          href="<?= htmlspecialchars(BASE_URL, ENT_QUOTES, 'UTF-8') ?>/admin/qa"
          class="modeSwitchBtn <?= $isActive('admin_qa') ? 'is-active' : '' ?>"
        >
          Admin Q&amp;A
        </a>
        <a
          href="<?= htmlspecialchars(BASE_URL, ENT_QUOTES, 'UTF-8') ?>/admin/orders"
          class="modeSwitchBtn <?= $isActive('admin_orders') ? 'is-active' : '' ?>"
        >
          Admin Giỏ hàng &amp; đơn hàng
        </a>
        <?php endif; ?>

        <a
          href="<?= htmlspecialchars(BASE_URL, ENT_QUOTES, 'UTF-8') ?>/products"
          class="modeSwitchBtn <?= $isActive('products') ? 'is-active' : '' ?>"
        >
          Store Sản phẩm
        </a>

        <?php if ($isLoggedIn): ?>
          <form method="POST" action="<?= htmlspecialchars(BASE_URL, ENT_QUOTES, 'UTF-8') ?>/logout" class="modeSwitchForm">
            <?= csrf_field() ?>
            <button type="submit" class="modeSwitchToggleBtn">Đăng xuất</button>
          </form>
        <?php endif; ?>
      </div>
    </nav>
  </div>
  <?php endif; ?>
  <?php include_once __DIR__ . '/footer.php'; ?>

  <?php foreach ($scripts ?? [] as $js): ?>
    <script src="<?= htmlspecialchars($js, ENT_QUOTES, 'UTF-8') ?>" defer></script>
  <?php endforeach; ?>
  
</body>
</html>
