<?php

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

if ($argc !== 2 || trim($argv[1]) === '') {
    fwrite(STDERR, "Usage: php scripts/promote-admin.php <existing-username>\n");
    exit(2);
}

require_once dirname(__DIR__) . '/database/game_store_database/database/db_connect.php';

try {
    $database = getAppDatabaseConnection();
    $statement = $database->prepare(
        "UPDATE users u
         JOIN roles r ON r.role_key = 'admin'
         SET u.role_id = r.role_id
         WHERE u.user_name = :username AND u.status = 'active'"
    );
    $statement->execute([':username' => trim($argv[1])]);

    $check = $database->prepare(
        'SELECT r.role_key
         FROM users u
         JOIN roles r ON r.role_id = u.role_id
         WHERE u.user_name = :username AND u.status = \'active\'
         LIMIT 1'
    );
    $check->execute([':username' => trim($argv[1])]);
    $role = $check->fetchColumn();
    if ($role !== 'admin') {
        fwrite(STDERR, "No active account found, or the admin role is missing.\n");
        exit(1);
    }

    fwrite(STDOUT, "Admin access granted to " . trim($argv[1]) . ". Log in again to refresh the session role.\n");
} catch (Throwable $error) {
    error_log('Unable to promote account to admin: ' . $error->getMessage());
    fwrite(STDERR, "Could not update the account. Check the database configuration and logs.\n");
    exit(1);
}
