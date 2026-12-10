<nav class="userTabs" aria-label="Khu vực tài khoản">
    <a href="/user" class="<?= $activeUserSection === 'profile' ? 'is-active' : '' ?>" <?= $activeUserSection === 'profile' ? 'aria-current="page"' : '' ?>>
        Chỉnh sửa thông tin
    </a>
    <a href="/user/orders" class="<?= $activeUserSection === 'orders' ? 'is-active' : '' ?>" <?= $activeUserSection === 'orders' ? 'aria-current="page"' : '' ?>>
        Đơn hàng đã đặt
    </a>
</nav>
