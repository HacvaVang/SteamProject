<?php
declare(strict_types=1);

require_once BASE_PATH . '/app/Helpers/auth.php';
require_once BASE_PATH . '/app/Helpers/csrf.php';
require_once BASE_PATH . '/app/Helpers/qa_data.php';

final class AdminQaController
{
    private const STATUSES = ['pending' => 'Chờ duyệt', 'approved' => 'Đã duyệt', 'rejected' => 'Đã từ chối'];

    public function index(): array
    {
        $this->requireAdmin();
        $data = getQaData();
        $tab = (string) ($_GET['status'] ?? 'pending');
        if (!isset(self::STATUSES[$tab])) { $tab = 'pending'; }

        if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST') {
            if (!csrf_check()) {
                $this->redirect('/admin/qa?status=' . urlencode($tab) . '&msg=error');
            }
            $action = (string) ($_POST['action'] ?? '');
            $questionId = (int) ($_POST['qid'] ?? 0);
            $answerId = (int) ($_POST['aid'] ?? 0);
            $back = (string) ($_POST['tab'] ?? 'pending');
            if (!isset(self::STATUSES[$back])) { $back = 'pending'; }
            $newStatus = ['approve' => 'approved', 'reject' => 'rejected'][$action] ?? null;
            $done = false;

            if (isset($data[$questionId]) && ($newStatus !== null || $action === 'delete')) {
                if ($answerId === 0) {
                    if ($action === 'delete') { unset($data[$questionId]); }
                    else { $data[$questionId]['status'] = $newStatus; }
                    $done = true;
                } else {
                    foreach ($data[$questionId]['answers'] as $index => $answer) {
                        if ((int) ($answer['id'] ?? 0) !== $answerId) { continue; }
                        if ($action === 'delete') { unset($data[$questionId]['answers'][$index]); }
                        else { $data[$questionId]['answers'][$index]['status'] = $newStatus; }
                        $data[$questionId]['answers'] = array_values($data[$questionId]['answers']);
                        $done = true;
                        break;
                    }
                }
            }

            $message = $done && saveQaData($data)
                ? ($action === 'delete' ? 'deleted' : $newStatus)
                : 'error';
            if (($_POST['from'] ?? '') === 'detail' && isset($data[$questionId])) {
                $this->redirect('/admin/qa/detail?id=' . $questionId . '&msg=' . $message);
            }
            $this->redirect('/admin/qa?status=' . urlencode($back) . '&msg=' . $message);
        }

        $statusCounts = array_fill_keys(array_keys(self::STATUSES), 0);
        $totalAnswers = 0;
        $answers = [];
        foreach ($data as $questionId => $question) {
            if (isset($statusCounts[$question['status']])) { $statusCounts[$question['status']]++; }
            foreach ($question['answers'] as $answer) {
                $totalAnswers++;
                if (isset($statusCounts[$answer['status']])) { $statusCounts[$answer['status']]++; }
                if ($answer['status'] === $tab) {
                    $answers[] = ['qid' => $questionId, 'question' => $question, 'answer' => $answer];
                }
            }
        }
        $questions = array_filter($data, static fn(array $question): bool => $question['status'] === $tab);
        $stats = [
            ['label' => 'Chờ duyệt', 'value' => $statusCounts['pending'], 'note' => 'Câu hỏi và trả lời mới', 'tone' => 'Orange', 'icon' => 'clock'],
            ['label' => 'Đã duyệt', 'value' => $statusCounts['approved'], 'note' => 'Đang hiển thị công khai', 'tone' => 'Green', 'icon' => 'check'],
            ['label' => 'Đã từ chối', 'value' => $statusCounts['rejected'], 'note' => 'Đã bị ẩn', 'tone' => 'Red', 'icon' => 'x'],
            ['label' => 'Câu trả lời', 'value' => $totalAnswers, 'note' => 'Tổng số trong hệ thống', 'tone' => 'Blue', 'icon' => 'chat'],
        ];

        return [
            'data' => $data, 'tab' => $tab, 'statuses' => self::STATUSES,
            'statusCounts' => $statusCounts, 'questions' => $questions,
            'answers' => $answers, 'stats' => $stats, 'msg' => (string) ($_GET['msg'] ?? ''),
        ];
    }

    public function detail(): array
    {
        $this->requireAdmin();
        $id = (int) ($_GET['id'] ?? 0);
        $data = getQaData();
        $question = $data[$id] ?? null;
        if (!$question) { http_response_code(404); }
        return [
            'id' => $id, 'q' => $question,
            'msg' => (string) ($_GET['msg'] ?? ''),
            'notices' => [
                'approved' => 'Đã duyệt và hiển thị công khai.',
                'rejected' => 'Đã từ chối / gỡ bài.',
                'deleted' => 'Đã xóa.',
            ],
        ];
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
