<?php

require_once BASE_PATH . '/app/Controllers/HomeController.php';
require_once BASE_PATH . '/app/Controllers/AuthController.php';
require_once BASE_PATH . '/app/Controllers/CartController.php';
require_once BASE_PATH . '/app/Controllers/NewsController.php';
require_once BASE_PATH . '/app/Controllers/StoreAdminApiController.php';
require_once BASE_PATH . '/app/Controllers/ProductApiController.php';
require_once BASE_PATH . '/app/Controllers/QaController.php';
require_once BASE_PATH . '/app/Controllers/AdminFaqController.php';
require_once BASE_PATH . '/app/Controllers/AdminQaController.php';
require_once BASE_PATH . '/app/Controllers/AdminAboutController.php';
require_once BASE_PATH . '/app/Controllers/AdminUsersController.php';

$authController = new AuthController();
$cartController = new CartController();
$newsController = new NewsController();
$storeAdminApiController = new StoreAdminApiController();
$productApiController = new ProductApiController();
$qaController = new QaController();
$adminFaqController = new AdminFaqController();
$adminQaController = new AdminQaController();
$adminAboutController = new AdminAboutController();
$adminUsersController = new AdminUsersController();

$renderView = static function (string $view, string $title, string $layout = 'main.php'): void {
    $content = '';
    ob_start();
    require BASE_PATH . '/app/Views/' . $view;
    $viewOutput = ob_get_clean();
    if ($content === '') {
        $content = $viewOutput;
    }
    $pageTitle = $title;
    require BASE_PATH . '/app/Views/layouts/' . $layout;
};

$renderAdminView = static function (string $view, string $title, array $viewData = []): void {
    require_once BASE_PATH . '/app/Helpers/product_data.php';
    $isAdmin = isAdminUser();
    // if (!$isAdmin) {
    //     header('Location: ' . BASE_URL . '/login', true, 302);
    //     exit;
    // }
    $pageTitle = $title;
    extract($viewData, EXTR_SKIP);
    ob_start();
    require BASE_PATH . '/app/Views/' . $view;
    $adminContent = ob_get_clean();
    $adminPage = $adminPage ?? $activeMenu ?? '';
    $adminHeading = $adminHeading ?? $title;
    require BASE_PATH . '/app/Views/admin/layouts/main.php';
};

$renderStandaloneView = static function (string $view): void {
    require BASE_PATH . '/app/Views/' . $view;
};

$router->get('/', static function () use ($renderView): void {
    $renderView('home/index.php', 'SteamProject - Trang chủ');
});
$router->get('/home', static function () use ($renderView): void {
    $renderView('home/index.php', 'SteamProject - Trang chủ');
});

$router->get('/about', static function () use ($renderView): void {
    $renderView('about/index.php', 'SteamProject - Về Chúng Tôi');
});

$router->get('/faq', static function () use ($renderView): void {
    $renderView('faq/index.php', 'SteamProject - Những câu hỏi thường được hỏi');
});

$router->get('/faq/detail', static function () use ($renderView): void {
    $renderView('faq/detail.php', 'SteamProject - Những câu hỏi thường được hỏi');
});

$router->get('/qa', static function () use ($renderView): void {
    $renderView('qa/index.php', 'SteamProject - Hỏi Đáp');
});

$router->get('/qa/detail', static function () use ($renderView): void {
    $renderView('qa/detail.php', 'SteamProject - Hỏi Đáp');
});
$router->post('/qa/ask', [$qaController, 'ask']);
$router->post('/qa/answer', [$qaController, 'answer']);


$router->get('/products', static function () use ($renderView): void {
    $renderView('products/index.php', 'SteamProject - Sản phẩm');
});
$router->get('/product', static function () use ($renderView): void {
    $renderView('products/detail.php', 'SteamProject - Chi tiết sản phẩm');
});
$router->get('/cart', static function () use ($renderView): void {
    $renderView('orders/index.php', 'SteamProject - Giỏ hàng');
});
$router->post('/cart/sync', [$cartController, 'sync']);
$router->post('/cart/checkout', [$cartController, 'checkout']);
$router->get('/api/products', [$productApiController, 'index']);
$router->get('/api/session', [$authController, 'sessionStatus']);
$router->post('/api/auth/login', [$authController, 'apiLogin']);
$router->get('/api/admin/products', [$storeAdminApiController, 'products']);
$router->post('/api/admin/products', [$storeAdminApiController, 'products']);
$router->get('/api/admin/commerce', [$storeAdminApiController, 'commerce']);
$router->post('/api/admin/commerce', [$storeAdminApiController, 'commerce']);
$router->get('/admin/products', static function () use ($renderAdminView): void {
    $renderAdminView('admin/products/index.php', 'SteamProject - Quản lý sản phẩm');
});
$router->post('/admin/products', static function () use ($renderAdminView): void {
    $renderAdminView('admin/products/index.php', 'SteamProject - Quản lý sản phẩm');
});
$router->get('/admin/orders', static function () use ($renderAdminView): void {
    $renderAdminView('admin/orders/index.php', 'SteamProject - Giỏ hàng và đơn hàng');
});
$router->post('/admin/orders', static function () use ($renderAdminView): void {
    $renderAdminView('admin/orders/index.php', 'SteamProject - Giỏ hàng và đơn hàng');
});

