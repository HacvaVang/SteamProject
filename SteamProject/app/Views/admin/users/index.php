<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';

$adminPage = 'users';
$adminCrumb = ['Thành viên'];
$adminHeading = 'Quản lý thành viên';
$styles = ['/public/assets/css/admin-content.css'];

$statusLabels = [
    'all' => 'Tất cả',
    'active' => 'Đang hoạt động',
    'suspended' => 'Đã khóa',
    'pending' => 'Chờ kích hoạt',
    'deleted' => 'Đã xóa mềm',
];
$messages = [
    'locked' => 'Đã khóa tài khoản.',
    'unlocked' => 'Đã mở khóa tài khoản.',
    'deleted' => 'Đã xóa mềm tài khoản; dữ liệu liên quan được giữ lại.',
    'restored' => 'Đã khôi phục tài khoản.',
    'password_reset' => 'Đã cập nhật mật khẩu.',
    'csrf' => 'Phiên làm việc hết hạn. Hãy tải lại trang và thử lại.',
    'invalid' => 'Yêu cầu không hợp lệ.',
    'invalid_state' => 'Không thể thực hiện thao tác với trạng thái tài khoản hiện tại.',
    'not_found' => 'Không tìm thấy tài khoản.',
    'protected' => 'Tài khoản quản trị chỉ được xem, không thể thay đổi tại đây.',
    'password_length' => 'Mật khẩu mới phải dài từ 8 đến 72 byte.',
    'password_mismatch' => 'Mật khẩu xác nhận không khớp.',
    'error' => 'Không thể hoàn tất thao tác. Vui lòng thử lại.',
];
$statusClass = [
    'active' => 'is-active',
    'suspended' => 'is-cancelled',
    'pending' => 'is-pending',
    'deleted' => 'is-cancelled',
];
$link = static function (string $filter, string $query, int $number): string {
    return '/admin/users?' . http_build_query(['status' => $filter, 'q' => $query, 'page' => $number]);
};
?>

<section class="adminStats" aria-label="Thống kê thành viên">
  <?php foreach ([
      ['Tổng tài khoản', $counts['all']],
      ['Đang hoạt động', $counts['active']],
      ['Đã khóa', $counts['suspended']],
      ['Đã xóa mềm', $counts['deleted']],
  ] as [$label, $value]): ?>
    <article class="adminStatCard">
      <div><span><?= e($label) ?></span><strong><?= (int) $value ?></strong></div>
    </article>
  <?php endforeach; ?>
</section>

