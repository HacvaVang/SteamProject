<?php

require_once BASE_PATH . '/app/Helpers/csrf.php';
require_once BASE_PATH . '/app/Helpers/auth.php';
require_once BASE_PATH . '/app/Helpers/qa_data.php';

class QaController
{
    public function ask(): void
    {
        if (!csrf_check()) {
            $this->redirect('/qa?error=csrf&ask=1');
        }

        $title = trim((string) ($_POST['title'] ?? ''));
        $body = trim((string) ($_POST['body'] ?? ''));
        $tagsInput = trim((string) ($_POST['tags'] ?? ''));
        if (mb_strlen($title) < 10 || mb_strlen($title) > 150 || mb_strlen($body) < 20 || mb_strlen($body) > 2000 || mb_strlen($tagsInput) > 80) {
            $this->redirect('/qa?error=validation&ask=1');
        }

        $tags = array_values(array_unique(array_filter(array_map('trim', explode(',', $tagsInput)), static fn($tag) => $tag !== '')));
        foreach ($tags as $tag) {
            if (mb_strlen($tag) > 30) {
                $this->redirect('/qa?error=validation&ask=1');
            }
        }
        $tags = array_slice($tags, 0, 8);

        $statement = qaDb()->prepare(
            'INSERT INTO qa_questions (title, body, author, created_at, views, votes, tags_json, status)
             VALUES (:title, :body, :author, CURRENT_TIMESTAMP, 0, 0, :tags, \'pending\')'
        );
        $statement->execute([
            ':title' => $title,
            ':body' => $body,
            ':author' => $this->authorName(),
            ':tags' => json_encode($tags, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES),
        ]);

        $this->redirect('/qa?submitted=1');
    }

    public function answer(): void
    {
        $questionId = filter_var($_POST['question_id'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        if (!csrf_check()) {
            $this->redirect('/qa/detail?id=' . (int) $questionId . '&error=csrf#answerForm');
        }
        $body = trim((string) ($_POST['body'] ?? ''));
        if ($questionId === false || mb_strlen($body) < 20 || mb_strlen($body) > 2000) {
            $this->redirect('/qa/detail?id=' . max(0, (int) $questionId) . '&error=validation#answerForm');
        }

        $db = qaDb();
        $exists = $db->prepare("SELECT id FROM qa_questions WHERE id = ? AND status = 'approved'");
        $exists->execute([(int) $questionId]);
        if (!$exists->fetchColumn()) {
            $this->redirect('/qa?error=question');
        }

        $statement = $db->prepare(
            'INSERT INTO qa_answers (question_id, body, author, created_at, votes, accepted, status)
             VALUES (:question_id, :body, :author, CURRENT_TIMESTAMP, 0, 0, \'pending\')'
        );
        $statement->execute([
            ':question_id' => (int) $questionId,
            ':body' => $body,
            ':author' => $this->authorName(),
        ]);

        $this->redirect('/qa/detail?id=' . (int) $questionId . '&submitted=1');
    }

    private function authorName(): string
    {
        $user = currentAuthenticatedUser();
        return $user['username'] ?? 'Guest';
    }

    private function redirect(string $location): void
    {
        header('Location: ' . BASE_URL . $location, true, 303);
        exit;
    }
}
