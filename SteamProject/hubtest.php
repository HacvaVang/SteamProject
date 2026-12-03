<?php
define('BASE_PATH', __DIR__);
if (session_status() === PHP_SESSION_NONE) { session_start(); }
require BASE_PATH . '/app/Helpers/news_hub.php';

echo "PHP: " . PHP_BINARY . "\n";
echo "pdo_mysql: " . (extension_loaded('pdo_mysql') ? 'yes' : 'NO') . "\n";
foreach (['DB_HOST','DB_PORT','DB_NAME','DB_USER','DB_PASSWORD','NEWS_DB_HOST','NEWS_DB_PORT','NEWS_DB_NAME','NEWS_DB_USER','NEWS_DB_PASSWORD'] as $k) {
    echo "$k = " . var_export(getenv($k), true) . "\n";
}
try {
    $games = getHubProducts();
    echo "OK, active games: " . count($games) . "\n";
} catch (Throwable $e) {
    echo "FAILED: " . $e->getMessage() . "\n";
    if ($e->getPrevious()) { echo "CAUSE: " . $e->getPrevious()->getMessage() . "\n"; }
}