$router->get('/admin/news', static function () use ($renderAdminView): void {
    $renderAdminView('admin/news/index.php', 'SteamProject - Quản lý tin tức');
});
$router->post('/admin/news', static function () use ($renderAdminView): void {
    $renderAdminView('admin/news/index.php', 'SteamProject - Quản lý tin tức');
});
$router->get('/admin/news/data', [$newsController, 'data']);
$router->post('/admin/news/save', [$newsController, 'save']);
$router->post('/admin/news/delete', [$newsController, 'delete']);
$router->post('/admin/news/comment', [$newsController, 'moderateComment']);
$router->post('/news/comment', [$newsController, 'comment']);
$router->post('/news/post', [$newsController, 'createPost']);
$router->post('/news/post-comment', [$newsController, 'createPostComment']);
$router->post('/admin/news/post', [$newsController, 'moderatePost']);
$router->post('/admin/news/post-comment', [$newsController, 'moderatePostComment']);
$router->post('/admin/news/post-save', [$newsController, 'savePost']);
$router->post('/admin/news/comment-save', [$newsController, 'saveComment']);

$router->get('/admin/qa', static function () use ($renderAdminView, $adminQaController): void {
    $renderAdminView('admin/qa/index.php', 'Steam Admin - Q&A', $adminQaController->index());
});
$router->post('/admin/qa', static function () use ($renderAdminView, $adminQaController): void {
    $renderAdminView('admin/qa/index.php', 'Steam Admin - Q&A', $adminQaController->index());
});
$router->get('/admin/qa/detail', static function () use ($renderAdminView, $adminQaController): void {
    $renderAdminView('admin/qa/detail.php', 'Steam Admin - Q&A', $adminQaController->detail());
});
$router->get('/admin/faqs', static function () use ($renderAdminView, $adminFaqController): void {
    $renderAdminView('admin/faqs/index.php', 'Steam Admin - FAQ', $adminFaqController->index());
});
$router->post('/admin/faqs', static function () use ($renderAdminView, $adminFaqController): void {
    $renderAdminView('admin/faqs/index.php', 'Steam Admin - FAQ', $adminFaqController->index());
});

$router->get('/news', static function () use ($renderView): void {
    $renderView('news/index.php', 'SteamProject - Tin tức');
});
$router->get('/news/detail', static function () use ($renderView): void {
    $renderView('news/detail.php', 'SteamProject - Chi tiết tin tức');
});

/*
================================

================================
*/

$router->get('/contact', static function () use ($renderView): void {
    $renderView('contact/index.php', 'SteamProject - Liên hệ');
});
$router->post('/contact', static function () use ($renderView): void {
    $renderView('contact/index.php', 'SteamProject - Liên hệ');
});

$router->get('/admin/settings', static function () use ($renderAdminView): void {
    $renderAdminView('admin/settings/index.php', 'Thông tin trang');
});

$router->get('/admin', static function (): void {
    header('Location: /admin/settings', true, 302);
    exit;
});
$router->post('/admin/settings', static function () use ($renderAdminView): void {
    $renderAdminView('admin/settings/index.php', 'Thông tin trang');
});
$router->get('/admin/about', static function () use ($renderAdminView, $adminAboutController): void {
    $renderAdminView('admin/about/index.php', 'Quản lý trang About', $adminAboutController->index());
});
$router->post('/admin/about', static function () use ($renderAdminView, $adminAboutController): void {
    $renderAdminView('admin/about/index.php', 'Quản lý trang About', $adminAboutController->index());
});
$router->get('/admin/users', static function () use ($renderAdminView, $adminUsersController): void {
    $renderAdminView('admin/users/index.php', 'Quản lý thành viên', $adminUsersController->index());
});
$router->post('/admin/users', static function () use ($renderAdminView, $adminUsersController): void {
    $renderAdminView('admin/users/index.php', 'Quản lý thành viên', $adminUsersController->index());
});

