<?php
declare(strict_types=1);

require_once BASE_PATH . '/app/Helpers/auth.php';
require_once BASE_PATH . '/app/Helpers/csrf.php';
require_once BASE_PATH . '/app/Helpers/about_data.php';

final class AdminAboutController
{
    public function index(): array
    {
        if (!isAdminUser()) {
            header('Location: ' . BASE_URL . '/login', true, 302);
            exit;
        }

        $content = getAboutPageContent();
        $errors = [];
        $saved = (($_GET['msg'] ?? '') === 'saved');

        if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST') {
            $content = [
                'stats' => $this->readRows($_POST['stats'] ?? null, ['value', 'label'], 9),
                'features' => $this->readRows($_POST['features'] ?? null, ['title', 'text'], 9),
                'team' => $this->readRows($_POST['team'] ?? null, ['name', 'role', 'avatar_url'], 13),
            ];
            if (!csrf_check()) { $errors[] = 'Phiên làm việc hết hạn. Hãy tải lại trang.'; }
            $this->validateStats($content['stats'], $errors);
            $this->validateFeatures($content['features'], $errors);
            $this->validateTeam($content['team'], $errors);

            if (!$errors) {
                try {
                    if (saveAboutPageContent($content)) {
                        $this->redirect('/admin/about?msg=saved');
                    }
                } catch (Throwable $error) {
                    error_log('About content save failed: ' . $error->getMessage());
                }
                $errors[] = 'Không lưu được nội dung About. Hãy kiểm tra cấu hình cơ sở dữ liệu.';
            }
        }

        $form = [
            'stats' => $this->withBlankRow($content['stats'], ['value' => '', 'label' => ''], 8),
            'features' => $this->withBlankRow($content['features'], ['title' => '', 'text' => ''], 8),
            'team' => $this->withBlankRow($content['team'], ['name' => '', 'role' => '', 'avatar_url' => ''], 12),
        ];

        return compact('form', 'errors', 'saved');
    }

    private function readRows(mixed $input, array $fields, int $maxRows): array
    {
        if (!is_array($input)) { return []; }
        $rows = [];
        foreach (array_slice($input, 0, $maxRows) as $row) {
            if (!is_array($row)) { continue; }
            $clean = [];
            foreach ($fields as $field) {
                $value = $row[$field] ?? '';
                $clean[$field] = is_string($value) ? trim($value) : '';
            }
            if (count(array_filter($clean, static fn(string $value): bool => $value !== '')) > 0) {
                $rows[] = $clean;
            }
        }
        return $rows;
    }

    private function validateStats(array $rows, array &$errors): void
    {
        if (count($rows) > 8) { $errors[] = 'Chỉ được có tối đa 8 số liệu.'; }
        foreach ($rows as $index => $row) {
            if ($row['value'] === '' || $row['label'] === '') { $errors[] = 'Mỗi số liệu cần có giá trị và nhãn (dòng ' . ($index + 1) . ').'; }
            if (mb_strlen($row['value']) > 40 || mb_strlen($row['label']) > 80) { $errors[] = 'Giá trị số liệu tối đa 40 ký tự, nhãn tối đa 80 ký tự.'; }
        }
    }

    private function validateFeatures(array $rows, array &$errors): void
    {
        if (count($rows) > 8) { $errors[] = 'Chỉ được có tối đa 8 tính năng.'; }
        foreach ($rows as $index => $row) {
            if ($row['title'] === '' || $row['text'] === '') { $errors[] = 'Mỗi tính năng cần có tiêu đề và mô tả (dòng ' . ($index + 1) . ').'; }
            if (mb_strlen($row['title']) > 80 || mb_strlen($row['text']) > 500) { $errors[] = 'Tiêu đề tính năng tối đa 80 ký tự, mô tả tối đa 500 ký tự.'; }
        }
    }

    private function validateTeam(array $rows, array &$errors): void
    {
        if (count($rows) > 12) { $errors[] = 'Chỉ được có tối đa 12 thành viên.'; }
        foreach ($rows as $index => $row) {
            if ($row['name'] === '' || $row['role'] === '') { $errors[] = 'Mỗi thành viên cần có tên và vai trò (dòng ' . ($index + 1) . ').'; }
            if (mb_strlen($row['name']) > 80 || mb_strlen($row['role']) > 100 || mb_strlen($row['avatar_url']) > 500) { $errors[] = 'Tên tối đa 80 ký tự, vai trò tối đa 100 ký tự, URL ảnh tối đa 500 ký tự.'; }
            if ($row['avatar_url'] !== '' && (!filter_var($row['avatar_url'], FILTER_VALIDATE_URL) || !preg_match('#^https?://#i', $row['avatar_url']))) {
                $errors[] = 'URL avatar thành viên phải là đường dẫn HTTP hoặc HTTPS.';
            }
        }
    }

    private function withBlankRow(array $rows, array $blank, int $max): array
    {
        if (count($rows) < $max) { $rows[] = $blank; }
        return $rows;
    }

    private function redirect(string $path): void
    {
        header('Location: ' . BASE_URL . $path, true, 303);
        exit;
    }
}
