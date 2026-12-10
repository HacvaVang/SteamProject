<?php
/**
 * Data for the per-product news / community hub (/news?game=<game_id>).
 *
 * Everything here is read from the MariaDB `game_store` database (XAMPP):
 *   - games, game_tags, reviews      -> the product's banner, rating, member reviews
 *   - news + game_news               -> store announcements / promotions
 *   - product_news                   -> editorial articles written in /admin/news
 *   - product_news_comments          -> approved reader comments on those articles
 *   - community_posts                -> community posts (all shown as "Community")
 *   - community_post_comments        -> published comments on those posts
 *
 * The page is rendered for ONE product at a time. The result is handed to
 * news.js as window.HUB.
 */
require_once __DIR__ . '/imgrel.php';
require_once __DIR__ . '/csrf.php';
require_once __DIR__ . '/auth.php';
require_once dirname(__DIR__, 2) . '/database/db_connect.php';

function hubDb(): PDO
{
    return getAppDatabaseConnection();
}

/** "2026-11-23 23:02:07" -> "2026-11-23"; anything else -> ''. */
function hubDateOnly($value): string
{
    $value = trim((string) $value);
    return preg_match('/^\d{4}-\d{2}-\d{2}/', $value) === 1 ? substr($value, 0, 10) : '';
}

function hubFormatPrice(int $amount): string
{
    return $amount <= 0 ? 'Free' : number_format($amount, 0, ',', '.') . ' đ';
}

/** Public, JSON-safe summary of a product as used by the hub. */
function hubGameSummary(array $product): array
{
    $id = (string) ($product['game_id'] ?? '');
    $basePrice = (int) ($product['base_price'] ?? 0);
    $finalPrice = (int) ($product['final_price'] ?? 0);
    $rating = $product['avg_rating'] ?? null;

    return [
        'id'          => $id,
        'name'        => (string) ($product['name'] ?? ''),
        'description' => trim((string) ($product['description'] ?? '')),
        'price'       => hubFormatPrice($finalPrice),
        'basePrice'   => $basePrice > $finalPrice ? hubFormatPrice($basePrice) : '',
        'tags'        => array_values($product['tags'] ?? []),
        'rating'      => $rating === null ? null : round((float) $rating, 1),
        'reviewCount' => (int) ($product['review_count'] ?? 0),
        'image'       => resolveProductImage((string) ($product['image_url'] ?? ''), $id),
        'storeUrl'    => '/product?id=' . rawurlencode($id),
    ];
}

/** One active product with its tags and review summary, or null if there is no such product. */
function getHubGame(int $gameId): ?array
{
    $db = hubDb();
    $statement = $db->prepare(
        "SELECT g.game_id, g.name, g.description, g.image_url, g.base_price, g.final_price,
                (SELECT AVG(r.rating_score) FROM reviews r
                  WHERE r.game_id = g.game_id AND r.status = 'published') AS avg_rating,
                (SELECT COUNT(*) FROM reviews r
                  WHERE r.game_id = g.game_id AND r.status = 'published') AS review_count
         FROM games g
         WHERE g.game_id = ? AND g.is_active = 1"
    );
    $statement->execute([$gameId]);
    $row = $statement->fetch();
    if (!$row) {
        return null;
    }
    $tags = $db->prepare('SELECT tag FROM game_tags WHERE game_id = ? ORDER BY tag');
    $tags->execute([$gameId]);
    $row['tags'] = $tags->fetchAll(PDO::FETCH_COLUMN);
    return $row;
}

/** Store announcements linked to one product through game_news, newest first. */
function getHubNews(string $gameId): array
{
    $statement = hubDb()->prepare(
        'SELECT n.news_id, n.name, n.duration, n.date_start, n.date_end, gn.pct_discounted
         FROM game_news gn
         JOIN news n ON n.news_id = gn.news_id
         WHERE gn.game_id = :game_id
         ORDER BY n.date_start DESC, n.news_id DESC'
    );
    $statement->execute([':game_id' => (int) $gameId]);

    $rows = [];
    foreach ($statement->fetchAll() as $row) {
        $rows[] = [
            'id'       => 'n' . (int) $row['news_id'],
            'title'    => (string) $row['name'],
            'date'     => hubDateOnly($row['date_start']) ?: gmdate('Y-m-d'),
            'dateEnd'  => hubDateOnly($row['date_end']),
            'duration' => $row['duration'] === null ? null : (int) $row['duration'],
            'discount' => (float) ($row['pct_discounted'] ?? 0),
        ];
    }
    return $rows;
}

