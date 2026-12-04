<?php
$styles = [
    ASSET_URL . '/assets/css/auth.css',
    ASSET_URL . '/assets/css/register.css',
];
$displayName = (string) ($authValues['display_name'] ?? $user['display_name'] ?? $user['user_name']);
$username = (string) ($authValues['username'] ?? $user['user_name']);
$email = (string) ($authValues['email'] ?? $user['email']);
$phone = (string) ($authValues['phone'] ?? $user['phone_number'] ?? '');
?>

<section class="register-wrapper">
    <div class="register-card">
        <h1 class="register-title">Thông tin tài khoản</h1>
        <?php if (!empty($authError)): ?>
            <p class="loginError" role="alert"><?= htmlspecialchars($authError, ENT_QUOTES, 'UTF-8') ?></p>
        <?php endif; ?>
        <?php if (!empty($authNotice)): ?>
            <p class="loginSuccess" role="status"><?= htmlspecialchars($authNotice, ENT_QUOTES, 'UTF-8') ?></p>
        <?php endif; ?>

        <form action="/user" method="post">
            <?= csrf_field() ?>
            <div class="form-group">
                <label for="display_name" class="register-label">Tên hiển thị</label>
                <input id="display_name" name="display_name" class="register-input" value="<?= htmlspecialchars($displayName, ENT_QUOTES, 'UTF-8') ?>" maxlength="80" required>
            </div>
            <div class="form-group">
                <label for="username" class="register-label">Tên đăng nhập</label>
                <input id="username" name="username" class="register-input" value="<?= htmlspecialchars($username, ENT_QUOTES, 'UTF-8') ?>" minlength="3" maxlength="50" autocomplete="username" required>
            </div>
            <div class="form-group">
                <label for="email" class="register-label">Email</label>
                <input id="email" type="email" name="email" class="register-input" value="<?= htmlspecialchars($email, ENT_QUOTES, 'UTF-8') ?>" maxlength="254" autocomplete="email" required>
            </div>
            <div class="form-group">
                <label for="phone" class="register-label">Số điện thoại</label>
                <input id="phone" type="tel" name="phone" class="register-input" value="<?= htmlspecialchars($phone, ENT_QUOTES, 'UTF-8') ?>" inputmode="numeric" maxlength="10" autocomplete="tel" required>
            </div>
            <div class="form-group">
                <label for="current_password" class="register-label">Mật khẩu hiện tại</label>
                <input id="current_password" type="password" name="current_password" class="register-input" autocomplete="current-password" required>
            </div>
            <div class="form-group">
                <label for="new_password" class="register-label">Mật khẩu mới (để trống nếu không đổi)</label>
                <input id="new_password" type="password" name="new_password" class="register-input" minlength="8" maxlength="72" autocomplete="new-password">
            </div>
            <div class="form-group">
                <label for="confirm_password" class="register-label">Xác nhận mật khẩu mới</label>
                <input id="confirm_password" type="password" name="confirm_password" class="register-input" minlength="8" maxlength="72" autocomplete="new-password">
            </div>
            <div class="register-actions">
                <button type="submit" class="register-submit">Lưu thay đổi</button>
            </div>
        </form>

        <form action="/logout" method="post" class="register-actions">
            <?= csrf_field() ?>
            <button type="submit" class="register-clear">Đăng xuất</button>
        </form>
    </div>
</section>
