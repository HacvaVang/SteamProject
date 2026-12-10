<?php
declare(strict_types=1);

require_once BASE_PATH . '/app/Helpers/csrf.php';
require_once BASE_PATH . '/database/db_connect.php';
require_once BASE_PATH . '/app/Helpers/news_hub.php';

class NewsController
{
    /**
     * Every community post is shown as "Community" on the site. community_posts.post_type is kept
     * in the database (old rows keep their value); new posts are stored as 'Discussion'.
     */
    private const COMMUNITY_POST_TYPE = 'Discussion';

    private function requireAdmin(): void
    {
        if (!isAdminUser()) {
            $this->json(['ok' => false, 'message' => 'Bạn không có quyền thực hiện thao tác này.'], 403);
        }
        if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST' && !csrf_check()) {
            $this->json(['ok' => false, 'message' => 'Phiên làm việc đã hết hạn, hãy tải lại trang.'], 419);
        }
    }

    private function json(array $payload, int $status = 200): void
    {
        http_response_code($status);
        header('Content-Type: application/json; charset=utf-8');
        header('Cache-Control: no-store');
        echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        exit;
    }

    private function db(): PDO
    {
        return getAppDatabaseConnection();
    }

    private function authorId(): int
    {
        $db = $this->db();
        $sessionUser = currentAuthenticatedUser();
        $accountId = (int) ($sessionUser['account_id'] ?? 0);
        $check = $db->prepare(
            "SELECT u.account_id
             FROM users u
             JOIN roles r ON r.role_id = u.role_id
             WHERE u.account_id = ?
               AND u.status = 'active'
               AND r.role_key = 'admin'
             LIMIT 1"
        );
        $check->execute([$accountId]);
        $found = $check->fetchColumn();
        if (!$found) {
            $this->json(['ok' => false, 'message' => 'Tài khoản Admin không còn hợp lệ.'], 403);
        }
        return (int) $found;
    }

    public function data(): void
    {
        $this->requireAdmin();
        try {
            $db = $this->db();
            $comments = $db->query(
                "SELECT cm.comment_id, cm.article_id, cm.content, cm.created_at,
                        COALESCE(u.user_name, cm.guest_name, 'Guest') AS display_user,
                        a.title AS article_title, a.game_id
                 FROM product_news_comments cm
                 JOIN product_news a ON a.article_id = cm.article_id
                 LEFT JOIN users u ON u.account_id = cm.account_id
                 ORDER BY cm.created_at DESC, cm.comment_id DESC"
            )->fetchAll();

            $games = $db->query("SELECT game_id, name FROM games WHERE is_active = 1 ORDER BY name")->fetchAll();

            $mappedComments = array_map(static function (array $row): array {
                return [
                    'id' => (int) $row['comment_id'],
                    'articleId' => (int) $row['article_id'],
                    'articleTitle' => $row['article_title'],
                    'gameId' => (int) $row['game_id'],
                    'user' => $row['display_user'],
                    'text' => $row['content'],
                    'date' => $row['created_at'],
                ];
            }, $comments);

            $posts = $db->query(
                "SELECT p.post_id, p.game_id, g.name AS game_name, p.title, p.body,
                        p.created_at,
                        COALESCE(NULLIF(u.display_name, ''), u.user_name) AS author_name,
                        (SELECT COUNT(*) FROM community_post_comments cc WHERE cc.post_id = p.post_id) AS comment_count
                 FROM community_posts p
                 JOIN games g ON g.game_id = p.game_id
                 JOIN users u ON u.account_id = p.account_id
                 ORDER BY p.created_at DESC, p.post_id DESC"
            )->fetchAll();
            $postComments = $db->query(
                "SELECT c.comment_id, c.post_id, c.content, c.created_at,
                        COALESCE(NULLIF(u.display_name, ''), u.user_name) AS display_user,
                        p.title AS post_title, p.game_id
                 FROM community_post_comments c
                 JOIN community_posts p ON p.post_id = c.post_id
                 JOIN users u ON u.account_id = c.account_id
                 ORDER BY c.created_at DESC, c.comment_id DESC"
            )->fetchAll();

            $mappedPosts = array_map(static function (array $row): array {
                return [
                    'id' => (int) $row['post_id'],
                    'gameId' => (int) $row['game_id'],
                    'gameName' => $row['game_name'],
                    'title' => $row['title'],
                    'excerpt' => mb_substr(trim(preg_replace('/\s+/', ' ', (string) $row['body']) ?? ''), 0, 160),
                    'body' => (string) $row['body'],
                    'author' => $row['author_name'],
                    'date' => substr((string) $row['created_at'], 0, 10),
                    'commentCount' => (int) $row['comment_count'],
                ];
            }, $posts);
            $mappedPostComments = array_map(static function (array $row): array {
                return [
                    'id' => (int) $row['comment_id'],
                    'postId' => (int) $row['post_id'],
                    'gameId' => (int) $row['game_id'],
                    'user' => $row['display_user'],
                    'text' => $row['content'],
                    'postTitle' => $row['post_title'],
                    'date' => substr((string) $row['created_at'], 0, 16),
                ];
            }, $postComments);

            $this->json([
                'ok' => true,
                'comments' => $mappedComments,
                'posts' => $mappedPosts,
                'postComments' => $mappedPostComments,
                'games' => $games,
            ]);
        } catch (Throwable $error) {
            error_log('News admin data error: ' . $error->getMessage());
            $reason = $error->getPrevious() ? $error->getPrevious()->getMessage() : $error->getMessage();
            $this->json([
                'ok' => false,
                'message' => 'Không thể tải dữ liệu tin tức từ MariaDB (' . mb_substr($reason, 0, 160) . ').',
            ], 500);
        }
    }

    /** Admin: delete a comment on a news article. */
    public function moderateComment(): void
    {
        $this->requireAdmin();
        $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT);
        if (!$id || $id < 1 || ($_POST['action'] ?? '') !== 'delete') {
            $this->json(['ok' => false, 'message' => 'Thao tác bình luận không hợp lệ.'], 422);
        }
        $this->db()->prepare('DELETE FROM product_news_comments WHERE comment_id = ?')->execute([$id]);
        $this->json(['ok' => true, 'message' => 'Đã xóa bình luận.']);
    }

    /**
     * Public endpoint: a signed-in member comments on a published article.
     * The comment is shown at once; the admin can edit or delete it in /admin/news.
     */
    public function comment(): void
    {
        $accountId = $this->requireMember('news_last_comment', 10);
        $articleId = filter_var($_POST['article_id'] ?? '', FILTER_VALIDATE_INT);
        $content = trim((string) ($_POST['content'] ?? ''));
        $length = mb_strlen($content);
        if (!$articleId || $articleId < 1) {
            $this->json(['ok' => false, 'message' => 'Article not found.'], 422);
        }
        if ($length < 3 || $length > 500) {
            $this->json(['ok' => false, 'message' => 'Comment must be 3-500 characters.'], 422);
        }
        try {
            $db = $this->db();
            $check = $db->prepare(
                "SELECT article_id FROM product_news
                 WHERE article_id = ? AND status = 'published'
                   AND (published_at IS NULL OR published_at <= NOW())"
            );
            $check->execute([$articleId]);
            if (!$check->fetchColumn()) {
                $this->json(['ok' => false, 'message' => 'Article not found.'], 404);
            }
            $insert = $db->prepare(
                "INSERT INTO product_news_comments (article_id, account_id, content, status) VALUES (?, ?, ?, 'approved')"
            );
            $insert->execute([$articleId, $accountId, $content]);
            $_SESSION['news_last_comment'] = time();
            $this->json(['ok' => true, 'message' => 'Comment posted.', 'comment' => [
                'id' => (int) $db->lastInsertId(),
                'user' => hubSessionUserName(),
                'date' => gmdate('Y-m-d'),
                'text' => $content,
            ]]);
        } catch (Throwable $error) {
            error_log('News comment error: ' . $error->getMessage());
            $this->json(['ok' => false, 'message' => 'Could not save your comment to the database.'], 500);
        }
    }

    /* ------------------------------------------------------------------
     * Community hub: member posts and comments (community_posts tables)
     * ------------------------------------------------------------------ */

    /** Return the active database account for the signed-in member, or zero. */
    private function memberAccountId(PDO $db): int
    {
        $user = currentAuthenticatedUser();
        $accountId = (int) ($user['account_id'] ?? 0);
        if ($accountId < 1) {
            return 0;
        }

        $find = $db->prepare("SELECT account_id FROM users WHERE account_id = ? AND status = 'active' LIMIT 1");
        $find->execute([$accountId]);
        $found = $find->fetchColumn();
        return $found === false ? 0 : (int) $found;
    }

    /** Common guard for the public write endpoints: CSRF, sign-in and a per-session cooldown. */
    private function requireMember(string $cooldownKey, int $seconds): int
    {
        if (!csrf_check()) {
            $this->json(['ok' => false, 'message' => 'Your session expired, please reload the page.'], 419);
        }
        if (hubSessionUserName() === '') {
            $this->json(['ok' => false, 'message' => 'Only signed-in members can do this.'], 401);
        }
        if (time() - (int) ($_SESSION[$cooldownKey] ?? 0) < $seconds) {
            $this->json(['ok' => false, 'message' => 'You are posting too fast, please wait a few seconds.'], 429);
        }
        $accountId = $this->memberAccountId($this->db());
        if ($accountId < 1) {
            $this->json(['ok' => false, 'message' => 'This account cannot post right now.'], 403);
        }
        return $accountId;
    }

    /** Public endpoint: a signed-in member comments on a published community post. */
    public function createPostComment(): void
    {
        $accountId = $this->requireMember('news_last_comment', 10);
        $postId = filter_var($_POST['post_id'] ?? '', FILTER_VALIDATE_INT);
        $content = trim((string) ($_POST['content'] ?? ''));
        $length = mb_strlen($content);
        if (!$postId || $postId < 1) {
            $this->json(['ok' => false, 'message' => 'Post not found.'], 422);
        }
        if ($length < 3 || $length > 500) {
            $this->json(['ok' => false, 'message' => 'Comment must be 3-500 characters.'], 422);
        }
        try {
            $db = $this->db();
            $check = $db->prepare("SELECT post_id FROM community_posts WHERE post_id = ? AND status = 'published'");
            $check->execute([$postId]);
            if (!$check->fetchColumn()) {
                $this->json(['ok' => false, 'message' => 'Post not found.'], 404);
            }
            $insert = $db->prepare(
                "INSERT INTO community_post_comments (post_id, account_id, content, status) VALUES (?, ?, ?, 'published')"
            );
            $insert->execute([$postId, $accountId, $content]);
            $_SESSION['news_last_comment'] = time();
            $this->json(['ok' => true, 'message' => 'Comment posted.', 'comment' => [
                'id' => (int) $db->lastInsertId(),
                'user' => hubSessionUserName(),
                'date' => gmdate('Y-m-d'),
                'text' => $content,
            ]]);
        } catch (Throwable $error) {
            error_log('Community comment error: ' . $error->getMessage());
            $this->json(['ok' => false, 'message' => 'Could not save your comment to the database.'], 500);
        }
    }

    /** Admin: delete a community post (its comments are deleted with it). */
    public function moderatePost(): void
    {
        $this->requireAdmin();
        $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT);
        if (!$id || $id < 1 || ($_POST['action'] ?? '') !== 'delete') {
            $this->json(['ok' => false, 'message' => 'Thao tác bài đăng không hợp lệ.'], 422);
        }
        $this->db()->prepare('DELETE FROM community_posts WHERE post_id = ?')->execute([$id]);
        $this->json(['ok' => true, 'message' => 'Đã xóa bài đăng.']);
    }

    /** Admin: delete a comment on a community post. */
    public function moderatePostComment(): void
    {
        $this->requireAdmin();
        $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT);
        if (!$id || $id < 1 || ($_POST['action'] ?? '') !== 'delete') {
            $this->json(['ok' => false, 'message' => 'Thao tác bình luận không hợp lệ.'], 422);
        }
        $this->db()->prepare('DELETE FROM community_post_comments WHERE comment_id = ?')->execute([$id]);
        $this->json(['ok' => true, 'message' => 'Đã xóa bình luận.']);
    }

    /**
     * Admin: create or edit a community post (game, title, body).
     * New posts are written under the admin's own account; edits keep the original author.
     */
    public function savePost(): void
    {
        $this->requireAdmin();
        try {
            $db = $this->db();
            $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT) ?: 0;
            $gameId = filter_var($_POST['game_id'] ?? '', FILTER_VALIDATE_INT);
            $title = trim((string) ($_POST['title'] ?? ''));
            $body = trim(str_replace(["\r\n", "\r"], "\n", (string) ($_POST['body'] ?? '')));

            $check = $db->prepare('SELECT game_id FROM games WHERE game_id = ? AND is_active = 1');
            $check->execute([(int) $gameId]);
            if (!$gameId || !$check->fetchColumn()) {
                $this->json(['ok' => false, 'message' => 'Vui lòng chọn một game đang hoạt động.'], 422);
            }
            if (mb_strlen($title) < 5 || mb_strlen($title) > 150) {
                $this->json(['ok' => false, 'message' => 'Tiêu đề phải từ 5 đến 150 ký tự.'], 422);
            }
            if (mb_strlen($body) < 10 || mb_strlen($body) > 10000) {
                $this->json(['ok' => false, 'message' => 'Nội dung phải từ 10 đến 10.000 ký tự.'], 422);
            }

            if ($id > 0) {
                $exists = $db->prepare('SELECT post_id FROM community_posts WHERE post_id = ?');
                $exists->execute([$id]);
                if (!$exists->fetchColumn()) {
                    $this->json(['ok' => false, 'message' => 'Không tìm thấy bài đăng cần sửa.'], 404);
                }
                $db->prepare(
                    'UPDATE community_posts SET game_id=?, title=?, body=? WHERE post_id=?'
                )->execute([(int) $gameId, $title, $body, $id]);
            } else {
                $db->prepare(
                    'INSERT INTO community_posts
                     (game_id, account_id, post_type, title, body, status)
                     VALUES (?, ?, ?, ?, ?, ?)'
                )->execute([(int) $gameId, $this->authorId(), self::COMMUNITY_POST_TYPE, $title, $body, 'published']);
                $id = (int) $db->lastInsertId();
            }
            $this->json(['ok' => true, 'message' => 'Đã lưu bài đăng.', 'id' => $id]);
        } catch (Throwable $error) {
            error_log('News admin post save error: ' . $error->getMessage());
            $this->json(['ok' => false, 'message' => 'Không thể lưu bài đăng vào database.'], 500);
        }
    }

    /**
     * Admin: edit the text of a comment (on a news article: source=article, or on a community
     * post: source=post), or add a new comment to a community post (target_id) under the admin's account.
     */
    public function saveComment(): void
    {
        $this->requireAdmin();
        try {
            $db = $this->db();
            $source = (string) ($_POST['source'] ?? '');
            $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT) ?: 0;
            $targetId = filter_var($_POST['target_id'] ?? '', FILTER_VALIDATE_INT) ?: 0;
            $content = trim((string) ($_POST['content'] ?? ''));

            if (!in_array($source, ['article', 'post'], true)) {
                $this->json(['ok' => false, 'message' => 'Nguồn bình luận không hợp lệ.'], 422);
            }
            if (mb_strlen($content) < 3 || mb_strlen($content) > 2000) {
                $this->json(['ok' => false, 'message' => 'Bình luận phải từ 3 đến 2000 ký tự.'], 422);
            }
            $table = $source === 'article' ? 'product_news_comments' : 'community_post_comments';

            if ($id > 0) {
                $update = $db->prepare("UPDATE {$table} SET content = ? WHERE comment_id = ?");
                $update->execute([$content, $id]);
                if ($update->rowCount() === 0) {
                    $exists = $db->prepare("SELECT comment_id FROM {$table} WHERE comment_id = ?");
                    $exists->execute([$id]);
                    if (!$exists->fetchColumn()) {
                        $this->json(['ok' => false, 'message' => 'Không tìm thấy bình luận cần sửa.'], 404);
                    }
                }
            } else {
                $parent = $db->prepare('SELECT post_id FROM community_posts WHERE post_id = ?');
                $parent->execute([$targetId]);
                if ($source !== 'post' || !$parent->fetchColumn()) {
                    $this->json(['ok' => false, 'message' => 'Hãy chọn một bài đăng cộng đồng để bình luận.'], 422);
                }
                $db->prepare("INSERT INTO community_post_comments (post_id, account_id, content, status) VALUES (?, ?, ?, 'published')")
                   ->execute([$targetId, $this->authorId(), $content]);
                $id = (int) $db->lastInsertId();
            }
            $this->json(['ok' => true, 'message' => 'Đã lưu bình luận.', 'id' => $id]);
        } catch (Throwable $error) {
            error_log('News admin comment save error: ' . $error->getMessage());
            $this->json(['ok' => false, 'message' => 'Không thể lưu bình luận vào database.'], 500);
        }
    }
}
