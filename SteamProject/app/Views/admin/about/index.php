<?php
require_once __DIR__ . '/../../../Helpers/functions.php';
require_once __DIR__ . '/../../../Helpers/csrf.php';

$adminPage = 'about';
$adminCrumb = ['Trang About'];
$adminHeading = 'Quản lý trang About';
$adminActions = [['Xem trang About', '/about', false]];
$styles = ['/public/assets/css/admin-content.css'];

$inputClass = 'w-full rounded border-[1.5px] border-stroke bg-transparent px-4 py-3 font-medium text-black outline-none focus:border-primary';
$labelClass = 'mb-2 block font-medium text-black';
?>
<section class="rounded-sm border border-stroke bg-white shadow-default">
    <div class="border-b border-stroke px-6 py-4">
        <h2 class="font-medium text-black">Nội dung trang About</h2>
        <p class="mt-2 text-sm text-gray-500">Chỉnh sửa số liệu, tính năng và thông tin thành viên hiển thị trên trang công khai.</p>
    </div>

    <form method="post" action="<?= e(BASE_URL) ?>/admin/about" class="p-6" novalidate>
        <?= csrf_field() ?>
        <?php if ($saved): ?><p class="adminAlertSuccess mb-4" role="status">Đã lưu nội dung About.</p><?php endif; ?>
        <?php if ($errors): ?>
            <div class="adminAlertError mb-4" role="alert">
                <?php foreach ($errors as $error): ?><p><?= e($error) ?></p><?php endforeach; ?>
            </div>
        <?php endif; ?>

        <h3 class="mb-4 text-base font-semibold text-gray-800">Số liệu</h3>
        <p class="mb-4 text-sm text-gray-500">Để trống toàn bộ một dòng để xóa số liệu đó.</p>
        <?php foreach ($form['stats'] as $index => $stat): ?>
            <div class="adminFormGrid mb-4">
                <div class="adminField">
                    <label class="<?= $labelClass ?>" for="stat-value-<?= $index ?>">Giá trị</label>
                    <input class="<?= $inputClass ?>" id="stat-value-<?= $index ?>" name="stats[<?= $index ?>][value]" maxlength="40" value="<?= e($stat['value'] ?? '') ?>">
                </div>
                <div class="adminField">
                    <label class="<?= $labelClass ?>" for="stat-label-<?= $index ?>">Nhãn</label>
                    <input class="<?= $inputClass ?>" id="stat-label-<?= $index ?>" name="stats[<?= $index ?>][label]" maxlength="80" value="<?= e($stat['label'] ?? '') ?>">
                </div>
            </div>
        <?php endforeach; ?>

        <h3 class="mb-4 mt-8 text-base font-semibold text-gray-800">Tính năng</h3>
        <p class="mb-4 text-sm text-gray-500">Để trống toàn bộ một dòng để xóa tính năng đó.</p>
        <?php foreach ($form['features'] as $index => $feature): ?>
            <div class="adminFormGrid mb-4">
                <div class="adminField">
                    <label class="<?= $labelClass ?>" for="feature-title-<?= $index ?>">Tiêu đề</label>
                    <input class="<?= $inputClass ?>" id="feature-title-<?= $index ?>" name="features[<?= $index ?>][title]" maxlength="80" value="<?= e($feature['title'] ?? '') ?>">
                </div>
                <div class="adminField">
                    <label class="<?= $labelClass ?>" for="feature-text-<?= $index ?>">Mô tả</label>
                    <textarea class="<?= $inputClass ?>" id="feature-text-<?= $index ?>" name="features[<?= $index ?>][text]" rows="2" maxlength="500"><?= e($feature['text'] ?? '') ?></textarea>
                </div>
            </div>
        <?php endforeach; ?>

        <h3 class="mb-4 mt-8 text-base font-semibold text-gray-800">Thành viên nhóm</h3>
        <p class="mb-4 text-sm text-gray-500">Avatar URL tùy chọn, chỉ chấp nhận liên kết HTTP hoặc HTTPS. Để trống cả dòng để xóa thành viên.</p>
        <?php foreach ($form['team'] as $index => $member): ?>
            <div class="adminFormGrid mb-4">
                <div class="adminField">
                    <label class="<?= $labelClass ?>" for="team-name-<?= $index ?>">Tên</label>
                    <input class="<?= $inputClass ?>" id="team-name-<?= $index ?>" name="team[<?= $index ?>][name]" maxlength="80" value="<?= e($member['name'] ?? '') ?>">
                </div>
                <div class="adminField">
                    <label class="<?= $labelClass ?>" for="team-role-<?= $index ?>">Vai trò</label>
                    <input class="<?= $inputClass ?>" id="team-role-<?= $index ?>" name="team[<?= $index ?>][role]" maxlength="100" value="<?= e($member['role'] ?? '') ?>">
                </div>
                <div class="adminField adminFieldFull">
                    <label class="<?= $labelClass ?>" for="team-avatar-<?= $index ?>">Avatar URL</label>
                    <input class="<?= $inputClass ?>" id="team-avatar-<?= $index ?>" name="team[<?= $index ?>][avatar_url]" type="url" maxlength="500" value="<?= e($member['avatar_url'] ?? '') ?>" placeholder="https://example.com/avatar.jpg">
                </div>
            </div>
        <?php endforeach; ?>

        <button type="submit" class="adminButton adminButtonPrimary mt-4">Lưu nội dung About</button>
    </form>
</section>
