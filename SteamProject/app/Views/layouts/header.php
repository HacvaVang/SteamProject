<?php
require_once __DIR__ . '/../../Helpers/settings_data.php';
$headerSettings = getSettings();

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
  '/user/orders' => 'user',
  '/login' => 'login',
  '/register' => 'register',
  '/admin/products' => 'admin_products',
  '/news' => 'news',
  '/news/detail' => 'news_detail',
  '/about' => 'about',
  '/faq' => 'faq',
  '/faq/detail' => 'faq',
  '/qa' => 'qa',
  '/qa/detail' => 'qa',
  '/user' => 'user',
  '/contact' => 'contact',
];
$currRoute = $routeNames[$requestPath] ?? 'home';

$isActive = static function (string $route) use ($currRoute): bool {
  return $currRoute === $route;
};
?>
<header class="site-header">
  <nav class="navbar" aria-label="Điều hướng chính">

    <!-- Steam Logo -->
    <div class="navbar-brand">
      <a href="/">
        <img src="<?= e($headerSettings['logo']) ?>" alt="<?= e($headerSettings['site_name']) ?>" class="navbar-logo">
      </a>
    </div>

    <!-- Navigation Menu -->
    <ul class="navbar-menu" id="navbar-menu" data-current="<?= $currRoute ?>">
      <?php
        $loggedInUser = $loggedInUser ?? currentAuthenticatedUser();
        $isLoggedIn = !empty($loggedInUser);
        $userDisplayName = $isLoggedIn
          ? (string) (is_array($loggedInUser) ? ($loggedInUser['name'] ?? $loggedInUser['username'] ?? 'User') : ($loggedInUser ?: 'User'))
          : '';
        $userAvatarUrl = $isLoggedIn && is_array($loggedInUser)
          ? trim((string) ($loggedInUser['avatar_url'] ?? ''))
          : '';
        $userLabel = $isLoggedIn
          ? htmlspecialchars($userDisplayName, ENT_QUOTES, 'UTF-8')
          : 'Đăng nhập';
        $userHref = $isLoggedIn ? '/user' : '/login';
        $userRouteKey = $isLoggedIn ? 'user' : 'login';
      ?>
      <?php if ($isLoggedIn): ?>
        <li class="navbar-item navbar-cart <?= $isActive('cart') ? 'active' : '' ?>">
          <a href="/cart" class="navbar-link<?= $isActive('cart') ? ' is-active' : '' ?>">
            Giỏ hàng
          </a>
        </li>
      <?php endif; ?>
      <li
        class="navbar-item navbar-user <?= $isActive($userRouteKey) ? 'active' : '' ?>"
        data-auth-nav
        data-logged-in="<?= $isLoggedIn ? '1' : '0' ?>"
        data-user-name="<?= $isLoggedIn ? $userLabel : '' ?>"
      >
        <a
          href="<?= $userHref ?>"
          class="navbar-link<?= $isActive($userRouteKey) ? ' is-active' : '' ?>"
          data-auth-link
        >
          <?php if ($isLoggedIn): ?>
            <?php if ($userAvatarUrl !== ''): ?>
              <img class="navbar-user-avatar" src="<?= e($userAvatarUrl) ?>" alt="">
            <?php else: ?>
              <span class="navbar-user-avatar navbar-user-avatar-fallback" aria-hidden="true"><?= e(mb_strtoupper(mb_substr($userDisplayName, 0, 1, 'UTF-8'), 'UTF-8')) ?></span>
            <?php endif; ?>
          <?php endif; ?>
          <span class="navbar-user-name"><?= $userLabel ?></span>
        </a>
      </li>

    </ul>

  </nav>
</header>
