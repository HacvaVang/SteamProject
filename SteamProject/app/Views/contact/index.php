<?php
require_once __DIR__ . '/../../Helpers/functions.php';
require_once __DIR__ . '/../../Helpers/csrf.php';
require_once __DIR__ . '/../../Helpers/settings_data.php';
require_once __DIR__ . '/../../Helpers/contact_data.php';

$styles = ['/public/assets/css/support.css', '/public/assets/css/contact.css'];
$scripts = ['/public/assets/js/contact.js'];
$s = getSettings();
$form = ['name' => '', 'email' => '', 'phone' => '', 'subject' => '', 'message' => ''];
$errors = [];
if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST') {
    foreach ($form as $key => $_) {
        $form[$key] = is_string($_POST[$key] ?? null) ? trim($_POST[$key]) : '';
    }
    if (!csrf_check()) { $errors['form'] = 'Phiên đăng nhập hết hạn, vui lòng tải lại trang.'; }
    // Honeypot: quietly discard non-human submissions without storing the payload.
    if (trim((string) ($_POST['company_website'] ?? '')) !== '') { $errors['form'] = 'Biểu mẫu không hợp lệ.'; }
    if (mb_strlen($form['name']) < 2 || mb_strlen($form['name']) > 100) { $errors['name'] = 'Tên phải từ 2 đến 100 ký tự.'; }
    if (mb_strlen($form['email']) > 254 || !filter_var($form['email'], FILTER_VALIDATE_EMAIL)) { $errors['email'] = 'Email không hợp lệ.'; }
    if ($form['phone'] !== '' && !preg_match('/^[0-9]{10}$/D', $form['phone'])) { $errors['phone'] = 'Số điện thoại phải có 10 chữ số.'; }
    if (mb_strlen($form['subject']) < 5 || mb_strlen($form['subject']) > 150) { $errors['subject'] = 'Chủ đề phải từ 5 đến 150 ký tự.'; }
    if (mb_strlen($form['message']) < 10 || mb_strlen($form['message']) > 2000) { $errors['message'] = 'Nội dung phải từ 10 đến 2000 ký tự.'; }
    // Prevent accidental double click / rudimentary flooding per session.
    if (isset($_SESSION['member1_contact_sent_at']) && time() - (int) $_SESSION['member1_contact_sent_at'] < 30) {
        $errors['form'] = 'Bạn vừa gửi liên hệ. Vui lòng thử lại sau 30 giây.';
    }
    if (!$errors) {
        if (addContact($form)) {
            $_SESSION['member1_contact_sent_at'] = time();
            header('Location: /contact?sent=1'); exit;
        }
        $errors['form'] = 'Không thể lưu yêu cầu liên hệ. Vui lòng thử lại.';
    }
}
?>
<section class="support-page contact-page" aria-labelledby="contactHeading">
  <p class="breadcrumb">SteamProject / Hỗ trợ</p>
  <h1 class="support-title" id="contactHeading">Liên hệ với chúng tôi</h1>
  <p class="contact-intro">Để lại câu hỏi, góp ý hoặc yêu cầu hỗ trợ. Chúng tôi sẽ ghi nhận và phản hồi theo thông tin bạn cung cấp.</p>
  <div class="support-grid">
    <div class="support-main">
      <?php if (($_GET['sent'] ?? '') === '1'): ?>
        <p class="notice" role="status">Liên hệ đã được ghi nhận. Cảm ơn bạn!</p>
      <?php endif; ?>
      <?php if (!empty($errors['form'])): ?><p class="alert-error" role="alert"><?= e($errors['form']) ?></p><?php endif; ?>
      <form id="contactForm" class="qa-form contact-form" method="post" action="/contact" novalidate>
        <?= csrf_field() ?>
        <div class="contact-honeypot" aria-hidden="true"><label for="company_website">Để trống trường này</label><input id="company_website" name="company_website" type="text" autocomplete="off" tabindex="-1"></div>
        <?php foreach ([
          'name' => ['Họ và tên *', 'text', 100], 'email' => ['Email *', 'email', 254],
          'phone' => ['Số điện thoại', 'tel', 10], 'subject' => ['Chủ đề *', 'text', 150]
        ] as $field => [$label, $type, $max]): ?>
          <label for="<?= $field ?>"><?= e($label) ?></label>
          <input type="<?= $type ?>" id="<?= $field ?>" name="<?= $field ?>" maxlength="<?= $max ?>" value="<?= e($form[$field]) ?>" <?= $field === 'phone' ? 'inputmode="numeric"' : '' ?> <?= $field !== 'phone' ? 'required' : '' ?> aria-describedby="err-<?= $field ?>" <?= isset($errors[$field]) ? 'aria-invalid="true"' : '' ?>>
          <small id="err-<?= $field ?>" class="contact-field-error"><?= e($errors[$field] ?? '') ?></small>
        <?php endforeach; ?>
        <label for="message">Nội dung * </label>
        <textarea name="message" id="message" rows="6" maxlength="2000" aria-describedby="err-message" required <?= isset($errors['message']) ? 'aria-invalid="true"' : '' ?>><?= e($form['message']) ?></textarea>
        <small id="err-message" class="contact-field-error"><?= e($errors['message'] ?? '') ?></small>
        <p id="contactError" class="alert-error" role="alert" hidden></p>
        <button type="submit" class="btn-green">Gửi liên hệ</button>
      </form>
    </div>
    <aside class="support-side" aria-label="Thông tin công ty">
      <div class="side-box">
        <h2 class="contact-subtitle">Thông tin liên hệ</h2>
        <p><strong>Địa chỉ:</strong> <?= e($s['address']) ?></p>
        <p><strong>Điện thoại:</strong> <a href="tel:<?= e(preg_replace('/[^0-9+]/', '', $s['phone'])) ?>"><?= e($s['phone']) ?></a></p>
        <p><strong>Email:</strong> <a href="mailto:<?= e($s['email']) ?>"><?= e($s['email']) ?></a></p>
        <p><strong>Giờ làm việc:</strong> <?= e($s['open_hours']) ?></p>
        <?php if ($s['facebook'] !== ''): ?><p><a href="<?= e($s['facebook']) ?>" rel="noopener noreferrer" target="_blank">Facebook của chúng tôi</a></p><?php endif; ?>
      </div>
    </aside>
  </div>
</section>
