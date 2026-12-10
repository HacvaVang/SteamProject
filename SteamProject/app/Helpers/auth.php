<?php

require_once dirname(__DIR__, 2) . '/database/db_connect.php';

function currentAuthenticatedUser(): ?array
{
    $sessionUser = $_SESSION['user'] ?? null;
    if (!is_array($sessionUser) || (int) ($sessionUser['_auth_version'] ?? 0) !== 1) {
        return null;
    }

    $accountId = filter_var(
        $sessionUser['account_id'] ?? null,
        FILTER_VALIDATE_INT,
        ['options' => ['min_range' => 1]]
    );
    if ($accountId === false) {
        unset($_SESSION['user']);
        return null;
    }

    $statement = getAppDatabaseConnection()->prepare(
        "SELECT u.account_id, u.user_name, u.email, u.display_name, m.storage_path AS avatar_url, r.role_key
         FROM users u
         JOIN roles r ON r.role_id = u.role_id
         LEFT JOIN media m ON m.media_id = u.avatar_media_id
         WHERE u.account_id = :account_id AND u.status = 'active'
         LIMIT 1"
    );
    $statement->execute([':account_id' => $accountId]);
    $account = $statement->fetch();
    if (!is_array($account)) {
        unset($_SESSION['user']);
        return null;
    }

    return $_SESSION['user'] = [
        '_auth_version' => 1,
        'account_id' => (int) $account['account_id'],
        'username' => (string) $account['user_name'],
        'name' => (string) ($account['display_name'] ?: $account['user_name']),
        'email' => (string) $account['email'],
        'avatar_url' => $account['avatar_url'] === null ? null : (string) $account['avatar_url'],
        'role' => (string) $account['role_key'],
    ];
}

function isAdminUser(mixed $user = null): bool
{
    $candidate = currentAuthenticatedUser();
    if ($candidate === null || (int) ($candidate['_auth_version'] ?? 0) !== 1) {
        return false;
    }
    if ($user !== null && (
        !is_array($user)
        || (int) ($user['account_id'] ?? 0) !== (int) $candidate['account_id']
    )) {
        return false;
    }
    return strtolower((string) ($candidate['role'] ?? '')) === 'admin';
}
