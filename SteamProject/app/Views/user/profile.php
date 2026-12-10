<?php
$styles = [
    ASSET_URL . '/assets/css/auth.css',
    ASSET_URL . '/assets/css/user.css',
];
$displayName = (string) ($authValues['display_name'] ?? $user['display_name'] ?? $user['user_name']);
$username = (string) ($authValues['username'] ?? $user['user_name']);
$email = (string) ($authValues['email'] ?? $user['email']);
$phone = (string) ($authValues['phone'] ?? $user['phone_number'] ?? '');
$avatarUrl = trim((string) ($user['avatar_url'] ?? ''));
$avatarInitial = mb_strtoupper(mb_substr($displayName, 0, 1));
$activeUserSection = 'profile';
?>

<section class="userPage">
    <header class="userPageHeader">
        <p class="userEyebrow">Tài khoản SteamProject</p>
        <h1>Thông tin cá nhân</h1>
        <p>Quản lý ảnh đại diện, thông tin đăng nhập và bảo mật tài khoản.</p>
    </header>

    <?php require __DIR__ . '/partials/nav.php'; ?>

    <?php if (!empty($authError)): ?>
        <p class="userMessage userMessageError" role="alert"><?= htmlspecialchars($authError, ENT_QUOTES, 'UTF-8') ?></p>
    <?php endif; ?>
    <?php if (!empty($authNotice)): ?>
        <p class="userMessage userMessageSuccess" role="status"><?= htmlspecialchars($authNotice, ENT_QUOTES, 'UTF-8') ?></p>
    <?php endif; ?>

    <div class="userProfileGrid">
        <section class="userCard userAvatarCard" aria-labelledby="avatarHeading">
            <div class="userCardHeading">
                <h2 id="avatarHeading">Ảnh đại diện</h2>
                <p>JPG, PNG, GIF hoặc WEBP; dung lượng tối đa 2MB.</p>
            </div>
            <div class="userAvatarPreview">
                <?php if ($avatarUrl !== ''): ?>
                    <img src="<?= htmlspecialchars($avatarUrl, ENT_QUOTES, 'UTF-8') ?>" alt="Ảnh đại diện của <?= htmlspecialchars($displayName, ENT_QUOTES, 'UTF-8') ?>">
                <?php else: ?>
                    <span aria-label="Chưa có ảnh đại diện"><?= htmlspecialchars($avatarInitial, ENT_QUOTES, 'UTF-8') ?></span>
                <?php endif; ?>
            </div>
            <form action="/user/avatar" method="post" enctype="multipart/form-data" class="userForm">
                <?= csrf_field() ?>
                <label class="userLabel" for="avatar">Chọn ảnh mới</label>
                <input class="userFileInput" type="file" id="avatar" name="avatar" accept="image/jpeg,image/png,image/gif,image/webp" required>
                <button type="submit" class="userPrimaryButton">Tải ảnh đại diện lên</button>
            </form>
        </section>

        <section class="userCard" aria-labelledby="profileHeading">
            <div class="userCardHeading">
                <h2 id="profileHeading">Chỉnh sửa thông tin</h2>
                <p>Nhập mật khẩu hiện tại để xác nhận thay đổi thông tin tài khoản.</p>
            </div>
            <form action="/user" method="post" class="userForm">
                <?= csrf_field() ?>
                <div class="userFormGrid">
                    <div class="userField">
                        <label class="userLabel" for="display_name">Tên hiển thị</label>
                        <input class="userInput" id="display_name" name="display_name" value="<?= htmlspecialchars($displayName, ENT_QUOTES, 'UTF-8') ?>" maxlength="80" required>
                    </div>
                    <div class="userField">
                        <label class="userLabel" for="username">Tên đăng nhập</label>
                        <input class="userInput" id="username" name="username" value="<?= htmlspecialchars($username, ENT_QUOTES, 'UTF-8') ?>" minlength="3" maxlength="50" autocomplete="username" required>
                    </div>
                    <div class="userField">
                        <label class="userLabel" for="email">Email</label>
                        <input class="userInput" id="email" type="email" name="email" value="<?= htmlspecialchars($email, ENT_QUOTES, 'UTF-8') ?>" maxlength="254" autocomplete="email" required>
                    </div>
                    <div class="userField">
                        <label class="userLabel" for="phone">Số điện thoại</label>
                        <input class="userInput" id="phone" type="tel" name="phone" value="<?= htmlspecialchars($phone, ENT_QUOTES, 'UTF-8') ?>" inputmode="numeric" maxlength="10" autocomplete="tel" required>
                    </div>
                    <div class="userField userFieldFull">
                        <label class="userLabel" for="current_password">Mật khẩu hiện tại</label>
                        <input class="userInput" id="current_password" type="password" name="current_password" autocomplete="current-password" required>
                    </div>
                    <div class="userField">
                        <label class="userLabel" for="new_password">Mật khẩu mới <span>(không bắt buộc)</span></label>
                        <input class="userInput" id="new_password" type="password" name="new_password" minlength="8" maxlength="72" autocomplete="new-password">
                    </div>
                    <div class="userField">
                        <label class="userLabel" for="confirm_password">Xác nhận mật khẩu mới</label>
                        <input class="userInput" id="confirm_password" type="password" name="confirm_password" minlength="8" maxlength="72" autocomplete="new-password">
                    </div>
                </div>
                <div class="userFormActions">
                    <button type="submit" class="userPrimaryButton">Lưu thông tin</button>
                </div>
            </form>
        </section>
    </div>

    <form action="/logout" method="post" class="userLogoutForm">
        <?= csrf_field() ?>
        <button type="submit" class="userSecondaryButton">Đăng xuất</button>
    </form>
</section>
