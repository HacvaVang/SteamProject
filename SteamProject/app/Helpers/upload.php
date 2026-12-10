<?php
/** Server-side local image uploads; compatible with main branch's uploadImage(). */
function uploadImage(array $file, string $folder, string &$error): string
{
    if (($file['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) { return ''; }
    if (($file['error'] ?? null) !== UPLOAD_ERR_OK || !is_uploaded_file((string) ($file['tmp_name'] ?? ''))) {
        $error = 'Tải ảnh lên không thành công.'; return '';
    }
    if (($file['size'] ?? 0) <= 0 || $file['size'] > 2 * 1024 * 1024) {
        $error = 'Dung lượng ảnh phải từ 1 byte đến 2MB.'; return '';
    }
    if (!preg_match('/^[a-z0-9_-]+$/', $folder)) { $error = 'Thư mục upload không hợp lệ.'; return ''; }
    $allowed = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/gif' => 'gif', 'image/webp' => 'webp'];
    $mime = (new finfo(FILEINFO_MIME_TYPE))->file($file['tmp_name']);
    $info = @getimagesize($file['tmp_name']);
    if (!$info || !isset($allowed[$mime]) || $info[0] > 6000 || $info[1] > 6000) {
        $error = 'Ảnh phải là JPG, PNG, GIF hoặc WEBP, kích thước tối đa 6000px.'; return '';
    }
    $directory = dirname(__DIR__, 2) . '/public/uploads/' . $folder;
    if (!is_dir($directory) && !mkdir($directory, 0775, true) && !is_dir($directory)) {
        $error = 'Không tạo được thư mục ảnh.'; return '';
    }
    $name = bin2hex(random_bytes(16)) . '.' . $allowed[$mime];
    if (!move_uploaded_file($file['tmp_name'], $directory . '/' . $name)) {
        $error = 'Không lưu được ảnh lên máy chủ.'; return '';
    }
    @chmod($directory . '/' . $name, 0644);
    return '/public/uploads/' . $folder . '/' . $name;
}
function deleteUploadedImage(string $webPath, string $folder = 'site'): void
{
    if (!preg_match('/^[a-z0-9_-]+$/', $folder)) { return; }
    $prefix = '/public/uploads/' . $folder . '/';
    if (strpos($webPath, $prefix) !== 0 || basename($webPath) !== substr($webPath, strlen($prefix))) { return; }
    $file = dirname(__DIR__, 2) . '/public/uploads/' . $folder . '/' . basename($webPath);
    if (is_file($file)) { @unlink($file); }
}