$router->get('/admin/contacts', static function () use ($renderAdminView): void {
    $renderAdminView('admin/contacts/index.php', 'Quản lý liên hệ');
});
$router->post('/admin/contacts', static function () use ($renderAdminView): void {
    $renderAdminView('admin/contacts/index.php', 'Quản lý liên hệ');
});
$router->get('/admin/contacts/detail', static function () use ($renderAdminView): void {
    $renderAdminView('admin/contacts/detail.php', 'Chi tiết liên hệ');
});

$router->get('/contact', static function () use ($renderView): void {
    $renderView('contact/index.php', 'SteamProject - Liên hệ');
});
$router->post('/contact', static function () use ($renderView): void {
    $renderView('contact/index.php', 'SteamProject - Liên hệ');
});

/*
================================

================================
*/

$router->get('/login', [$authController, 'showLogin']);
$router->post('/login', [$authController, 'login']);
$router->get('/register', [$authController, 'showRegister']);
$router->post('/register', [$authController, 'register']);
$router->get('/user', [$authController, 'profile']);
$router->post('/user', [$authController, 'updateProfile']);
$router->post('/user/avatar', [$authController, 'updateAvatar']);
$router->get('/user/orders', [$authController, 'orders']);
$router->post('/logout', [$authController, 'logout']);
$router->post('/logout', [$authController, 'logout']);

$router->post('/mode', static function (): void {
    $targetMode = (string) ($_POST['switch_mode'] ?? '');
    $returnPage = preg_replace('/[^a-zA-Z0-9_-]/', '', (string) ($_POST['return_page'] ?? 'home'));
    $returnPaths = [
        'home' => BASE_URL . '/',
        'products' => BASE_URL . '/products',
        'product' => BASE_URL . '/product',
        'cart' => BASE_URL . '/cart',
        'login' => BASE_URL . '/login',
        'register' => BASE_URL . '/register',
        'admin_products' => BASE_URL . '/admin/products',
        'admin_orders' => BASE_URL . '/admin/orders',
        'admin_news' => BASE_URL . '/admin/news',
        'news' => BASE_URL . '/news',
        'news_detail' => BASE_URL . '/news/detail',
        'about' => BASE_URL . '/about',
        'forums' => BASE_URL . '/forums',
        'faq' => BASE_URL . '/faq',
        'user' => BASE_URL . '/user',
        'qa' => BASE_URL . '/qa',
        'admin_qa' => BASE_URL . '/admin/qa'
    ];
    $returnPath = $returnPaths[$returnPage] ?? BASE_URL . '/';

    if ($targetMode === 'guest') {
        unset($_SESSION['user'], $_SESSION['force_user']);
        if (in_array($returnPage, ['admin_products', 'admin_orders', 'cart', 'user'], true)) {
            $returnPath = BASE_URL . '/products';
        }
    } elseif ($targetMode === 'grant_admin') {
        unset($_SESSION['force_user']);
        if (!isset($_SESSION['user']) || !is_array($_SESSION['user'])) {
            $_SESSION['user'] = [
                'username' => 'admin',
                'name' => 'Admin',
                'role' => 'admin',
            ];
        } else {
            $_SESSION['user']['role'] = 'admin';
        }
    } elseif ($targetMode === 'revoke_admin') {
        $_SESSION['force_user'] = true;
        if (!isset($_SESSION['user']) || !is_array($_SESSION['user'])) {
            $_SESSION['user'] = [
                'username' => 'user',
                'name' => 'User',
                'role' => 'user',
            ];
        } else {
            $_SESSION['user']['role'] = 'user';
            if (strtolower((string) ($_SESSION['user']['username'] ?? '')) === 'admin') {
                $_SESSION['user']['username'] = 'user';
            }
            if (strtolower((string) ($_SESSION['user']['name'] ?? '')) === 'admin') {
                $_SESSION['user']['name'] = 'User';
            }
        }
        if (in_array($returnPage, ['admin_products', 'admin_orders'], true)) {
            $returnPath = BASE_URL . '/products';
        }
    }

    header('Location: ' . $returnPath);
    exit;
});
