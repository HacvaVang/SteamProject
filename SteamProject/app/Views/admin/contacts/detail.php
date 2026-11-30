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

$id       = (int) ($_GET['id'] ?? 0);
$contacts = getContacts();
$c        = $contacts[$id] ?? null;

// Mở xem lần đầu thì tự đánh dấu là đã đọc
if ($c && $c['status'] === 'unread') {
    $contacts[$id]['status'] = 'read';
    saveContacts($contacts);
    $c['status'] = 'read';
}

$msg = (string) ($_GET['msg'] ?? '');
?>
<p class="mb-4"><a href="/admin/contacts" class="text-primary hover:underline">← Quay lại danh sách</a></p>

<?php if (!$c): ?>
    <div class="rounded-sm border border-stroke bg-white p-6 shadow-default">Không tìm thấy liên hệ (có thể đã bị xoá).</div>
<?php else: ?>
    <?php if ($msg === 'updated'): ?>
        <p class="mb-4 rounded bg-success bg-opacity-10 px-4 py-3 text-success" role="status">Đã cập nhật trạng thái.</p>
    <?php elseif ($msg === 'error'): ?>
        <p class="mb-4 rounded bg-danger bg-opacity-10 px-4 py-3 text-danger" role="alert">Thao tác không thành công.</p>
    <?php endif; ?>

    <div class="rounded-sm border border-stroke bg-white p-6 shadow-default">
        <h3 class="mb-2 text-xl font-semibold text-black"><?= e($c['subject']) ?></h3>
        <p class="mb-4 text-sm">
            Từ <strong><?= e($c['name']) ?></strong> &lt;<?= e($c['email']) ?>&gt;
            <?= $c['phone'] !== '' ? ' · ' . e($c['phone']) : '' ?>
            · <?= e($c['date']) ?>
            · Trạng thái: <strong><?= e($statuses[$c['status']]) ?></strong>
        </p>

        <div class="mb-6 rounded border border-stroke p-4 text-black" style="white-space: pre-wrap;"><?= e($c['message']) ?></div>

        <div class="flex flex-wrap items-center gap-3">
            <a class="rounded bg-primary px-5 py-2 font-medium text-white"
               href="mailto:<?= e($c['email']) ?>?subject=<?= rawurlencode('Re: ' . $c['subject']) ?>">Trả lời qua email</a>

            <?php foreach ($statuses as $key => $label): ?>
                <form method="POST" action="/admin/contacts">
                    <?= csrf_field() ?>
                    <input type="hidden" name="action" value="<?= e($key) ?>">
                    <input type="hidden" name="id" value="<?= $id ?>">
                    <input type="hidden" name="from" value="detail">
                    <button type="submit" class="rounded border border-stroke px-4 py-2 <?= $c['status'] === $key ? 'bg-gray-2' : '' ?>"
                            <?= $c['status'] === $key ? 'disabled' : '' ?>>Đánh dấu: <?= e($label) ?></button>
                </form>
            <?php endforeach; ?>

            <form method="POST" action="/admin/contacts" onsubmit="return confirm('Xoá liên hệ này?');">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="id" value="<?= $id ?>">
                <button type="submit" class="rounded bg-danger px-4 py-2 font-medium text-white">Xoá</button>
            </form>
        </div>
    </div>
<?php endif; ?>