<?php
declare(strict_types=1);

require_once BASE_PATH . '/app/Helpers/product_data.php';
require_once BASE_PATH . '/app/Helpers/csrf.php';
require_once BASE_PATH . '/database/news_db_connect.php';
require_once BASE_PATH . '/app/Helpers/news_hub.php';

class NewsController
{
    private const GUIDE_CATEGORIES = [
        'Co-op', 'Multiplayer', 'Gameplay Basics', 'Modding Or Configuration', 'Secrets', 'Walkthroughs',
        'Game Modes', 'Achievements', 'Characters', 'Weapons', 'Workshop', 'Maps Or Levels',
        'Story Or Lore', 'Classes', 'Loot', 'Crafting', 'Trading',
    ];
    private const DISCUSSION_SUBS = [
        'General Discussions', 'Looking for Group', 'Help & Troubleshooting',
        'Feedback & Suggestions', 'Early Access Feedback',
    ];

    private function requireAdmin(): void
    {
        if (!isAdminUser()) {
            $this->json(['ok' => false, 'message' => 'Bạn không có quyền thực hiện thao tác này.'], 403);
        }
        if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST' && !csrf_check()) {
            $this->json(['ok' => false, 'message' => 'Phiên làm việc đã hết hạn, hãy tải lại trang.'], 419);
        }
    }

    /** Remove an uploaded news thumbnail from disk (only files inside public/uploads/news). */
    private function deleteThumbnailFile(?string $url): void
    {
        if (!$url || strpos($url, '/public/uploads/news/') !== 0) {
            return;
        }
        $path = BASE_PATH . '/public/uploads/news/' . basename($url);
        if (is_file($path)) {
            @unlink($path);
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
        return getNewsDatabaseConnection();
    }

    private function cleanArticleHtml(string $html): string
    {
        $allowed = '<p><br><strong><b><em><i><u><h2><h3><ul><ol><li><blockquote><a><div>';
        $html = strip_tags($html, $allowed);
        // Remove dangerous attributes and unsafe links even if a client bypasses JS validation.
        if (class_exists(DOMDocument::class)) {
            $previous = libxml_use_internal_errors(true);
            $dom = new DOMDocument('1.0', 'UTF-8');
            $dom->loadHTML('<?xml encoding="UTF-8"><div id="news-root">' . $html . '</div>', LIBXML_HTML_NOIMPLIED | LIBXML_HTML_NODEFDTD);
            $root = $dom->getElementsByTagName('div')->item(0);
            if ($root) {
                $walk = function (DOMNode $node) use (&$walk, $dom): void {
                    foreach (iterator_to_array($node->childNodes) as $child) {
                        if ($child instanceof DOMElement) {
                            if (!in_array(strtolower($child->tagName), ['p','br','strong','b','em','i','u','h2','h3','ul','ol','li','blockquote','a','div'], true)) {
                                $child->parentNode?->replaceChild($dom->createTextNode($child->textContent), $child);
                                continue;
                            }
                            $href = $child->tagName === 'a' ? trim($child->getAttribute('href')) : '';
                            while ($child->attributes->length) {
                                $child->removeAttributeNode($child->attributes->item(0));
                            }
                            if ($child->tagName === 'a' && preg_match('/^(https?:\/\/|mailto:)/i', $href)) {
                                $child->setAttribute('href', $href);
                                $child->setAttribute('rel', 'noopener noreferrer');
                                $child->setAttribute('target', '_blank');
                            } elseif ($child->tagName === 'a') {
                                $child->parentNode?->replaceChild($dom->createTextNode($child->textContent), $child);
                                continue;
                            }
                            $walk($child);
                        }
                    }
                };
                $walk($root);
                $result = '';
                foreach ($root->childNodes as $child) {
                    $result .= $dom->saveHTML($child);
                }
                $html = $result;
            }
            libxml_clear_errors();
            libxml_use_internal_errors($previous);
        }
        return trim($html);
    }

    private function authorId(): int
    {
        $db = $this->db();
        $sessionUser = $_SESSION['user'] ?? [];
        if (is_array($sessionUser)) {
            foreach (['account_id', 'user_id'] as $key) {
                $id = filter_var($sessionUser[$key] ?? null, FILTER_VALIDATE_INT);
                if ($id && $id > 0) {
                    $check = $db->prepare("SELECT account_id FROM users WHERE account_id = ? AND status = 'active'");
                    $check->execute([$id]);
                    $found = $check->fetchColumn();
                    if ($found) return (int) $found;
                }
            }
        }

        $admin = $db->query(
            "SELECT u.account_id
             FROM users u JOIN roles r ON r.role_id = u.role_id
             WHERE r.role_key = 'admin' AND u.status = 'active'
             ORDER BY u.account_id LIMIT 1"
        )->fetchColumn();
        if ($admin) return (int) $admin;

        // The site's current admin-mode switch is a development session, not a database login.
        // Create a clearly named system author so the article foreign key remains valid.
        $roleId = $db->query("SELECT role_id FROM roles WHERE role_key = 'admin' LIMIT 1")->fetchColumn();
        if (!$roleId) {
            $db->exec("INSERT INTO roles (role_key, role_name) VALUES ('admin', 'Administrator')");
            $roleId = (int) $db->lastInsertId();
        }
        $username = 'news_system_admin';
        $email = 'news-system-admin@localhost.invalid';
        $find = $db->prepare('SELECT account_id FROM users WHERE user_name = ? OR email = ? LIMIT 1');
        $find->execute([$username, $email]);
        $existing = $find->fetchColumn();
        if ($existing) return (int) $existing;

        $insert = $db->prepare(
            "INSERT INTO users (role_id, user_name, email, password_hash, display_name, status)
             VALUES (?, ?, ?, ?, 'News System Admin', 'active')"
        );
        $insert->execute([
            (int) $roleId,
            $username,
            $email,
            password_hash(bin2hex(random_bytes(32)), PASSWORD_DEFAULT),
        ]);
        return (int) $db->lastInsertId();
    }

    public function data(): void
    {
        $this->requireAdmin();
        try {
            $db = $this->db();
            $articles = $db->query(
                "SELECT a.article_id, a.game_id, g.name AS game_name, a.title, a.slug, a.excerpt,
                        a.content, a.status, a.thumbnail_url, a.published_at, a.meta_title,
                        a.meta_description, a.keywords, a.created_at, u.user_name,
                        c.name AS category_name,
                        (SELECT COUNT(*) FROM product_news_comments cm WHERE cm.article_id = a.article_id) AS comment_count
                 FROM product_news a
                 JOIN games g ON g.game_id = a.game_id
                 JOIN users u ON u.account_id = a.author_id
                 JOIN news_categories c ON c.category_id = a.category_id
                 ORDER BY COALESCE(a.published_at, a.created_at) DESC, a.article_id DESC"
            )->fetchAll();

            $comments = $db->query(
                "SELECT cm.comment_id, cm.article_id, cm.content, cm.status, cm.created_at,
                        COALESCE(u.user_name, cm.guest_name, 'Guest') AS display_user,
                        a.title AS article_title, a.game_id
                 FROM product_news_comments cm
                 JOIN product_news a ON a.article_id = cm.article_id
                 LEFT JOIN users u ON u.account_id = cm.account_id
                 ORDER BY cm.created_at DESC, cm.comment_id DESC"
            )->fetchAll();

            $categories = $db->query('SELECT category_id, name, slug FROM news_categories ORDER BY name')->fetchAll();
            $games = $db->query("SELECT game_id, name FROM games WHERE is_active = 1 ORDER BY name")->fetchAll();

            $mappedArticles = array_map(static function (array $row): array {
                return [
                    'id' => (int) $row['article_id'],
                    'gameId' => (int) $row['game_id'],
                    'gameName' => $row['game_name'],
                    'title' => $row['title'],
                    'slug' => $row['slug'],
                    'excerpt' => $row['excerpt'],
                    'content' => $row['content'],
                    'status' => $row['status'],
                    'date' => $row['published_at'] ? substr((string) $row['published_at'], 0, 10) : substr((string) $row['created_at'], 0, 10),
                    'author' => $row['user_name'],
                    'category' => $row['category_name'],
                    'keywords' => array_values(array_filter(array_map('trim', explode(',', (string) $row['keywords'])))),
                    'metaTitle' => $row['meta_title'] ?? '',
                    'metaDesc' => $row['meta_description'] ?? '',
                    'image' => $row['thumbnail_url'] ?? '',
                    'commentCount' => (int) $row['comment_count'],
                    'hue' => ((int) $row['article_id'] * 47) % 360,
                ];
            }, $articles);

            $mappedComments = array_map(static function (array $row): array {
                return [
                    'id' => (int) $row['comment_id'],
                    'articleId' => (int) $row['article_id'],
                    'gameId' => (int) $row['game_id'],
                    'user' => $row['display_user'],
                    'text' => $row['content'],
                    'date' => $row['created_at'],
                    'status' => $row['status'],
                ];
            }, $comments);

            $posts = $db->query(
                "SELECT p.post_id, p.game_id, g.name AS game_name, p.post_type, p.title, p.body,
                        p.guide_category, p.sub_category, p.external_video_url, p.is_pinned, p.status, p.created_at,
                        COALESCE(NULLIF(u.display_name, ''), u.user_name) AS author_name,
                        (SELECT COUNT(*) FROM community_post_comments cc WHERE cc.post_id = p.post_id) AS comment_count
                 FROM community_posts p
                 JOIN games g ON g.game_id = p.game_id
                 JOIN users u ON u.account_id = p.account_id
                 ORDER BY p.created_at DESC, p.post_id DESC"
            )->fetchAll();
            $postComments = $db->query(
                "SELECT c.comment_id, c.post_id, c.content, c.status, c.created_at,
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
                    'type' => $row['post_type'],
                    'title' => $row['title'],
                    'excerpt' => mb_substr(trim(preg_replace('/\s+/', ' ', (string) $row['body']) ?? ''), 0, 160),
                    'body' => (string) $row['body'],
                    'guideCategory' => (string) ($row['guide_category'] ?? ''),
                    'subCategory' => (string) ($row['sub_category'] ?? ''),
                    'video' => (string) ($row['external_video_url'] ?? ''),
                    'category' => (string) ($row['guide_category'] ?: $row['sub_category'] ?: ''),
                    'pinned' => (bool) $row['is_pinned'],
                    'status' => $row['status'],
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
                    'status' => $row['status'],
                ];
            }, $postComments);

            $this->json([
                'ok' => true,
                'articles' => $mappedArticles,
                'comments' => $mappedComments,
                'posts' => $mappedPosts,
                'postComments' => $mappedPostComments,
                'categories' => $categories,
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

    public function save(): void
    {
        $this->requireAdmin();
        try {
            $db = $this->db();
            $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT) ?: 0;
            $gameId = filter_var($_POST['game_id'] ?? '', FILTER_VALIDATE_INT);
            $categoryName = trim((string) ($_POST['category'] ?? ''));
            $title = trim((string) ($_POST['title'] ?? ''));
            $slug = trim((string) ($_POST['slug'] ?? ''));
            $excerpt = trim((string) ($_POST['excerpt'] ?? ''));
            $content = $this->cleanArticleHtml((string) ($_POST['content'] ?? ''));
            $plainContent = trim(preg_replace('/\s+/', ' ', strip_tags($content)) ?? '');
            $status = (string) ($_POST['status'] ?? 'draft');
            $date = trim((string) ($_POST['published_at'] ?? ''));
            $metaTitle = trim((string) ($_POST['meta_title'] ?? ''));
            $metaDescription = trim((string) ($_POST['meta_description'] ?? ''));
            $keywords = trim((string) ($_POST['keywords'] ?? ''));

            if (!$gameId || !$db->query("SELECT game_id FROM games WHERE game_id = " . (int) $gameId . " AND is_active = 1")->fetchColumn()) {
                $this->json(['ok' => false, 'message' => 'Vui lòng chọn một game đang hoạt động.'], 422);
            }
            $category = $db->prepare('SELECT category_id FROM news_categories WHERE name = ? LIMIT 1');
            $category->execute([$categoryName]);
            $categoryId = $category->fetchColumn();
            if (!$categoryId) $this->json(['ok' => false, 'message' => 'Danh mục không hợp lệ.'], 422);
            if (mb_strlen($title) < 5 || mb_strlen($title) > 150) $this->json(['ok' => false, 'message' => 'Tiêu đề phải từ 5 đến 150 ký tự.'], 422);
            if (!preg_match('/^[a-z0-9]+(?:-[a-z0-9]+)*$/', $slug) || mb_strlen($slug) > 120) $this->json(['ok' => false, 'message' => 'Slug không hợp lệ.'], 422);
            if (mb_strlen($excerpt) < 10 || mb_strlen($excerpt) > 300) $this->json(['ok' => false, 'message' => 'Tóm tắt phải từ 10 đến 300 ký tự.'], 422);
            if (mb_strlen($plainContent) < 30) $this->json(['ok' => false, 'message' => 'Nội dung phải có ít nhất 30 ký tự.'], 422);
            if (!in_array($status, ['draft', 'published', 'archived'], true)) $status = 'draft';
            if ($date !== '' && !preg_match('/^\d{4}-\d{2}-\d{2}$/', $date)) $this->json(['ok' => false, 'message' => 'Ngày đăng không hợp lệ.'], 422);
            if (mb_strlen($metaTitle) > 70 || mb_strlen($metaDescription) > 160 || mb_strlen($keywords) > 500) {
                $this->json(['ok' => false, 'message' => 'Một trong các trường SEO vượt quá giới hạn cho phép.'], 422);
            }

            $thumbnailUrl = null;
            if ($id > 0) {
                $old = $db->prepare('SELECT thumbnail_url FROM product_news WHERE article_id = ?');
                $old->execute([$id]);
                $oldUrl = $old->fetchColumn();
                if ($oldUrl === false) $this->json(['ok' => false, 'message' => 'Không tìm thấy bài viết cần sửa.'], 404);
                $thumbnailUrl = $oldUrl ?: null;
            }

            if (!empty($_POST['remove_thumbnail'])) $thumbnailUrl = null;
            if (isset($_FILES['thumbnail']) && $_FILES['thumbnail']['error'] !== UPLOAD_ERR_NO_FILE) {
                $file = $_FILES['thumbnail'];
                if ($file['error'] !== UPLOAD_ERR_OK || $file['size'] > 2 * 1024 * 1024) {
                    $this->json(['ok' => false, 'message' => 'Ảnh tải lên không hợp lệ hoặc vượt quá 2 MB.'], 422);
                }
                $finfo = new finfo(FILEINFO_MIME_TYPE);
                $mime = $finfo->file($file['tmp_name']);
                $extensions = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp', 'image/gif' => 'gif'];
                if (!isset($extensions[$mime])) $this->json(['ok' => false, 'message' => 'Chỉ chấp nhận ảnh JPG, PNG, WebP hoặc GIF.'], 422);
                $uploadDir = BASE_PATH . '/public/uploads/news';
                if (!is_dir($uploadDir) && !mkdir($uploadDir, 0775, true) && !is_dir($uploadDir)) {
                    throw new RuntimeException('Cannot create news upload directory.');
                }
                $filename = 'news_' . bin2hex(random_bytes(12)) . '.' . $extensions[$mime];
                if (!move_uploaded_file($file['tmp_name'], $uploadDir . '/' . $filename)) {
                    throw new RuntimeException('Cannot save uploaded thumbnail.');
                }
                $thumbnailUrl = '/public/uploads/news/' . $filename;
            }

            $publishedAt = $date !== '' ? $date . ' 12:00:00' : null;
            $authorId = $this->authorId();
            $previousThumbnail = isset($oldUrl) && $oldUrl ? (string) $oldUrl : null;
            if ($id > 0) {
                $statement = $db->prepare(
                    'UPDATE product_news SET game_id=?, category_id=?, title=?, slug=?, excerpt=?, content=?,
                     status=?, thumbnail_url=?, published_at=?, meta_title=?, meta_description=?, keywords=?
                     WHERE article_id=?'
                );
                $statement->execute([$gameId, $categoryId, $title, $slug, $excerpt, $content, $status,
                    $thumbnailUrl, $publishedAt, $metaTitle ?: null, $metaDescription ?: null, $keywords ?: null, $id]);
                if ($previousThumbnail !== null && $previousThumbnail !== $thumbnailUrl) {
                    $this->deleteThumbnailFile($previousThumbnail);
                }
            } else {
                $statement = $db->prepare(
                    'INSERT INTO product_news
                     (game_id, category_id, author_id, title, slug, excerpt, content, status, thumbnail_url,
                      published_at, meta_title, meta_description, keywords)
                     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
                );
                $statement->execute([$gameId, $categoryId, $authorId, $title, $slug, $excerpt, $content, $status,
                    $thumbnailUrl, $publishedAt, $metaTitle ?: null, $metaDescription ?: null, $keywords ?: null]);
                $id = (int) $db->lastInsertId();
            }
            $this->json(['ok' => true, 'message' => 'Đã lưu bài viết.', 'id' => $id]);
        } catch (PDOException $error) {
            error_log('News article save error: ' . $error->getMessage());
            $message = $error->getCode() === '23000'
                ? 'Slug đã được sử dụng hoặc dữ liệu liên kết không hợp lệ.'
                : 'Không thể lưu bài viết vào database.';
            $this->json(['ok' => false, 'message' => $message], 422);
        } catch (Throwable $error) {
            error_log('News article save error: ' . $error->getMessage());
            $this->json(['ok' => false, 'message' => 'Có lỗi khi lưu bài viết. Kiểm tra PHP error log để biết thêm chi tiết.'], 500);
        }
    }

    public function delete(): void
    {
        $this->requireAdmin();
        $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT);
        if (!$id || $id < 1) $this->json(['ok' => false, 'message' => 'ID bài viết không hợp lệ.'], 422);
        $db = $this->db();
        $find = $db->prepare('SELECT thumbnail_url FROM product_news WHERE article_id = ?');
        $find->execute([$id]);
        $thumbnail = $find->fetchColumn();
        $statement = $db->prepare('DELETE FROM product_news WHERE article_id = ?');
        $statement->execute([$id]);
        if ($thumbnail) {
            $this->deleteThumbnailFile((string) $thumbnail);
        }
        $this->json(['ok' => true, 'message' => 'Đã xóa bài viết và các bình luận liên quan.']);
    }

    public function moderateComment(): void
    {
        $this->requireAdmin();
        $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT);
        $action = (string) ($_POST['action'] ?? '');
        if (!$id || $id < 1) $this->json(['ok' => false, 'message' => 'ID bình luận không hợp lệ.'], 422);
        $db = $this->db();
        if ($action === 'delete') {
            $statement = $db->prepare('DELETE FROM product_news_comments WHERE comment_id = ?');
            $statement->execute([$id]);
        } elseif (in_array($action, ['pending', 'approved', 'hidden', 'removed'], true)) {
            $moderatorId = $this->authorId();
            $statement = $db->prepare(
                'UPDATE product_news_comments SET status=?, moderated_by=?, moderated_at=NOW() WHERE comment_id=?'
            );
            $statement->execute([$action, $moderatorId, $id]);
        } else {
            $this->json(['ok' => false, 'message' => 'Thao tác bình luận không hợp lệ.'], 422);
        }
        $this->json(['ok' => true, 'message' => 'Đã cập nhật bình luận.']);
    }

    /**
     * Public endpoint: a signed-in visitor comments on a published article.
     * The comment is stored as `pending` and shows up after an admin approves it
     * in /admin/news (Bình luận tab).
     */
    public function comment(): void
    {
        if (!csrf_check()) {
            $this->json(['ok' => false, 'message' => 'Phiên làm việc đã hết hạn, hãy tải lại trang.'], 419);
        }

        $sessionUser = $_SESSION['user'] ?? null;
        $username = is_array($sessionUser) ? trim((string) ($sessionUser['username'] ?? $sessionUser['name'] ?? '')) : '';
        if ($username === '') {
            $this->json(['ok' => false, 'message' => 'Chỉ thành viên đã đăng nhập mới có thể bình luận.'], 401);
        }

        $articleId = filter_var($_POST['article_id'] ?? '', FILTER_VALIDATE_INT);
        $content = trim((string) ($_POST['content'] ?? ''));
        $length = mb_strlen($content);
        if (!$articleId || $articleId < 1) {
            $this->json(['ok' => false, 'message' => 'Bài viết không hợp lệ.'], 422);
        }
        if ($length < 3 || $length > 500) {
            $this->json(['ok' => false, 'message' => 'Bình luận phải từ 3 đến 500 ký tự.'], 422);
        }

        $now = time();
        if ($now - (int) ($_SESSION['news_last_comment'] ?? 0) < 10) {
            $this->json(['ok' => false, 'message' => 'Bạn bình luận quá nhanh, vui lòng đợi vài giây.'], 429);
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
                $this->json(['ok' => false, 'message' => 'Không tìm thấy bài viết.'], 404);
            }

            // Link to the member row when the username exists in MariaDB, otherwise keep a guest name.
            $find = $db->prepare("SELECT account_id FROM users WHERE user_name = ? AND status = 'active' LIMIT 1");
            $find->execute([$username]);
            $accountId = $find->fetchColumn();

            $insert = $db->prepare(
                "INSERT INTO product_news_comments (article_id, account_id, guest_name, content, status)
                 VALUES (?, ?, ?, ?, 'pending')"
            );
            $insert->execute([
                $articleId,
                $accountId ? (int) $accountId : null,
                $accountId ? null : mb_substr($username, 0, 80),
                $content,
            ]);
            $_SESSION['news_last_comment'] = $now;
            $this->json(['ok' => true, 'message' => 'Bình luận đã được gửi và sẽ hiển thị sau khi quản trị viên duyệt.']);
        } catch (PDOException $error) {
            error_log('News comment error: ' . $error->getMessage());
            $this->json(['ok' => false, 'message' => 'Không thể lưu bình luận vào database.'], 500);
        }
    }

    /* ------------------------------------------------------------------
     * Community hub: member posts and comments (community_posts tables)
     * ------------------------------------------------------------------ */

    /**
     * account_id (MariaDB) of the signed-in visitor, or 0 for a guest.
     * Logins still live in the older SQLite store, so a member that does not exist in
     * MariaDB yet gets a minimal, non-loginable `users` row the first time they post.
     */
    private function memberAccountId(PDO $db): int
    {
        $name = mb_substr(hubSessionUserName(), 0, 50);
        if ($name === '') {
            return 0;
        }
        $find = $db->prepare("SELECT account_id, status FROM users WHERE user_name = ? LIMIT 1");
        $find->execute([$name]);
        $row = $find->fetch();
        if ($row) {
            return $row['status'] === 'active' ? (int) $row['account_id'] : 0;
        }
        $roleId = $db->query("SELECT role_id FROM roles WHERE role_key = 'user' LIMIT 1")->fetchColumn();
        if (!$roleId) {
            $db->exec("INSERT INTO roles (role_key, role_name) VALUES ('user', 'Member')");
            $roleId = $db->lastInsertId();
        }
        $insert = $db->prepare(
            "INSERT INTO users (role_id, user_name, email, password_hash, display_name, status)
             VALUES (?, ?, ?, ?, ?, 'active')"
        );
        $insert->execute([
            (int) $roleId,
            $name,
            'member-' . bin2hex(random_bytes(6)) . '@members.localhost.invalid',
            password_hash(bin2hex(random_bytes(32)), PASSWORD_DEFAULT),
            $name,
        ]);
        return (int) $db->lastInsertId();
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

    /** Save an optional uploaded image into public/uploads/community and the media table. */
    private function saveCommunityImage(PDO $db, int $accountId): ?int
    {
        if (!isset($_FILES['image']) || $_FILES['image']['error'] === UPLOAD_ERR_NO_FILE) {
            return null;
        }
        $file = $_FILES['image'];
        if ($file['error'] !== UPLOAD_ERR_OK || $file['size'] > 2 * 1024 * 1024) {
            $this->json(['ok' => false, 'message' => 'Image must be PNG, JPG or GIF and at most 2 MB.'], 422);
        }
        $mime = (new finfo(FILEINFO_MIME_TYPE))->file($file['tmp_name']);
        $extensions = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/gif' => 'gif'];
        if (!isset($extensions[$mime])) {
            $this->json(['ok' => false, 'message' => 'Image must be PNG, JPG or GIF and at most 2 MB.'], 422);
        }
        $dir = BASE_PATH . '/public/uploads/community';
        if (!is_dir($dir) && !mkdir($dir, 0775, true) && !is_dir($dir)) {
            throw new RuntimeException('Cannot create community upload directory.');
        }
        $filename = 'post_' . bin2hex(random_bytes(12)) . '.' . $extensions[$mime];
        if (!move_uploaded_file($file['tmp_name'], $dir . '/' . $filename)) {
            throw new RuntimeException('Cannot save uploaded image.');
        }
        $size = @getimagesize($dir . '/' . $filename) ?: [null, null];
        $insert = $db->prepare(
            'INSERT INTO media (uploaded_by, storage_path, original_name, mime_type, file_size, width, height)
             VALUES (?, ?, ?, ?, ?, ?, ?)'
        );
        $insert->execute([
            $accountId,
            '/public/uploads/community/' . $filename,
            mb_substr(basename((string) $file['name']), 0, 255),
            $mime,
            (int) $file['size'],
            $size[0],
            $size[1],
        ]);
        return (int) $db->lastInsertId();
    }

    /**
     * Public endpoint: a signed-in member creates a post in one product's hub.
     * Discussion / Artwork / Screenshot / Video / Guide go to community_posts (published at once,
     * admins can hide them in /admin/news); Review is saved to the reviews table.
     */
    public function createPost(): void
    {
        $accountId = $this->requireMember('news_last_post', 15);
        $gameId = filter_var($_POST['game_id'] ?? '', FILTER_VALIDATE_INT);
        $type = (string) ($_POST['type'] ?? '');
        $title = trim((string) ($_POST['title'] ?? ''));
        $body = trim(str_replace(["\r\n", "\r"], "\n", (string) ($_POST['body'] ?? '')));

        if (!in_array($type, ['Discussion', 'Artwork', 'Screenshot', 'Video', 'Guide', 'Review'], true)) {
            $this->json(['ok' => false, 'message' => 'Choose a valid type.'], 422);
        }
        if (mb_strlen($title) < 5 || mb_strlen($title) > 100) {
            $this->json(['ok' => false, 'message' => 'Title must be 5-100 characters.'], 422);
        }
        if (mb_strlen($body) < 10 || mb_strlen($body) > 1000) {
            $this->json(['ok' => false, 'message' => 'Description must be 10-1000 characters.'], 422);
        }

        try {
            $db = $this->db();
            $check = $db->prepare('SELECT game_id FROM games WHERE game_id = ? AND is_active = 1');
            $check->execute([(int) $gameId]);
            if (!$gameId || !$check->fetchColumn()) {
                $this->json(['ok' => false, 'message' => 'Product not found.'], 404);
            }

            if ($type === 'Review') {
                $hours = filter_var($_POST['hours'] ?? '0', FILTER_VALIDATE_FLOAT);
                if ($hours === false || $hours < 0 || $hours > 99999) {
                    $this->json(['ok' => false, 'message' => 'Hours played must be between 0 and 99999.'], 422);
                }
                $recommended = (($_POST['recommended'] ?? 'yes') === 'yes') ? 1 : 0;
                $text = $title . "\n\n" . $body;
                $statement = $db->prepare(
                    "INSERT INTO reviews (account_id, game_id, rating_score, comment, is_recommended, hours_played, status)
                     VALUES (?, ?, ?, ?, ?, ?, 'published')
                     ON DUPLICATE KEY UPDATE rating_score = VALUES(rating_score), comment = VALUES(comment),
                       is_recommended = VALUES(is_recommended), hours_played = VALUES(hours_played),
                       status = 'published', date_posted = NOW()"
                );
                $statement->execute([$accountId, (int) $gameId, $recommended ? 5 : 1, $text, $recommended, round($hours, 1)]);
                $_SESSION['news_last_post'] = time();
                $this->json(['ok' => true, 'reload' => true, 'message' => 'Review saved.']);
            }

            $guideCategory = null;
            if ($type === 'Guide') {
                $guideCategory = trim((string) ($_POST['category'] ?? ''));
                if (!in_array($guideCategory, self::GUIDE_CATEGORIES, true)) {
                    $this->json(['ok' => false, 'message' => 'Choose a valid category.'], 422);
                }
            }
            $sub = null;
            if ($type === 'Discussion') {
                $sub = trim((string) ($_POST['sub'] ?? 'General Discussions'));
                if (!in_array($sub, self::DISCUSSION_SUBS, true)) {
                    $sub = 'General Discussions';
                }
            }
            $video = null;
            if ($type === 'Video') {
                $video = trim((string) ($_POST['video'] ?? ''));
                if ($video !== '' && (mb_strlen($video) > 500 || !preg_match('#^https?://#i', $video) || !filter_var($video, FILTER_VALIDATE_URL))) {
                    $this->json(['ok' => false, 'message' => 'Video link must be a valid http(s) URL.'], 422);
                }
                $video = $video === '' ? null : $video;
            }

            $mediaId = $type === 'Discussion' || $type === 'Guide' ? null : $this->saveCommunityImage($db, $accountId);
            $insert = $db->prepare(
                "INSERT INTO community_posts (game_id, account_id, post_type, title, body, guide_category, sub_category, media_id, external_video_url, status)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'published')"
            );
            $insert->execute([(int) $gameId, $accountId, $type, $title, $body, $guideCategory, $sub, $mediaId, $video]);
            $postId = (int) $db->lastInsertId();
            $_SESSION['news_last_post'] = time();

            $row = $db->prepare(
                "SELECT p.post_id, p.post_type, p.title, p.body, p.guide_category, p.sub_category, p.external_video_url,
                        p.is_pinned, p.created_at, COALESCE(NULLIF(u.display_name, ''), u.user_name) AS author_name,
                        m.storage_path AS media_path
                 FROM community_posts p JOIN users u ON u.account_id = p.account_id
                 LEFT JOIN media m ON m.media_id = p.media_id WHERE p.post_id = ?"
            );
            $row->execute([$postId]);
            $this->json(['ok' => true, 'message' => 'Post published.', 'post' => hubMapPost($row->fetch(), [])]);
        } catch (Throwable $error) {
            error_log('Community post error: ' . $error->getMessage());
            $this->json(['ok' => false, 'message' => 'Could not save your post to the database.'], 500);
        }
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

    /** Admin: change the status / pin state of, or delete, a community post. */
    public function moderatePost(): void
    {
        $this->requireAdmin();
        $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT);
        $action = (string) ($_POST['action'] ?? '');
        if (!$id || $id < 1) {
            $this->json(['ok' => false, 'message' => 'ID bài đăng không hợp lệ.'], 422);
        }
        $db = $this->db();
        if ($action === 'delete') {
            $db->prepare('DELETE FROM community_posts WHERE post_id = ?')->execute([$id]);
        } elseif ($action === 'pin' || $action === 'unpin') {
            $db->prepare('UPDATE community_posts SET is_pinned = ? WHERE post_id = ?')->execute([$action === 'pin' ? 1 : 0, $id]);
        } elseif (in_array($action, ['published', 'pending', 'hidden', 'removed'], true)) {
            $db->prepare('UPDATE community_posts SET status = ? WHERE post_id = ?')->execute([$action, $id]);
        } else {
            $this->json(['ok' => false, 'message' => 'Thao tác bài đăng không hợp lệ.'], 422);
        }
        $this->json(['ok' => true, 'message' => 'Đã cập nhật bài đăng.']);
    }

    /** Admin: change the status of, or delete, a community comment. */
    public function moderatePostComment(): void
    {
        $this->requireAdmin();
        $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT);
        $action = (string) ($_POST['action'] ?? '');
        if (!$id || $id < 1) {
            $this->json(['ok' => false, 'message' => 'ID bình luận không hợp lệ.'], 422);
        }
        $db = $this->db();
        if ($action === 'delete') {
            $db->prepare('DELETE FROM community_post_comments WHERE comment_id = ?')->execute([$id]);
        } elseif (in_array($action, ['published', 'pending', 'hidden', 'removed'], true)) {
            $db->prepare('UPDATE community_post_comments SET status = ? WHERE comment_id = ?')->execute([$action, $id]);
        } else {
            $this->json(['ok' => false, 'message' => 'Thao tác bình luận không hợp lệ.'], 422);
        }
        $this->json(['ok' => true, 'message' => 'Đã cập nhật bình luận.']);
    }

    /**
     * Admin: create or edit a community post (discussion, screenshot, artwork, video, guide).
     * New posts are written under the admin's own account; edits keep the original author.
     */
    public function savePost(): void
    {
        $this->requireAdmin();
        try {
            $db = $this->db();
            $id = filter_var($_POST['id'] ?? '', FILTER_VALIDATE_INT) ?: 0;
            $gameId = filter_var($_POST['game_id'] ?? '', FILTER_VALIDATE_INT);
            $type = (string) ($_POST['type'] ?? '');
            $title = trim((string) ($_POST['title'] ?? ''));
            $body = trim(str_replace(["\r\n", "\r"], "\n", (string) ($_POST['body'] ?? '')));
            $status = (string) ($_POST['status'] ?? 'published');
            $pinned = !empty($_POST['pinned']) ? 1 : 0;

            $check = $db->prepare('SELECT game_id FROM games WHERE game_id = ? AND is_active = 1');
            $check->execute([(int) $gameId]);
            if (!$gameId || !$check->fetchColumn()) {
                $this->json(['ok' => false, 'message' => 'Vui lòng chọn một game đang hoạt động.'], 422);
            }
            if (!in_array($type, ['Discussion', 'Artwork', 'Screenshot', 'Video', 'Guide'], true)) {
                $this->json(['ok' => false, 'message' => 'Loại bài đăng không hợp lệ.'], 422);
            }
            if (mb_strlen($title) < 5 || mb_strlen($title) > 150) {
                $this->json(['ok' => false, 'message' => 'Tiêu đề phải từ 5 đến 150 ký tự.'], 422);
            }
            if (mb_strlen($body) < 10 || mb_strlen($body) > 10000) {
                $this->json(['ok' => false, 'message' => 'Nội dung phải từ 10 đến 10.000 ký tự.'], 422);
            }
            if (!in_array($status, ['published', 'pending', 'hidden', 'removed'], true)) {
                $this->json(['ok' => false, 'message' => 'Trạng thái bài đăng không hợp lệ.'], 422);
            }

            $guideCategory = null;
            if ($type === 'Guide') {
                $guideCategory = trim((string) ($_POST['category'] ?? ''));
                if (!in_array($guideCategory, self::GUIDE_CATEGORIES, true)) {
                    $this->json(['ok' => false, 'message' => 'Hãy chọn danh mục hướng dẫn hợp lệ.'], 422);
                }
            }
            $sub = null;
            if ($type === 'Discussion') {
                $sub = trim((string) ($_POST['sub'] ?? 'General Discussions'));
                if (!in_array($sub, self::DISCUSSION_SUBS, true)) {
                    $sub = 'General Discussions';
                }
            }
            $video = null;
            if ($type === 'Video') {
                $video = trim((string) ($_POST['video'] ?? ''));
                if ($video !== '' && (mb_strlen($video) > 500 || !preg_match('#^https?://#i', $video) || !filter_var($video, FILTER_VALIDATE_URL))) {
                    $this->json(['ok' => false, 'message' => 'Liên kết video phải là URL http(s) hợp lệ.'], 422);
                }
                $video = $video === '' ? null : $video;
            }

            if ($id > 0) {
                $exists = $db->prepare('SELECT post_id FROM community_posts WHERE post_id = ?');
                $exists->execute([$id]);
                if (!$exists->fetchColumn()) {
                    $this->json(['ok' => false, 'message' => 'Không tìm thấy bài đăng cần sửa.'], 404);
                }
                $db->prepare(
                    'UPDATE community_posts SET game_id=?, post_type=?, title=?, body=?, guide_category=?,
                     sub_category=?, external_video_url=?, is_pinned=?, status=? WHERE post_id=?'
                )->execute([(int) $gameId, $type, $title, $body, $guideCategory, $sub, $video, $pinned, $status, $id]);
            } else {
                $db->prepare(
                    'INSERT INTO community_posts
                     (game_id, account_id, post_type, title, body, guide_category, sub_category, external_video_url, is_pinned, status)
                     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
                )->execute([(int) $gameId, $this->authorId(), $type, $title, $body, $guideCategory, $sub, $video, $pinned, $status]);
                $id = (int) $db->lastInsertId();
            }
            $this->json(['ok' => true, 'message' => 'Đã lưu bài đăng.', 'id' => $id]);
        } catch (Throwable $error) {
            error_log('News admin post save error: ' . $error->getMessage());
            $this->json(['ok' => false, 'message' => 'Không thể lưu bài đăng vào database.'], 500);
        }
    }

    /**
     * Admin: create or edit one comment, on an editorial article (source=article) or on a
     * community post (source=post). A new comment is written under the admin's account and
     * attached to target_id; editing changes only the text and the status.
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
            $status = (string) ($_POST['status'] ?? 'published');

            if (!in_array($source, ['article', 'post'], true)) {
                $this->json(['ok' => false, 'message' => 'Nguồn bình luận không hợp lệ.'], 422);
            }
            if (mb_strlen($content) < 3 || mb_strlen($content) > 2000) {
                $this->json(['ok' => false, 'message' => 'Bình luận phải từ 3 đến 2000 ký tự.'], 422);
            }

            // The page says "published" for a visible comment; article comments store it as "approved".
            if ($source === 'article') {
                $table = 'product_news_comments';
                $parentTable = 'product_news';
                $parentColumn = 'article_id';
                if ($status === 'published') $status = 'approved';
                $allowed = ['pending', 'approved', 'hidden', 'removed'];
            } else {
                $table = 'community_post_comments';
                $parentTable = 'community_posts';
                $parentColumn = 'post_id';
                if ($status === 'approved') $status = 'published';
                $allowed = ['published', 'pending', 'hidden', 'removed'];
            }
            if (!in_array($status, $allowed, true)) {
                $this->json(['ok' => false, 'message' => 'Trạng thái bình luận không hợp lệ.'], 422);
            }

            if ($id > 0) {
                $exists = $db->prepare("SELECT comment_id FROM {$table} WHERE comment_id = ?");
                $exists->execute([$id]);
                if (!$exists->fetchColumn()) {
                    $this->json(['ok' => false, 'message' => 'Không tìm thấy bình luận cần sửa.'], 404);
                }
                if ($source === 'article') {
                    $db->prepare('UPDATE product_news_comments SET content=?, status=?, moderated_by=?, moderated_at=NOW() WHERE comment_id=?')
                        ->execute([$content, $status, $this->authorId(), $id]);
                } else {
                    $db->prepare('UPDATE community_post_comments SET content=?, status=? WHERE comment_id=?')
                        ->execute([$content, $status, $id]);
                }
            } else {
                if ($targetId < 1) {
                    $this->json(['ok' => false, 'message' => 'Hãy chọn bài viết hoặc bài đăng để bình luận.'], 422);
                }
                $parent = $db->prepare("SELECT {$parentColumn} FROM {$parentTable} WHERE {$parentColumn} = ?");
                $parent->execute([$targetId]);
                if (!$parent->fetchColumn()) {
                    $this->json(['ok' => false, 'message' => 'Không tìm thấy bài viết hoặc bài đăng được chọn.'], 404);
                }
                $adminId = $this->authorId();
                if ($source === 'article') {
                    $db->prepare(
                        'INSERT INTO product_news_comments (article_id, account_id, content, status, moderated_by, moderated_at)
                         VALUES (?, ?, ?, ?, ?, NOW())'
                    )->execute([$targetId, $adminId, $content, $status, $adminId]);
                } else {
                    $db->prepare(
                        'INSERT INTO community_post_comments (post_id, account_id, content, status) VALUES (?, ?, ?, ?)'
                    )->execute([$targetId, $adminId, $content, $status]);
                }
                $id = (int) $db->lastInsertId();
            }
            $this->json(['ok' => true, 'message' => 'Đã lưu bình luận.', 'id' => $id]);
        } catch (Throwable $error) {
            error_log('News admin comment save error: ' . $error->getMessage());
            $this->json(['ok' => false, 'message' => 'Không thể lưu bình luận vào database.'], 500);
        }
    }
}
