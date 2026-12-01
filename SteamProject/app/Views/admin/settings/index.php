<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';
require_once __DIR__ . '/../../../Helpers/settings_data.php';
require_once __DIR__ . '/../../../Helpers/upload.php';

if (!$isAdmin) {
    require __DIR__ . '/../partials/locked.php';
    return;
}

$activeMenu = 'settings';
$scripts    = ['/public/assets/js/admin.js'];

$settings = getSettings();
$errors   = [];
$fields   = ['site_name', 'hero_title', 'hero_subtitle', 'intro', 'phone', 'email',
             'address', 'open_hours', 'facebook', 'footer_text'];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!csrf_check()) {
        $errors[] = 'Phiên làm việc đã hết hạn, hãy tải lại trang.';
    } else {
        $new = $settings;
        foreach ($fields as $k) {
            $new[$k] = trim((string) ($_POST[$k] ?? ''));
        }

        // ---- Kiểm tra dữ liệu phía server ----
        $len = function ($key) use ($new) { return mb_strlen($new[$key]); };
        if ($len('site_name') < 3 || $len('site_name') > 50) {
            $errors[] = 'Tên website phải từ 3 đến 50 ký tự.';
        }
        if ($len('hero_title') > 100) { $errors[] = 'Tiêu đề trang chủ tối đa 100 ký tự.'; }
        if ($len('hero_subtitle') > 200) { $errors[] = 'Mô tả ngắn tối đa 200 ký tự.'; }
        if ($len('intro') < 10 || $len('intro') > 1000) {
            $errors[] = 'Nội dung giới thiệu phải từ 10 đến 1000 ký tự.';
        }
        if (!preg_match('/^[0-9 +()-]{9,15}$/', $new['phone'])) {
            $errors[] = 'Số điện thoại không hợp lệ (9-15 ký tự số).';
        }
        if (!filter_var($new['email'], FILTER_VALIDATE_EMAIL)) {
            $errors[] = 'Email không hợp lệ.';
        }
        if ($len('address') < 5 || $len('address') > 200) {
            $errors[] = 'Địa chỉ phải từ 5 đến 200 ký tự.';
        }
        if ($len('open_hours') > 100) { $errors[] = 'Giờ làm việc tối đa 100 ký tự.'; }
        if ($new['facebook'] !== '' && !filter_var($new['facebook'], FILTER_VALIDATE_URL)) {
            $errors[] = 'Link Facebook không hợp lệ.';
        }
        if ($len('footer_text') > 150) { $errors[] = 'Chữ chân trang tối đa 150 ký tự.'; }

        // ---- Upload ảnh (logo, banner) ----
        $newImages = [];
        if (!$errors) {
            foreach (['logo', 'hero_image'] as $imgKey) {
                $err  = '';
                $file = $_FILES[$imgKey] ?? ['error' => UPLOAD_ERR_NO_FILE];
                $path = uploadImage($file, 'site', $err);
                if ($err !== '') {
                    $errors[] = ($imgKey === 'logo' ? 'Logo: ' : 'Banner: ') . $err;
                } elseif ($path !== '') {
                    $newImages[$imgKey] = $path;
                }
            }
        }

        if (!$errors) {
            foreach ($newImages as $imgKey => $path) {
                deleteUploadedImage($new[$imgKey]); 
                $new[$imgKey] = $path;
            }
            if (saveSettings($new)) {
                header('Location: /admin/settings?msg=saved');
                exit;
            }
            $errors[] = 'Không lưu được dữ liệu.';
        }
        $settings = $new;
    }
}

$saved = ($_GET['msg'] ?? '') === 'saved';
$v = function ($key) use ($settings) { return e($settings[$key]); };

