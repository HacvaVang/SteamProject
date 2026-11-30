<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';
require_once __DIR__ . '/../../../Helpers/contact_data.php';

if (!$isAdmin) {
    require __DIR__ . '/../partials/locked.php';
    return;
}

$activeMenu = 'contacts';
$statuses   = contactStatuses();

/* ---- Xử lý đổi trạng thái / xoá, xong redirect lại (POST/redirect/GET) ---- */
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $msg = 'error';
    if (csrf_check()) {
        $action   = (string) ($_POST['action'] ?? '');
        $id       = (int) ($_POST['id'] ?? 0);
        $contacts = getContacts();

        if (isset($contacts[$id])) {
            if ($action === 'delete') {
                unset($contacts[$id]);
                $msg = saveContacts($contacts) ? 'deleted' : 'error';
            } elseif (isset($statuses[$action])) {
                $contacts[$id]['status'] = $action;
                $msg = saveContacts($contacts) ? 'updated' : 'error';
            }
        }
    }

    // Nếu bấm từ trang chi tiết (và chưa xoá) thì quay lại trang chi tiết
    if (($_POST['from'] ?? '') === 'detail' && ($msg !== 'deleted')) {
        header('Location: /admin/contacts/detail?id=' . (int) ($_POST['id'] ?? 0) . '&msg=' . $msg);
    } else {
        header('Location: /admin/contacts?msg=' . $msg);
    }
    exit;
}

/* ---- Lọc, tìm kiếm, phân trang ---- */
$contacts = getContacts();
krsort($contacts);   // mới nhất lên đầu

$tab = (string) ($_GET['status'] ?? 'all');
if ($tab !== 'all' && !isset($statuses[$tab])) { $tab = 'all'; }
$q = trim(substr((string) ($_GET['q'] ?? ''), 0, 100));

$count = ['all' => count($contacts)] + array_fill_keys(array_keys($statuses), 0);
foreach ($contacts as $c) { $count[$c['status']]++; }

$list = array_filter($contacts, function ($c) use ($tab, $q) {
    return ($tab === 'all' || $c['status'] === $tab)
        && ($q === '' || stripos($c['name'] . ' ' . $c['email'] . ' ' . $c['subject'], $q) !== false);
});

$perPage = 8;
$total   = count($list);
$pages   = max(1, (int) ceil($total / $perPage));
$page    = min(max(1, (int) ($_GET['page'] ?? 1)), $pages);
$rows    = array_slice($list, ($page - 1) * $perPage, $perPage, true);

function contactUrl($tab, $q, $page)
{
    return '/admin/contacts?' . http_build_query(['status' => $tab, 'q' => $q, 'page' => $page]);
}

