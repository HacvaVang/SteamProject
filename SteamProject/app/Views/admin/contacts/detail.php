<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';
require_once __DIR__ . '/../../../Helpers/contact_data.php';
if (!$isAdmin) { require __DIR__ . '/../partials/locked.php'; return; }
$activeMenu = 'contacts';
$adminCrumb = ['Liên hệ', 'Chi tiết'];
$adminHeading = 'Chi tiết liên hệ';
$styles = ['/public/assets/css/admin-content.css'];
$statuses = contactStatuses();
$id = max(0, (int) ($_GET['id'] ?? 0));
$c = findContact($id);
if ($c && $c['status'] === 'unread' && updateContactStatus($id, 'read')) { $c['status']='read'; }
$msg = (string) ($_GET['msg'] ?? '');
?>
<p class="mb-4"><a class="text-brand-600 no-underline hover:text-brand-700" href="/admin/contacts">← Quay lại danh sách liên hệ</a></p>
<?php if (!$c): ?><div class="rounded-sm border border-stroke bg-white p-6 text-gray-700 shadow-default">Không tìm thấy liên hệ.</div><?php else: ?>
  <?php if ($msg === 'updated'): ?><p class="adminAlertSuccess mb-4" role="status">Đã cập nhật trạng thái.</p><?php elseif ($msg === 'error'): ?><p class="adminAlertError mb-4" role="alert">Thao tác không thành công.</p><?php endif; ?>
  <article class="rounded-sm border border-stroke bg-white p-6 text-gray-700 shadow-default">
    <h2 class="mb-5 text-xl font-semibold text-gray-900"><?= e($c['subject']) ?></h2>
    <dl class="grid grid-cols-1 gap-4 sm:grid-cols-2">
      <div><dt class="text-xs text-gray-500">Người gửi</dt><dd class="mt-1"><?= e($c['name']) ?></dd></div>
      <div><dt class="text-xs text-gray-500">Email</dt><dd class="mt-1 break-all"><?= e($c['email']) ?></dd></div>
      <div><dt class="text-xs text-gray-500">Số điện thoại</dt><dd class="mt-1"><?= e($c['phone'] ?: 'Không cung cấp') ?></dd></div>
      <div><dt class="text-xs text-gray-500">Ngày gửi</dt><dd class="mt-1"><?= e($c['date']) ?></dd></div>
      <div><dt class="text-xs text-gray-500">Trạng thái</dt><dd class="mt-1"><span class="contactStatus contactStatus--<?= e($c['status']) ?>"><?= e($statuses[$c['status']]) ?></span></dd></div>
    </dl>
    <h3 class="mb-2 mt-6 font-medium text-gray-900">Nội dung</h3><div class="break-words rounded-md border border-gray-200 bg-gray-50 p-4 text-sm leading-6"><?= nl2br(e($c['message'])) ?></div>
    <div class="mt-6 flex flex-wrap items-center gap-2">
      <a class="adminButton adminButtonPrimary" href="mailto:<?= e($c['email']) ?>?subject=<?= rawurlencode('Re: ' . $c['subject']) ?>">Mở ứng dụng email để trả lời</a>
      <?php foreach ($statuses as $key=>$label): ?>
        <form method="post" action="/admin/contacts"><?= csrf_field() ?><input type="hidden" name="id" value="<?= $id ?>"><input type="hidden" name="action" value="<?= e($key) ?>"><input type="hidden" name="from" value="detail">
          <button type="submit" class="adminButton adminButtonSecondary" <?= $c['status']===$key?'disabled':'' ?>><?= e($label) ?></button></form>
      <?php endforeach; ?>
      <form method="post" action="/admin/contacts" data-confirm="Xóa vĩnh viễn liên hệ này?">
        <?= csrf_field() ?><input type="hidden" name="id" value="<?= $id ?>"><input type="hidden" name="action" value="delete"><button type="submit" class="adminButton adminButtonDanger">Xóa</button>
      </form>
    </div>
    <p class="mt-4 text-xs text-gray-500">Lưu ý: nút trả lời mở chương trình email của quản trị viên, không tự động gửi thư.</p>
  </article>
<?php endif; ?>