<section class="adminCatalogPanel" aria-label="Danh sách tài khoản">
  <div class="adminPanelHeader adminCatalogHeader">
    <div>
      <h2 class="adminFormHeading">Tài khoản người dùng</h2>
      <p>Admin có thể xem mọi tài khoản; chỉ tài khoản thành viên mới có thể khóa, reset mật khẩu hoặc xóa mềm.</p>
    </div>
  </div>

  <?php if ($error !== ''): ?>
    <p class="adminAlertError" role="alert"><?= e($error) ?></p>
  <?php elseif (isset($messages[$message])): ?>
    <p class="<?= in_array($message, ['error', 'csrf', 'invalid', 'invalid_state', 'not_found', 'protected', 'password_length', 'password_mismatch'], true) ? 'adminAlertError' : 'adminAlertSuccess' ?>" role="<?= in_array($message, ['error', 'csrf', 'invalid', 'invalid_state', 'not_found', 'protected', 'password_length', 'password_mismatch'], true) ? 'alert' : 'status' ?>">
      <?= e($messages[$message]) ?>
    </p>
  <?php endif; ?>

  <div class="p-6">
    <nav class="flex flex-wrap gap-2" aria-label="Lọc trạng thái tài khoản">
      <?php foreach ($statusLabels as $key => $label): ?>
        <a
          href="<?= e($link($key, $search, 1)) ?>"
          class="inline-flex items-center gap-2 rounded-md px-3 py-2 text-sm no-underline <?= $status === $key ? 'bg-brand-500 text-white' : 'bg-gray-100 text-gray-700' ?>"
          <?= $status === $key ? 'aria-current="page"' : '' ?>
        ><?= e($label) ?> <span class="rounded-full px-2 py-0.5 text-xs"><?= (int) $counts[$key] ?></span></a>
      <?php endforeach; ?>
    </nav>

    <form method="get" action="/admin/users" class="mt-5 flex max-w-3xl flex-wrap items-center gap-2" role="search">
      <input type="hidden" name="status" value="<?= e($status) ?>">
      <label class="adminSearchBox">
        <input
          class="adminSearchInput"
          type="search"
          name="q"
          value="<?= e($search) ?>"
          maxlength="100"
          placeholder="Tìm mã tài khoản, tên, email, tên hiển thị hoặc số điện thoại"
          aria-label="Tìm kiếm tài khoản"
        >
      </label>
      <button type="submit" class="adminButton adminButtonPrimary">Tìm kiếm</button>
    </form>
    <p class="mt-4 text-xs text-gray-500">Tìm thấy <?= (int) $total ?> tài khoản</p>
  </div>

  <div class="adminTableWrap">
    <table class="adminTable">
      <thead>
        <tr>
          <th scope="col">Thành viên</th>
          <th scope="col">Liên hệ</th>
          <th scope="col">Quyền / trạng thái</th>
          <th scope="col">Ngày tạo</th>
          <th scope="col">Đăng nhập gần nhất</th>
          <th scope="col">Thao tác</th>
        </tr>
      </thead>
      <tbody>
        <?php if (!$users): ?>
          <tr><td colspan="6" class="text-center text-gray-500">Không có tài khoản phù hợp.</td></tr>
        <?php endif; ?>
        <?php foreach ($users as $user): ?>
          <?php
          $accountId = (int) $user['account_id'];
          $isMember = $user['role_key'] === 'user';
          $displayName = (string) ($user['display_name'] ?: $user['user_name']);
          $avatarUrl = trim((string) ($user['avatar_url'] ?? ''));
          ?>
          <tr>
            <td>
              <div class="flex items-center gap-3">
                <?php if ($avatarUrl !== ''): ?>
                  <img class="size-10 rounded-full object-cover" src="<?= e($avatarUrl) ?>" alt="">
                <?php else: ?>
                  <span class="flex size-10 items-center justify-center rounded-full bg-gray-100 font-semibold text-gray-600" aria-hidden="true"><?= e(mb_strtoupper(mb_substr($displayName, 0, 1))) ?></span>
                <?php endif; ?>
                <span>
                  <strong><?= e($displayName) ?></strong><br>
                  <small>@<?= e($user['user_name']) ?> · #<?= $accountId ?></small>
                </span>
              </div>
            </td>
            <td>
              <a href="mailto:<?= e($user['email']) ?>"><?= e($user['email']) ?></a><br>
              <small><?= e($user['phone_number'] ?: 'Chưa cung cấp số điện thoại') ?></small>
            </td>
            <td>
              <span class="adminStatusPill is-neutral"><?= e($user['role_name']) ?></span><br>
              <span class="adminStatusPill <?= e($statusClass[$user['status']] ?? 'is-neutral') ?>"><?= e($statusLabels[$user['status']] ?? $user['status']) ?></span>
            </td>
            <td><?= e($user['created_at']) ?></td>
            <td><?= e($user['last_login_at'] ?: 'Chưa đăng nhập') ?></td>
            <td>
              <?php if (!$isMember): ?>
                <span class="text-sm text-gray-500">Chỉ xem</span>
              <?php else: ?>
                <div class="adminRowActions">
                  <?php if ($user['status'] === 'active'): ?>
                    <form method="post" action="/admin/users" data-confirm="Khóa tài khoản này? Người dùng sẽ bị đăng xuất ở yêu cầu tiếp theo.">
                      <?= csrf_field() ?>
                      <input type="hidden" name="account_id" value="<?= $accountId ?>">
                      <input type="hidden" name="action" value="lock">
                      <input type="hidden" name="status" value="<?= e($status) ?>">
                      <input type="hidden" name="q" value="<?= e($search) ?>">
                      <input type="hidden" name="page" value="<?= $page ?>">
                      <button type="submit" class="adminButton adminButtonSmall adminButtonDanger">Khóa</button>
                    </form>
                  <?php elseif ($user['status'] === 'suspended'): ?>
                    <form method="post" action="/admin/users">
                      <?= csrf_field() ?>
                      <input type="hidden" name="account_id" value="<?= $accountId ?>">
                      <input type="hidden" name="action" value="unlock">
                      <input type="hidden" name="status" value="<?= e($status) ?>">
                      <input type="hidden" name="q" value="<?= e($search) ?>">
                      <input type="hidden" name="page" value="<?= $page ?>">
                      <button type="submit" class="adminButton adminButtonSmall adminButtonSecondary">Mở khóa</button>
                    </form>
                  <?php elseif ($user['status'] === 'deleted'): ?>
                    <form method="post" action="/admin/users">
                      <?= csrf_field() ?>
                      <input type="hidden" name="account_id" value="<?= $accountId ?>">
                      <input type="hidden" name="action" value="restore">
                      <input type="hidden" name="status" value="<?= e($status) ?>">
                      <input type="hidden" name="q" value="<?= e($search) ?>">
                      <input type="hidden" name="page" value="<?= $page ?>">
                      <button type="submit" class="adminButton adminButtonSmall adminButtonSecondary">Khôi phục</button>
                    </form>
                  <?php endif; ?>

                  <?php if ($user['status'] !== 'deleted'): ?>
                    <details>
                      <summary class="adminButton adminButtonSmall adminButtonSecondary">Reset mật khẩu</summary>
                      <form method="post" action="/admin/users" class="mt-2 min-w-64 rounded-md border border-gray-200 bg-white p-3 shadow-default">
                        <?= csrf_field() ?>
                        <input type="hidden" name="account_id" value="<?= $accountId ?>">
                        <input type="hidden" name="action" value="reset_password">
                        <input type="hidden" name="status" value="<?= e($status) ?>">
                        <input type="hidden" name="q" value="<?= e($search) ?>">
                        <input type="hidden" name="page" value="<?= $page ?>">
                        <label class="mb-1 block text-xs font-medium" for="new-password-<?= $accountId ?>">Mật khẩu mới (8–72 byte)</label>
                        <input class="w-full rounded border border-gray-300 px-2 py-1 text-sm" id="new-password-<?= $accountId ?>" name="new_password" type="password" minlength="8" maxlength="72" autocomplete="new-password" required>
                        <label class="mb-1 mt-2 block text-xs font-medium" for="confirm-password-<?= $accountId ?>">Xác nhận mật khẩu</label>
                        <input class="w-full rounded border border-gray-300 px-2 py-1 text-sm" id="confirm-password-<?= $accountId ?>" name="confirm_password" type="password" minlength="8" maxlength="72" autocomplete="new-password" required>
                        <button type="submit" class="adminButton adminButtonSmall adminButtonPrimary mt-3">Cập nhật mật khẩu</button>
                      </form>
                    </details>

                    <form method="post" action="/admin/users" data-confirm="Xóa mềm tài khoản? Dữ liệu lịch sử sẽ được giữ lại.">
                      <?= csrf_field() ?>
                      <input type="hidden" name="account_id" value="<?= $accountId ?>">
                      <input type="hidden" name="action" value="delete">
                      <input type="hidden" name="status" value="<?= e($status) ?>">
                      <input type="hidden" name="q" value="<?= e($search) ?>">
                      <input type="hidden" name="page" value="<?= $page ?>">
                      <button type="submit" class="adminButton adminButtonSmall adminButtonDanger">Xóa mềm</button>
                    </form>
                  <?php endif; ?>
                </div>
              <?php endif; ?>
            </td>
          </tr>
        <?php endforeach; ?>
      </tbody>
    </table>
  </div>

  <nav class="flex flex-wrap gap-2 p-6" aria-label="Phân trang thành viên">
    <?php if ($page > 1): ?>
      <a class="rounded-md bg-gray-100 px-3 py-2 text-sm text-gray-700 no-underline" href="<?= e($link($status, $search, $page - 1)) ?>">Trước</a>
    <?php endif; ?>
    <?php for ($number = 1; $number <= $pages; $number++): ?>
      <a
        href="<?= e($link($status, $search, $number)) ?>"
        class="rounded-md px-3 py-2 text-sm no-underline <?= $number === $page ? 'bg-brand-500 text-white' : 'bg-gray-100 text-gray-700' ?>"
        <?= $number === $page ? 'aria-current="page"' : '' ?>
      ><?= $number ?></a>
    <?php endfor; ?>
    <?php if ($page < $pages): ?>
      <a class="rounded-md bg-gray-100 px-3 py-2 text-sm text-gray-700 no-underline" href="<?= e($link($status, $search, $page + 1)) ?>">Sau</a>
    <?php endif; ?>
  </nav>
</section>
