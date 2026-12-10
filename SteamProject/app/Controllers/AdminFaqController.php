<?php
declare(strict_types=1);

require_once BASE_PATH . '/app/Helpers/auth.php';
require_once BASE_PATH . '/app/Helpers/csrf.php';
require_once BASE_PATH . '/app/Helpers/faq_data.php';

final class AdminFaqController
{
    public function index(): array
    {
        $this->requireAdmin();
        $data = getFaqData();
        $categories = $data['categories'];
        $error = '';
        $form = ['id' => 0, 'title' => '', 'cat' => $categories[0] ?? '', 'body' => ''];

        if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST') {
            if (!csrf_check()) {
                $error = 'Phiên làm việc đã hết hạn. Hãy tải lại trang và thử lại.';
            } else {
                $action = (string) ($_POST['action'] ?? '');
                if ($action === 'save') {
                    $form = [
                        'id' => (int) ($_POST['id'] ?? 0),
                        'title' => trim((string) ($_POST['title'] ?? '')),
                        'cat' => (string) ($_POST['cat'] ?? ''),
                        'body' => trim((string) ($_POST['body'] ?? '')),
                    ];
                    $titleLength = mb_strlen($form['title']);
                    $bodyLength = mb_strlen($form['body']);
                    $editing = $form['id'] > 0;

                    if ($titleLength < 5 || $titleLength > 150) {
                        $error = 'Tiêu đề phải từ 5 đến 150 ký tự.';
                    } elseif (!in_array($form['cat'], $categories, true)) {
                        $error = 'Vui lòng chọn danh mục hợp lệ.';
                    } elseif ($bodyLength < 10 || $bodyLength > 5000) {
                        $error = 'Nội dung phải từ 10 đến 5000 ký tự.';
                    } elseif ($editing && !isset($data['faqs'][$form['id']])) {
                        $error = 'Bài viết đang sửa không còn tồn tại.';
                    } else {
                        $blocks = faqTextToBody($form['body']);
                        if (!$blocks) {
                            $error = 'Nội dung không được để trống.';
                        } else {
                            if (!$editing) {
                                $form['id'] = $data['faqs'] ? max(array_keys($data['faqs'])) + 1 : 1;
                            }
                            $data['faqs'][$form['id']] = [
                                'title' => $form['title'], 'cat' => $form['cat'],
                                'updated' => date('Y-m-d'), 'body' => $blocks,
                            ];
                            ksort($data['faqs']);
                            $message = saveFaqData($data) ? ($editing ? 'saved' : 'created') : 'error';
                            $this->redirect('/admin/faqs?msg=' . $message);
                        }
                    }
                } elseif ($action === 'delete') {
                    $id = (int) ($_POST['id'] ?? 0);
                    if (isset($data['faqs'][$id])) {
                        unset($data['faqs'][$id]);
                        $message = saveFaqData($data) ? 'deleted' : 'error';
                    } else {
                        $message = 'error';
                    }
                    $this->redirect('/admin/faqs?msg=' . $message);
                }
            }
        }

        $editId = (int) ($_GET['edit'] ?? 0);
        if ($error === '' && $editId > 0 && isset($data['faqs'][$editId])) {
            $faq = $data['faqs'][$editId];
            $form = ['id' => $editId, 'title' => $faq['title'], 'cat' => $faq['cat'], 'body' => faqBodyToText($faq['body'])];
        }

        $search = trim(mb_substr((string) ($_GET['q'] ?? ''), 0, 100));
        $visible = array_filter($data['faqs'], static fn(array $faq): bool => $search === '' || mb_stripos($faq['title'], $search) !== false);
        $visibleTotal = count($visible);
        $perPage = 10;
        $pageCount = max(1, (int) ceil($visibleTotal / $perPage));
        $requestedPage = filter_var($_GET['page'] ?? 1, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        $page = min($pageCount, $requestedPage === false ? 1 : (int) $requestedPage);
        $visible = array_slice($visible, ($page - 1) * $perPage, $perPage, true);
        $pagination = [
            'page' => $page, 'pages' => $pageCount, 'total' => $visibleTotal,
            'perPage' => $perPage, 'parameter' => 'page', 'action' => BASE_URL . '/admin/faqs',
            'params' => $search === '' ? [] : ['q' => $search],
        ];
        $recent = count(array_filter($data['faqs'], static fn(array $faq): bool => strtotime($faq['updated']) >= strtotime('-30 days')));
        $stats = [
            ['label' => 'Tổng bài viết', 'value' => count($data['faqs']), 'note' => 'Bài trong trung tâm hỗ trợ', 'tone' => 'Blue', 'icon' => 'doc'],
            ['label' => 'Danh mục', 'value' => count($categories), 'note' => 'Nhóm câu hỏi', 'tone' => 'Green', 'icon' => 'tag'],
            ['label' => 'Cập nhật gần đây', 'value' => $recent, 'note' => 'Trong 30 ngày qua', 'tone' => 'Orange', 'icon' => 'clock'],
            ['label' => 'Kết quả tìm kiếm', 'value' => $visibleTotal, 'note' => 'Bài phù hợp bộ lọc', 'tone' => 'Purple', 'icon' => 'zoom'],
        ];

        return compact('data', 'categories', 'error', 'form', 'search', 'visible', 'visibleTotal', 'pagination', 'stats') + ['msg' => (string) ($_GET['msg'] ?? '')];
    }

    private function requireAdmin(): void
    {
        if (!isAdminUser()) {
            header('Location: ' . BASE_URL . '/login', true, 302);
            exit;
        }
    }

    private function redirect(string $path): void
    {
        header('Location: ' . BASE_URL . $path, true, 303);
        exit;
    }
}