$notices = ['updated' => 'Đã cập nhật trạng thái.', 'deleted' => 'Đã xoá liên hệ.'];
$msg     = (string) ($_GET['msg'] ?? '');
$badge   = [
    'unread'  => 'bg-danger text-danger',
    'read'    => 'bg-warning text-warning',
    'replied' => 'bg-success text-success',
];
?>
<div class="rounded-sm border border-stroke bg-white shadow-default">
    <div class="px-6 py-4">
        <h3 class="mb-4 font-medium text-black">Liên hệ của khách hàng</h3>

        <?php if (isset($notices[$msg])): ?>
            <p class="mb-4 rounded bg-success bg-opacity-10 px-4 py-3 text-success" role="status"><?= e($notices[$msg]) ?></p>
        <?php elseif ($msg === 'error'): ?>
            <p class="mb-4 rounded bg-danger bg-opacity-10 px-4 py-3 text-danger" role="alert">Thao tác không thành công.</p>
        <?php endif; ?>

        <!-- Tab trạng thái -->
        <div class="mb-4 flex flex-wrap gap-2">
            <?php foreach (['all' => 'Tất cả'] + $statuses as $key => $label): ?>
                <a href="<?= e(contactUrl($key, $q, 1)) ?>"
                   class="rounded px-4 py-2 text-sm font-medium <?= $tab === $key ? 'bg-primary text-white' : 'bg-gray-2 text-black' ?>">
                    <?= e($label) ?> (<?= $count[$key] ?>)
                </a>
            <?php endforeach; ?>
        </div>

        <!-- Tìm kiếm -->
        <form method="GET" action="/admin/contacts" class="mb-2 flex gap-2">
            <input type="hidden" name="status" value="<?= e($tab) ?>">
            <input type="search" name="q" maxlength="100" value="<?= e($q) ?>" placeholder="Tìm theo tên, email, chủ đề..."
                   class="w-full max-w-md rounded border-[1.5px] border-stroke px-4 py-2 outline-none focus:border-primary">
            <button type="submit" class="rounded bg-primary px-5 py-2 font-medium text-white">Tìm</button>
        </form>
    </div>

    <div class="max-w-full overflow-x-auto">
        <table class="w-full table-auto">
            <thead>
                <tr class="bg-gray-2 text-left">
                    <th class="px-4 py-4 font-medium text-black">#</th>
                    <th class="px-4 py-4 font-medium text-black">Người gửi</th>
                    <th class="px-4 py-4 font-medium text-black">Chủ đề</th>
                    <th class="px-4 py-4 font-medium text-black">Ngày gửi</th>
                    <th class="px-4 py-4 font-medium text-black">Trạng thái</th>
                    <th class="px-4 py-4 font-medium text-black">Thao tác</th>
                </tr>
            </thead>
            <tbody>
                <?php if (!$rows): ?>
                    <tr><td colspan="6" class="px-4 py-6 text-center">Không có liên hệ nào.</td></tr>
                <?php endif; ?>

                <?php foreach ($rows as $id => $c): ?>
                    <tr class="<?= $c['status'] === 'unread' ? 'row-unread' : '' ?>">
                        <td class="border-b border-[#eee] px-4 py-4"><?= (int) $id ?></td>
                        <td class="border-b border-[#eee] px-4 py-4">
                            <?= e($c['name']) ?><br><small><?= e($c['email']) ?></small>
                        </td>
                        <td class="border-b border-[#eee] px-4 py-4"><?= e(mb_strimwidth($c['subject'], 0, 50, '...')) ?></td>
                        <td class="border-b border-[#eee] px-4 py-4"><?= e($c['date']) ?></td>
                        <td class="border-b border-[#eee] px-4 py-4">
                            <span class="inline-flex rounded-full bg-opacity-10 px-3 py-1 text-sm font-medium <?= $badge[$c['status']] ?>">
                                <?= e($statuses[$c['status']]) ?>
                            </span>
                        </td>
                        <td class="border-b border-[#eee] px-4 py-4">
                            <div class="flex items-center gap-3">
                                <a href="/admin/contacts/detail?id=<?= (int) $id ?>" class="text-primary hover:underline">Xem</a>
                                <form method="POST" action="/admin/contacts" onsubmit="return confirm('Xoá liên hệ này?');">
                                    <?= csrf_field() ?>
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="<?= (int) $id ?>">
                                    <button type="submit" class="text-danger hover:underline">Xoá</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>

    <!-- Phân trang -->
    <div class="flex flex-wrap items-center justify-between gap-2 px-6 py-4">
        <span class="text-sm">Tổng: <?= $total ?> liên hệ</span>
        <?php if ($pages > 1): ?>
            <div class="flex gap-1">
                <?php for ($i = 1; $i <= $pages; $i++): ?>
                    <a href="<?= e(contactUrl($tab, $q, $i)) ?>"
                       class="rounded px-3 py-1 <?= $i === $page ? 'bg-primary text-white' : 'bg-gray-2 text-black' ?>"><?= $i ?></a>
                <?php endfor; ?>
            </div>
        <?php endif; ?>
    </div>
</div>