<?php
/* Upload ảnh lên server (không dùng link ảnh ngoài).
   Trả về đường dẫn web nếu thành công, '' nếu không có file hoặc lỗi (lỗi ghi vào $error). */
function uploadImage(array $file, string $folder, string &$error): string
{
    if (($file['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) {
        return '';
    }
    if ($file['error'] !== UPLOAD_ERR_OK) {
        $error = 'Upload ảnh bị lỗi, vui lòng thử lại.';
        return '';
    }
    if ($file['size'] > 2 * 1024 * 1024) {
        $error = 'Ảnh tối đa 2MB.';
        return '';
    }

    // Kiểm tra loại file thật bằng nội dung, không tin tên file
    $allowed = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/gif' => 'gif', 'image/webp' => 'webp'];
    $finfo   = new finfo(FILEINFO_MIME_TYPE);
    $mime    = $finfo->file($file['tmp_name']);
    if (!isset($allowed[$mime])) {
        $error = 'Ảnh phải là JPG, PNG, GIF hoặc WEBP.';
        return '';
    }

    $dir = dirname(__DIR__, 2) . '/public/uploads/' . $folder;
    if (!is_dir($dir) && !mkdir($dir, 0775, true) && !is_dir($dir)) {
        $error = 'Không tạo được thư mục upload.';
        return '';
    }

    $name = bin2hex(random_bytes(8)) . '.' . $allowed[$mime];   // đặt tên ngẫu nhiên
    if (!move_uploaded_file($file['tmp_name'], $dir . '/' . $name)) {
        $error = 'Không lưu được ảnh.';
        return '';
    }
    return '/public/uploads/' . $folder . '/' . $name;
}

// Xoá ảnh cũ (chỉ xoá ảnh nằm trong uploads/site)
function deleteUploadedImage(string $webPath): void
{
    $prefix = '/public/uploads/site/';
    if (strpos($webPath, $prefix) !== 0) {
        return;
    }
    $full = dirname(__DIR__, 2) . $prefix . basename($webPath);
    if (is_file($full)) {
        unlink($full);
    }
}