$inputClass = 'w-full rounded border-[1.5px] border-stroke bg-transparent px-5 py-3 font-medium text-black outline-none transition focus:border-primary';
$labelClass = 'mb-2.5 block font-medium text-black';
?>
<div class="rounded-sm border border-stroke bg-white shadow-default">
    <div class="border-b border-stroke px-6.5 py-4">
        <h3 class="font-medium text-black">Thông tin các trang (Trang chủ, Giới thiệu, Liên hệ, chân trang)</h3>
    </div>

    <form id="settingsForm" method="POST" action="/admin/settings" enctype="multipart/form-data" class="p-6.5" novalidate>
        <?= csrf_field() ?>

        <?php if ($saved): ?>
            <p class="mb-4 rounded bg-success bg-opacity-10 px-4 py-3 text-success" role="status">Đã lưu thay đổi.</p>
        <?php endif; ?>
        <?php if ($errors): ?>
            <div class="mb-4 rounded bg-danger bg-opacity-10 px-4 py-3 text-danger" role="alert">
                <?php foreach ($errors as $er): ?><div><?= e($er) ?></div><?php endforeach; ?>
            </div>
        <?php endif; ?>
        <div id="settingsError" class="mb-4 text-danger" role="alert"></div>

        <h4 class="mb-4 text-lg font-semibold text-black">Thông tin chung</h4>
        <div class="mb-4.5 grid grid-cols-1 gap-6 xl:grid-cols-2">
            <div>
                <label class="<?= $labelClass ?>" for="site_name">Tên website</label>
                <input id="site_name" name="site_name" type="text" maxlength="50" class="<?= $inputClass ?>" value="<?= $v('site_name') ?>">
            </div>
            <div>
                <label class="<?= $labelClass ?>" for="open_hours">Giờ làm việc</label>
                <input id="open_hours" name="open_hours" type="text" maxlength="100" class="<?= $inputClass ?>" value="<?= $v('open_hours') ?>">
            </div>
            <div>
                <label class="<?= $labelClass ?>" for="phone">Số điện thoại</label>
                <input id="phone" name="phone" type="text" maxlength="15" class="<?= $inputClass ?>" value="<?= $v('phone') ?>">
            </div>
            <div>
                <label class="<?= $labelClass ?>" for="email">Email</label>
                <input id="email" name="email" type="email" class="<?= $inputClass ?>" value="<?= $v('email') ?>">
            </div>
            <div>
                <label class="<?= $labelClass ?>" for="address">Địa chỉ công ty</label>
                <input id="address" name="address" type="text" maxlength="200" class="<?= $inputClass ?>" value="<?= $v('address') ?>">
            </div>
            <div>
                <label class="<?= $labelClass ?>" for="facebook">Link Facebook (không bắt buộc)</label>
                <input id="facebook" name="facebook" type="url" class="<?= $inputClass ?>" value="<?= $v('facebook') ?>" placeholder="https://facebook.com/...">
            </div>
        </div>

        <h4 class="mb-4 mt-6 text-lg font-semibold text-black">Trang chủ</h4>
        <div class="mb-4.5">
            <label class="<?= $labelClass ?>" for="hero_title">Tiêu đề trang chủ</label>
            <input id="hero_title" name="hero_title" type="text" maxlength="100" class="<?= $inputClass ?>" value="<?= $v('hero_title') ?>">
        </div>
        <div class="mb-4.5">
            <label class="<?= $labelClass ?>" for="hero_subtitle">Mô tả ngắn</label>
            <input id="hero_subtitle" name="hero_subtitle" type="text" maxlength="200" class="<?= $inputClass ?>" value="<?= $v('hero_subtitle') ?>">
        </div>

        <h4 class="mb-4 mt-6 text-lg font-semibold text-black">Trang Giới thiệu & chân trang</h4>
        <div class="mb-4.5">
            <label class="<?= $labelClass ?>" for="intro">Nội dung giới thiệu</label>
            <textarea id="intro" name="intro" rows="5" maxlength="1000" class="<?= $inputClass ?>"><?= $v('intro') ?></textarea>
        </div>
        <div class="mb-4.5">
            <label class="<?= $labelClass ?>" for="footer_text">Chữ chân trang</label>
            <input id="footer_text" name="footer_text" type="text" maxlength="150" class="<?= $inputClass ?>" value="<?= $v('footer_text') ?>">
        </div>

        <h4 class="mb-4 mt-6 text-lg font-semibold text-black">Hình ảnh</h4>
        <div class="mb-6 grid grid-cols-1 gap-6 xl:grid-cols-2">
            <div>
                <label class="<?= $labelClass ?>" for="logo">Logo (JPG/PNG/GIF/WEBP, tối đa 2MB)</label>
                <input id="logo" name="logo" type="file" accept="image/png,image/jpeg,image/gif,image/webp" class="w-full rounded border-[1.5px] border-stroke p-2">
                <img id="prevLogo" class="admin-preview" src="<?= $v('logo') ?>" alt="Logo hiện tại">
            </div>
            <div>
                <label class="<?= $labelClass ?>" for="hero_image">Ảnh banner trang chủ</label>
                <input id="hero_image" name="hero_image" type="file" accept="image/png,image/jpeg,image/gif,image/webp" class="w-full rounded border-[1.5px] border-stroke p-2">
                <img id="prevHero" class="admin-preview" src="<?= $v('hero_image') ?>" alt="Banner hiện tại" <?= $settings['hero_image'] === '' ? 'hidden' : '' ?>>
            </div>
        </div>

        <button type="submit" class="inline-flex items-center justify-center rounded bg-primary px-8 py-3 font-medium text-white hover:bg-opacity-90">
            Lưu thay đổi
        </button>
    </form>
</div>