/**
 * Published editorial articles for one product (written in /admin/news),
 * each with its approved comments.
 */
function getHubArticles(string $gameId): array
{
    $db = hubDb();
    $statement = $db->prepare(
        "SELECT a.article_id, a.title, a.excerpt, a.content,
                a.published_at, a.created_at,
                COALESCE(NULLIF(u.display_name, ''), u.user_name) AS author_name
         FROM product_news a
         JOIN users u ON u.account_id = a.author_id
         WHERE a.game_id = :game_id
           AND a.status = 'published'
           AND (a.published_at IS NULL OR a.published_at <= NOW())
         ORDER BY COALESCE(a.published_at, a.created_at) DESC, a.article_id DESC"
    );
    $statement->execute([':game_id' => (int) $gameId]);
    $articles = $statement->fetchAll();
    if ($articles === []) {
        return [];
    }

    $ids = array_map(static fn(array $row): int => (int) $row['article_id'], $articles);
    $placeholders = implode(',', array_fill(0, count($ids), '?'));
    $commentStatement = $db->prepare(
        "SELECT cm.comment_id, cm.article_id, cm.content, cm.created_at,
                COALESCE(u.user_name, cm.guest_name, 'Guest') AS display_user
         FROM product_news_comments cm
         LEFT JOIN users u ON u.account_id = cm.account_id
         WHERE cm.article_id IN ($placeholders) AND cm.status = 'approved'
         ORDER BY cm.created_at ASC, cm.comment_id ASC"
    );
    $commentStatement->execute($ids);
    $comments = [];
    foreach ($commentStatement->fetchAll() as $row) {
        $comments[(int) $row['article_id']][] = [
            'user' => (string) $row['display_user'],
            'date' => hubDateOnly($row['created_at']) ?: gmdate('Y-m-d'),
            'text' => (string) $row['content'],
        ];
    }

    $result = [];
    foreach ($articles as $row) {
        $articleId = (int) $row['article_id'];
        $result[] = [
            'id'        => 'a' . $articleId,
            'articleId' => $articleId,
            'title'     => (string) $row['title'],
            'excerpt'   => (string) $row['excerpt'],
            'html'      => (string) $row['content'],
            'author'    => (string) $row['author_name'],
            'date'      => hubDateOnly($row['published_at']) ?: hubDateOnly($row['created_at']) ?: gmdate('Y-m-d'),
            'comments'  => $comments[$articleId] ?? [],
        ];
    }
    return $result;
}

/** Member reviews written for one product, newest first. */
function getHubReviews(string $gameId): array
{
    $statement = hubDb()->prepare(
        "SELECT r.review_id, r.comment, r.rating_score, r.is_recommended, r.date_posted, u.user_name
         FROM reviews r
         JOIN users u ON u.account_id = r.account_id
         WHERE r.game_id = :game_id AND r.status = 'published'
         ORDER BY r.date_posted DESC, r.review_id DESC"
    );
    $statement->execute([':game_id' => (int) $gameId]);

    $rows = [];
    foreach ($statement->fetchAll() as $row) {
        $rows[] = [
            'id'     => 'r' . (int) $row['review_id'],
            'author' => (string) $row['user_name'],
            'text'   => trim((string) ($row['comment'] ?? '')),
            'date'   => hubDateOnly($row['date_posted']) ?: gmdate('Y-m-d'),
            'recommended' => $row['is_recommended'] === null ? ((int) $row['rating_score'] >= 3) : (bool) $row['is_recommended'],
        ];
    }
    return $rows;
}

/** One community post row (plus its already-mapped comments) in the shape news.js expects. */
function hubMapPost(array $row, array $comments = []): array
{
    $created = hubDateOnly($row['created_at']) ?: gmdate('Y-m-d');
    $last = $comments !== [] ? $comments[count($comments) - 1] : null;
    return [
        'id'      => 'p' . (int) $row['post_id'],
        'postId'  => (int) $row['post_id'],
        'title'   => (string) $row['title'],
        'body'    => (string) $row['body'],
        'author'  => (string) $row['author_name'],
        'date'    => $created,
        'lastDate' => $last ? $last['date'] : $created,
        'comments' => $comments,
    ];
}

