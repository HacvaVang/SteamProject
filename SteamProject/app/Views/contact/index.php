<?php
require_once __DIR__ . '/../../Helpers/functions.php';
require_once __DIR__ . '/../../Helpers/csrf.php';
require_once __DIR__ . '/../../Helpers/settings_data.php';
require_once __DIR__ . '/../../Helpers/contact_data.php';

$styles  = ['/public/assets/css/support.css'];
$scripts = ['/public/assets/js/contact.js'];

$s    = getSettings();
$form = ['name' => '', 'email' => '', 'phone' => '', 'subject' => '', 'message' => ''];
$errors = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    foreach ($form as $k => $_) {
        $form[$k] = trim((string) ($_POST[$k] ?? ''));
    }

    if (!csrf_check()) { $errors[] = 'Phiên làm việc đã hết hạn, hãy tải lại trang.'; }
    if (mb_strlen($form['name']) < 2 || mb_strlen($form['name']) > 100) { $errors[] = 'Họ tên phải từ 2 đến 100 ký tự.'; }
    if (!filter_var($form['email'], FILTER_VALIDATE_EMAIL)) { $errors[] = 'Email không hợp lệ.'; }
    if ($form['phone'] !== '' && !preg_match('/^[0-9]{10}$/', $form['phone'])) { $errors[] = 'Số điện thoại phải gồm 10 chữ số.'; }
    if (mb_strlen($form['subject']) < 5 || mb_strlen($form['subject']) > 150) { $errors[] = 'Chủ đề phải từ 5 đến 150 ký tự.'; }
    if (mb_strlen($form['message']) < 10 || mb_strlen($form['message']) > 2000) { $errors[] = 'Nội dung phải từ 10 đến 2000 ký tự.'; }

    if (!$errors) {
        if (addContact($form)) {
            header('Location: /contact?sent=1');
            exit;
        }
        $errors[] = 'Không gửi được, vui lòng thử lại.';
    }
}
?>
<section class="support-page">
    <h1 class="support-title">Liên hệ với chúng tôi</h1>

    <div class="support-grid">
        <div class="support-main">
            <?php if (isset($_GET['sent'])): ?>
                <p class="notice" role="status">Cảm ơn bạn! Tin nhắn đã được gửi, chúng tôi sẽ phản hồi sớm.</p>
            <?php endif; ?>
            <?php foreach ($errors as $er): ?>
                <p class="alert-error" role="alert"><?= e($er) ?></p>
            <?php endforeach; ?>

            <form id="contactForm" class="qa-form" method="POST" action="/contact" novalidate>
                <?= csrf_field() ?>
                <label for="name">Họ tên</label>
                <input id="name" name="name" type="text" maxlength="100" value="<?= e($form['name']) ?>">

                <label for="email">Email</label>
                <input id="email" name="email" type="email" value="<?= e($form['email']) ?>">

                <label for="phone">Số điện thoại (không bắt buộc)</label>
                <input id="phone" name="phone" type="tel" maxlength="10" value="<?= e($form['phone']) ?>">

                <label for="subject">Chủ đề</label>
                <input id="subject" name="subject" type="text" maxlength="150" value="<?= e($form['subject']) ?>">

                <label for="message">Nội dung</label>
                <textarea id="message" name="message" rows="6" maxlength="2000"><?= e($form['message']) ?></textarea>

                <p id="contactError" class="alert-error" role="alert" hidden></p>
                <button type="submit" class="btn-green">Gửi liên hệ</button>
            </form>
        </div>

        <aside class="support-side">
            <div class="side-box">
                <h3>Thông tin liên hệ</h3>
                <p>📍 <?= e($s['address']) ?></p>
                <p>📞 <?= e($s['phone']) ?></p>
                <p>✉️ <?= e($s['email']) ?></p>
                <p>🕘 <?= e($s['open_hours']) ?></p>
            </div>
        </aside>
    </div>
</section>