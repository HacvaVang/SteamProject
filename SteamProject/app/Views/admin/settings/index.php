<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';
require_once __DIR__ . '/../../../Helpers/settings_data.php';
require_once __DIR__ . '/../../../Helpers/upload.php';
if (!$isAdmin) { require __DIR__ . '/../partials/locked.php'; return; }
$activeMenu = 'settings';
$adminCrumb = ['Thông tin website'];
$adminHeading = 'Quản lý nội dung website';
$styles = ['/public/assets/css/admin-content.css'];
$scripts = ['/public/assets/js/admin.js'];
$settings = getSettings();
$errors = [];
$fields = ['site_name', 'hero_title', 'hero_subtitle', 'intro', 'phone', 'email', 'address', 'open_hours', 'facebook', 'footer_text'];
if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST') {
    $new = $settings;
    foreach ($fields as $key) { $new[$key] = is_string($_POST[$key] ?? null) ? trim($_POST[$key]) : ''; }
    if (!csrf_check()) { $errors[] = 'Phiên làm việc hết hạn. Hãy tải lại trang.'; }
    if (mb_strlen($new['site_name']) < 3 || mb_strlen($new['site_name']) > 50) { $errors[] = 'Tên website: 3–50 ký tự.'; }
    if (mb_strlen($new['hero_title']) < 3 || mb_strlen($new['hero_title']) > 100) { $errors[] = 'Tiêu đề trang chủ: 3–100 ký tự.'; }
    if (mb_strlen($new['hero_subtitle']) > 200) { $errors[] = 'Mô tả trang chủ tối đa 200 ký tự.'; }
    if (mb_strlen($new['intro']) < 10 || mb_strlen($new['intro']) > 1000) { $errors[] = 'Giới thiệu: 10–1000 ký tự.'; }
    if (!preg_match('/^[0-9 +()\-]{9,15}$/D', $new['phone'])) { $errors[] = 'Số điện thoại không hợp lệ.'; }
    if (!filter_var($new['email'], FILTER_VALIDATE_EMAIL) || mb_strlen($new['email']) > 254) { $errors[] = 'Email không hợp lệ.'; }
    if (mb_strlen($new['address']) < 5 || mb_strlen($new['address']) > 200) { $errors[] = 'Địa chỉ: 5–200 ký tự.'; }
    if (mb_strlen($new['open_hours']) > 100) { $errors[] = 'Giờ làm việc tối đa 100 ký tự.'; }
    if ($new['facebook'] !== '' && (!filter_var($new['facebook'], FILTER_VALIDATE_URL) || !preg_match('#^https?://#i', $new['facebook']))) { $errors[] = 'Facebook cần dùng đường dẫn HTTP/HTTPS hợp lệ.'; }
    if (mb_strlen($new['footer_text']) > 150) { $errors[] = 'Chân trang tối đa 150 ký tự.'; }
    $uploaded = [];
    if (!$errors) {
        foreach (['logo', 'hero_image'] as $field) {
            $uploadError = '';
            $path = uploadImage($_FILES[$field] ?? ['error' => UPLOAD_ERR_NO_FILE], 'site', $uploadError);
            if ($uploadError !== '') { $errors[] = ($field === 'logo' ? 'Logo' : 'Banner') . ': ' . $uploadError; }
            if ($path !== '') { $uploaded[$field] = $path; $new[$field] = $path; }
        }
    }
    if (!$errors && saveSettings($new)) {
        foreach ($uploaded as $field => $path) { deleteUploadedImage((string) $settings[$field]); }
        header('Location: /admin/settings?msg=saved'); exit;
    }
    foreach ($uploaded as $path) { deleteUploadedImage($path); }
    if (!$errors) { $errors[] = 'Không lưu được dữ liệu. Hãy kiểm tra cấu hình MySQL/quyền thư mục dữ liệu.'; }
    $settings = $new;
}
$v = static function (string $key) use (&$settings): string { return e($settings[$key] ?? ''); };
$inputClass = 'w-full rounded border-[1.5px] border-stroke bg-transparent px-4 py-3 font-medium text-black outline-none focus:border-primary';
$labelClass = 'mb-2 block font-medium text-black';
?>
<div class="rounded-sm border border-stroke bg-white shadow-default">
  <div class="border-b border-stroke px-6 py-4"><h2 class="font-medium text-black">Nội dung trang chủ, liên hệ, logo và chân trang</h2><p class="mt-2 text-sm text-gray-500">Thay đổi tại đây sẽ hiển thị trên các trang công khai.</p></div>
  <form id="settingsForm" method="post" action="/admin/settings" enctype="multipart/form-data" class="p-6" novalidate>
    <?= csrf_field() ?>
    <?php if (($_GET['msg'] ?? '') === 'saved'): ?><p class="adminAlertSuccess mb-4" role="status">Đã lưu thay đổi.</p><?php endif; ?>
    <?php if ($errors): ?><div class="adminAlertError mb-4" role="alert"><?php foreach ($errors as $err): ?><p><?= e($err) ?></p><?php endforeach; ?></div><?php endif; ?>
    <div id="settingsError" class="adminAlertError mb-4" role="alert"></div>
    <h3 class="mb-4 text-base font-semibold text-gray-800">Thông tin chung</h3>
    <div class="adminFormGrid">
      <?php foreach ([
        'site_name'=>['Tên website',50,'text'], 'phone'=>['Số điện thoại',15,'tel'],
        'email'=>['Email',254,'email'], 'address'=>['Địa chỉ',200,'text'],
        'open_hours'=>['Giờ làm việc',100,'text'], 'facebook'=>['Facebook (không bắt buộc)',255,'url']
      ] as $key=>[$label,$max,$type]): ?>
        <div class="adminField"><label for="<?= $key ?>" class="<?= $labelClass ?>"><?= e($label) ?></label>
        <input id="<?= $key ?>" name="<?= $key ?>" type="<?= $type ?>" maxlength="<?= $max ?>" value="<?= $v($key) ?>" class="<?= $inputClass ?>" <?= $key==='facebook'?'':'required' ?>></div>
      <?php endforeach; ?>
    </div>
    <h3 class="mb-4 mt-6 text-base font-semibold text-gray-800">Trang chủ</h3>
    <div class="adminFormGrid">
      <div class="adminField"><label class="<?= $labelClass ?>" for="hero_title">Tiêu đề chính</label><input class="<?= $inputClass ?>" id="hero_title" name="hero_title" maxlength="100" value="<?= $v('hero_title') ?>" required></div>
      <div class="adminField"><label class="<?= $labelClass ?>" for="hero_subtitle">Mô tả ngắn</label><input class="<?= $inputClass ?>" id="hero_subtitle" name="hero_subtitle" maxlength="200" value="<?= $v('hero_subtitle') ?>"></div>
    </div>
    <h3 class="mb-4 mt-6 text-base font-semibold text-gray-800">Giới thiệu và chân trang</h3>
    <div class="adminField"><label class="<?= $labelClass ?>" for="intro">Nội dung giới thiệu</label>
      <textarea class="<?= $inputClass ?>" id="intro" name="intro" rows="5" maxlength="1000" required><?= $v('intro') ?></textarea></div>
    <div class="adminField"><label class="<?= $labelClass ?>" for="footer_text">Chữ chân trang</label>
      <input class="<?= $inputClass ?>" type="text" id="footer_text" name="footer_text" maxlength="150" value="<?= $v('footer_text') ?>"></div>
    <h3 class="mb-4 mt-6 text-base font-semibold text-gray-800">Hình ảnh lưu trên server</h3>
    <div class="adminFormGrid">
      <div class="adminField"><label class="<?= $labelClass ?>" for="logo">Logo (JPG/PNG/GIF/WEBP – tối đa 2MB)</label><input id="logo" name="logo" type="file" accept="image/jpeg,image/png,image/gif,image/webp"><img id="prevLogo" class="siteImagePreview" src="<?= $v('logo') ?>" alt="Logo hiện tại"></div>
      <div class="adminField"><label class="<?= $labelClass ?>" for="hero_image">Banner trang chủ</label><input id="hero_image" name="hero_image" type="file" accept="image/jpeg,image/png,image/gif,image/webp"><img id="prevHero" class="siteImagePreview" src="<?= $v('hero_image') ?>" alt="Banner hiện tại" <?= $settings['hero_image'] === '' ? 'hidden' : '' ?>></div>
    </div>
    <button type="submit" class="adminButton adminButtonPrimary">Lưu thông tin website</button>
  </form>
</div>