/**
 * Published community posts for one
 * product, each with its published comments. Hidden / removed / pending rows are never sent.
 */
function getHubPosts(string $gameId): array
{
    $db = hubDb();
    $statement = $db->prepare(
        "SELECT p.post_id, p.title, p.body, p.created_at,
                COALESCE(NULLIF(u.display_name, ''), u.user_name) AS author_name
         FROM community_posts p
         JOIN users u ON u.account_id = p.account_id
         WHERE p.game_id = :game_id AND p.status = 'published'
         ORDER BY p.created_at DESC, p.post_id DESC"
    );
    $statement->execute([':game_id' => (int) $gameId]);
    $posts = $statement->fetchAll();
    if ($posts === []) {
        return [];
    }

    $ids = array_map(static fn(array $row): int => (int) $row['post_id'], $posts);
    $placeholders = implode(',', array_fill(0, count($ids), '?'));
    $commentStatement = $db->prepare(
        "SELECT c.comment_id, c.post_id, c.content, c.created_at,
                COALESCE(NULLIF(u.display_name, ''), u.user_name) AS display_user
         FROM community_post_comments c
         JOIN users u ON u.account_id = c.account_id
         WHERE c.post_id IN ($placeholders) AND c.status = 'published'
         ORDER BY c.created_at ASC, c.comment_id ASC"
    );
    $commentStatement->execute($ids);
    $comments = [];
    foreach ($commentStatement->fetchAll() as $row) {
        $comments[(int) $row['post_id']][] = hubMapComment($row);
    }

    $result = [];
    foreach ($posts as $row) {
        $result[] = hubMapPost($row, $comments[(int) $row['post_id']] ?? []);
    }
    return $result;
}

/** One community comment row in the shape news.js expects. */
function hubMapComment(array $row): array
{
    return [
        'id'   => (int) $row['comment_id'],
        'user' => (string) $row['display_user'],
        'date' => hubDateOnly($row['created_at']) ?: gmdate('Y-m-d'),
        'text' => (string) $row['content'],
    ];
}

/** Display name of the signed-in visitor, or '' for a guest. */
function hubSessionUserName(): string
{
    $user = currentAuthenticatedUser();
    if (!is_array($user)) {
        return '';
    }
    return trim((string) ($user['username'] ?? $user['name'] ?? ''));
}

/**
 * Everything news.js needs for one product (?game=<id>). `game` is null when no valid id
 * was given (the view then redirects to /products). `error` is set when the database could not be read.
 */
function buildNewsHubPayload(): array
{
    $payload = [
        'game'      => null,
        'news'      => [],
        'articles'  => [],
        'reviews'   => [],
        'posts'     => [],
        'today'     => gmdate('Y-m-d'),
        'csrf'      => csrf_token(),
        'viewer'    => hubSessionUserName(),
        'error'     => '',
    ];

    try {
        $requested = trim((string) ($_GET['game'] ?? ''));
        $game = $requested !== '' && ctype_digit($requested) && strlen($requested) <= 9
            ? getHubGame((int) $requested) : null;
        if ($game) {
            $id = (string) $game['game_id'];
            $payload['game'] = hubGameSummary($game);
            $payload['news'] = getHubNews($id);
            $payload['articles'] = getHubArticles($id);
            $payload['reviews'] = getHubReviews($id);
            $payload['posts'] = getHubPosts($id);
        }
    } catch (Throwable $error) {
        error_log('News hub could not load: ' . $error->getMessage());
        $payload['error'] = 'Không thể tải dữ liệu tin tức từ database. Hãy bật MySQL trong XAMPP và import game_store.';
    }

    return $payload;
}

/** JSON that is safe to print inside a <script> block. */
function hubJson(array $payload): string
{
    $json = json_encode(
        $payload,
        JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT
        | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PARTIAL_OUTPUT_ON_ERROR
    );
    return $json === false ? '{}' : $json;
}
