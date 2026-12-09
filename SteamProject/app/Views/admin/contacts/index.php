<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';
require_once __DIR__ . '/../../../Helpers/contact_data.php';
if (!$isAdmin) { require __DIR__ . '/../partials/locked.php'; return; }
$activeMenu = 'contacts';
$adminCrumb = ['Liên hệ'];
$adminHeading = 'Quản lý liên hệ khách hàng';
$styles = ['/public/assets/css/admin-content.css'];
$statuses = contactStatuses();
$tab = (string) ($_GET['status'] ?? $_POST['status'] ?? 'all');
if ($tab !== 'all' && !isset($statuses[$tab])) { $tab = 'all'; }
$q = mb_substr(trim((string) ($_GET['q'] ?? $_POST['q'] ?? '')), 0, 100);
$page = max(1, (int) ($_GET['page'] ?? $_POST['page'] ?? 1));
if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST') {
    $message = 'error';
    if (csrf_check()) {
        $action = (string) ($_POST['action'] ?? '');
        $id = (int) ($_POST['id'] ?? 0);
        if ($action === 'delete') { $message = deleteContact($id) ? 'deleted' : 'error'; }
        elseif (isset($statuses[$action])) { $message = updateContactStatus($id, $action) ? 'updated' : 'error'; }
    }
    $redirect = (string) ($_POST['from'] ?? '') === 'detail' && $message !== 'deleted'
        ? '/admin/contacts/detail?id=' . (int) ($_POST['id'] ?? 0) . '&msg=' . $message
        : '/admin/contacts?' . http_build_query(['status'=>$tab,'q'=>$q,'page'=>$page,'msg'=>$message]);
    header('Location: ' . $redirect); exit;
}
$result = contactList($tab, $q, $page);
$rows = $result['rows']; $page = $result['page']; $pages = $result['pages']; $total = $result['total'];
$counts = contactCounts();
$link = static function (string $status, string $query, int $number): string {
    return '/admin/contacts?' . http_build_query(['status'=>$status,'q'=>$query,'page'=>$number]);
};
$labels = ['all'=>'Tất cả'] + $statuses;
$notices = ['updated'=>'Đã cập nhật trạng thái.','deleted'=>'Đã xoá liên hệ.'];
$msg = (string) ($_GET['msg'] ?? '');
?>
<div class="rounded-sm border border-stroke bg-white shadow-default">
  <div class="border-b border-stroke px-6 py-4"><h2 class="font-medium text-black">Hộp thư liên hệ</h2><p class="mt-2 text-sm text-gray-500">Xem, tìm kiếm, đánh dấu đã đọc/chưa đọc/đã phản hồi và xóa liên hệ.</p></div>
  <div class="p-6">
    <?php if (isset($notices[$msg])): ?><p class="adminAlertSuccess mb-4" role="status"><?= e($notices[$msg]) ?></p><?php elseif ($msg === 'error'): ?><p class="adminAlertError mb-4" role="alert">Không thực hiện được thao tác hoặc phiên làm việc hết hạn.</p><?php endif; ?>
    <nav class="flex flex-wrap gap-2" aria-label="Lọc trạng thái">
      <?php foreach ($labels as $key=>$name): ?><a href="<?= e($link($key,$q,1)) ?>" class="inline-flex items-center gap-2 rounded-md px-3 py-2 text-sm no-underline <?= $tab===$key?'bg-brand-500 text-white':'bg-gray-100 text-gray-700' ?>" <?= $tab===$key?'aria-current="page"':'' ?>><?= e($name) ?> <span class="rounded-full px-2 py-0.5 text-xs"><?= (int)($counts[$key]??0) ?></span></a><?php endforeach; ?>
    </nav>
    <form method="get" action="/admin/contacts" class="mt-5 flex max-w-2xl items-center gap-2" role="search">
      <input type="hidden" name="status" value="<?= e($tab) ?>">
      <label class="adminSearchBox"><input class="adminSearchInput" type="search" name="q" value="<?= e($q) ?>" maxlength="100" placeholder="Tìm theo tên, email hoặc chủ đề" aria-label="Tìm kiếm liên hệ"></label>
      <button type="submit" class="adminButton adminButtonPrimary">Tìm kiếm</button>
    </form>
    <p class="mt-4 text-xs text-gray-500">Tìm thấy <?= $total ?> liên hệ</p>
  </div>
  <div class="adminTableWrap"><table class="adminTable">
    <thead><tr><th>ID</th><th>Người gửi</th><th>Chủ đề</th><th>Ngày gửi</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
    <tbody>
      <?php if (!$rows): ?><tr><td colspan="6" class="text-center text-gray-500">Không có liên hệ phù hợp.</td></tr><?php endif; ?>
      <?php foreach ($rows as $id=>$c): ?><tr>
        <td><?= (int)$id ?></td><td><strong><?= e($c['name']) ?></strong><br><small><?= e($c['email']) ?></small></td>
        <td><?= e(mb_strimwidth($c['subject'],0,55,'…')) ?></td><td><?= e($c['date']) ?></td>
        <td><span class="contactStatus contactStatus--<?= e($c['status']) ?>"><?= e($statuses[$c['status']]) ?></span></td>
        <td><div class="adminRowActions"><a class="adminButton adminButtonSmall adminButtonSecondary" href="/admin/contacts/detail?id=<?= (int)$id ?>">Xem</a>
          <form method="post" action="/admin/contacts" data-confirm="Bạn có chắc muốn xóa liên hệ này?">
            <?= csrf_field() ?><input type="hidden" name="id" value="<?= (int)$id ?>"><input type="hidden" name="action" value="delete">
            <input type="hidden" name="status" value="<?= e($tab) ?>"><input type="hidden" name="q" value="<?= e($q) ?>"><input type="hidden" name="page" value="<?= $page ?>">
            <button type="submit" class="adminButton adminButtonSmall adminButtonDanger">Xóa</button>
          </form></div></td>
      </tr><?php endforeach; ?>
    </tbody>
  </table></div>
  <nav class="flex flex-wrap gap-2 p-6" aria-label="Phân trang liên hệ">
    <?php if ($page > 1): ?><a class="rounded-md bg-gray-100 px-3 py-2 text-sm text-gray-700 no-underline" href="<?= e($link($tab,$q,$page-1)) ?>">Trước</a><?php endif; ?>
    <?php for ($i=1;$i<=$pages;$i++): ?><a href="<?= e($link($tab,$q,$i)) ?>" class="rounded-md px-3 py-2 text-sm no-underline <?= $i===$page?'bg-brand-500 text-white':'bg-gray-100 text-gray-700' ?>" <?= $i===$page?'aria-current="page"':'' ?>><?= $i ?></a><?php endfor; ?>
    <?php if ($page < $pages): ?><a class="rounded-md bg-gray-100 px-3 py-2 text-sm text-gray-700 no-underline" href="<?= e($link($tab,$q,$page+1)) ?>">Sau</a><?php endif; ?>
  </nav>
</div>
