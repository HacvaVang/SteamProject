<?php
declare(strict_types=1);

/**
 * Separate MariaDB connection for the editorial news CMS.
 * The rest of this project still contains SQLite-backed features, so the news
 * connection is intentionally isolated instead of changing the global PDO helper.
 */
function getNewsDatabaseConnection(): PDO
{
    static $connection = null;
    if ($connection instanceof PDO) {
        return $connection;
    }

    $host = getenv('NEWS_DB_HOST') ?: getenv('DB_HOST') ?: '127.0.0.1';
    $port = getenv('NEWS_DB_PORT') ?: getenv('DB_PORT') ?: '3306';
    $name = getenv('NEWS_DB_NAME') ?: getenv('DB_NAME') ?: 'game_store';
    $user = getenv('NEWS_DB_USER') ?: getenv('DB_USER') ?: 'root';
    $password = getenv('NEWS_DB_PASSWORD') !== false
        ? (string) getenv('NEWS_DB_PASSWORD')
        : (getenv('DB_PASSWORD') !== false ? (string) getenv('DB_PASSWORD') : '');
    $charset = 'utf8mb4';

    if (!preg_match('/^[a-zA-Z0-9_]+$/', $name)) {
        throw new RuntimeException('Invalid NEWS_DB_NAME configuration.');
    }

    $dsn = "mysql:host={$host};port={$port};dbname={$name};charset={$charset}";
    try {
        $connection = new PDO($dsn, $user, $password, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]);
    } catch (PDOException $exception) {
        error_log('Editorial news database connection failed: ' . $exception->getMessage());
        throw new RuntimeException(
            'Unable to connect the editorial news CMS to game_store. Check NEWS_DB_* settings and PDO MySQL.',
            0,
            $exception
        );
    }

    return $connection;
}
