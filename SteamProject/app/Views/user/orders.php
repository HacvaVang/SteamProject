<?php
$styles = [
    ASSET_URL . '/assets/css/auth.css',
    ASSET_URL . '/assets/css/user.css',
];
$activeUserSection = 'orders';
$statusLabels = [
    'pending' => 'Chờ xử lý',
    'processing' => 'Đang xử lý',
    'completed' => 'Hoàn tất',
    'cancelled' => 'Đã hủy',
];
?>

<section class="userPage">
    <header class="userPageHeader">
        <p class="userEyebrow">Tài khoản SteamProject</p>
        <h1>Đơn hàng đã đặt</h1>
        <p>Theo dõi trạng thái và xem lại các sản phẩm trong đơn hàng của bạn.</p>
    </header>

    <?php require __DIR__ . '/partials/nav.php'; ?>

    <?php if (!empty($authError)): ?>
        <p class="userMessage userMessageError" role="alert"><?= htmlspecialchars($authError, ENT_QUOTES, 'UTF-8') ?></p>
    <?php endif; ?>
    <?php if (!empty($authNotice)): ?>
        <p class="userMessage userMessageSuccess" role="status"><?= htmlspecialchars($authNotice, ENT_QUOTES, 'UTF-8') ?></p>
    <?php endif; ?>

    <?php if ($orders === []): ?>
        <section class="userCard userOrdersEmpty">
            <h2>Bạn chưa có đơn hàng</h2>
            <p>Các đơn hàng hoàn tất từ giỏ hàng sẽ xuất hiện tại đây.</p>
            <a class="userPrimaryButton" href="/products">Khám phá cửa hàng</a>
        </section>
    <?php else: ?>
        <div class="userOrdersList">
            <?php foreach ($orders as $order): ?>
                <?php
                $status = (string) ($order['status'] ?? '');
                $createdAt = strtotime((string) ($order['created_at'] ?? ''));
                ?>
                <article class="userCard userOrderCard">
                    <header class="userOrderHeader">
                        <div>
                            <h2>Đơn hàng #<?= (int) $order['order_id'] ?></h2>
                            <p><?= $createdAt === false ? htmlspecialchars((string) $order['created_at'], ENT_QUOTES, 'UTF-8') : date('d/m/Y H:i', $createdAt) ?></p>
                        </div>
                        <span class="userOrderStatus status-<?= htmlspecialchars($status, ENT_QUOTES, 'UTF-8') ?>">
                            <?= htmlspecialchars($statusLabels[$status] ?? $status, ENT_QUOTES, 'UTF-8') ?>
                        </span>
                    </header>
                    <div class="userOrderItems">
                        <?php foreach ($order['items'] as $item): ?>
                            <div class="userOrderItem">
                                <span>
                                    <?= htmlspecialchars((string) $item['game_name'], ENT_QUOTES, 'UTF-8') ?>
                                    <small>× <?= (int) $item['quantity'] ?></small>
                                </span>
                                <strong><?= number_format((int) $item['line_total'], 0, ',', '.') ?> đ</strong>
                            </div>
                        <?php endforeach; ?>
                    </div>
                    <footer class="userOrderFooter">
                        <span><?= (int) $order['item_count'] ?> sản phẩm</span>
                        <strong>Tổng cộng: <?= number_format((int) $order['total_price'], 0, ',', '.') ?> đ</strong>
                    </footer>
                </article>
            <?php endforeach; ?>
        </div>
    <?php endif; ?>
</section>
