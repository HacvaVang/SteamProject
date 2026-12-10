<?php
declare(strict_types=1);

require_once BASE_PATH . '/app/Helpers/auth.php';
require_once BASE_PATH . '/app/Helpers/csrf.php';

final class AdminUsersController
{
    private const PAGE_SIZE = 10;
    private const STATUSES = ['active', 'suspended', 'pending', 'deleted'];

    public function index(): array
    {
        if (!isAdminUser()) {
            header('Location: ' . BASE_URL . '/login', true, 302);
            exit;
        }

        $requestData = ($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST' ? $_POST : $_GET;
        $status = $this->queryString($requestData['status'] ?? 'all', 20);
        if ($status !== 'all' && !in_array($status, self::STATUSES, true)) {
            $status = 'all';
        }
        $search = $this->queryString($requestData['q'] ?? '', 100);
        $page = $this->positiveInt($requestData['page'] ?? 1, 1);
        $message = $this->queryString($_GET['msg'] ?? '', 40);

        try {
            $database = getAppDatabaseConnection();
        } catch (PDOException $error) {
            error_log('Unable to connect for Admin user management: ' . $error->getMessage());
            http_response_code(500);
            return $this->emptyViewData($status, $search, $page, 'Không thể kết nối cơ sở dữ liệu.');
        } catch (RuntimeException $error) {
            error_log('Unable to connect for Admin user management: ' . $error->getMessage());
            http_response_code(500);
            return $this->emptyViewData($status, $search, $page, 'Không thể kết nối cơ sở dữ liệu.');
        }

        if (($_SERVER['REQUEST_METHOD'] ?? 'GET') === 'POST') {
            if (!csrf_check()) {
                $this->redirectWithMessage('csrf', $status, $search, $page);
            }

            try {
                $message = $this->handleAction($database);
            } catch (PDOException $error) {
                error_log('Admin user action failed: ' . $error->getMessage());
                $message = 'error';
            } catch (RuntimeException $error) {
                error_log('Admin user action failed: ' . $error->getMessage());
                $message = 'error';
            }
            $this->redirectWithMessage($message, $status, $search, $page);
        }

        $where = [];
        $parameters = [];
        if ($status !== 'all') {
            $where[] = 'u.status = :status';
            $parameters[':status'] = $status;
        }
        if ($search !== '') {
            $pattern = '%' . str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $search) . '%';
            $searchConditions = [
                'u.user_name LIKE :username',
                'u.email LIKE :email',
                'u.display_name LIKE :display_name',
                'u.phone_number LIKE :phone',
            ];
            $parameters[':username'] = $pattern;
            $parameters[':email'] = $pattern;
            $parameters[':display_name'] = $pattern;
            $parameters[':phone'] = $pattern;
            $accountId = filter_var($search, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
            if ($accountId !== false) {
                $searchConditions[] = 'u.account_id = :account_id';
                $parameters[':account_id'] = $accountId;
            }
            $where[] = '(' . implode(' OR ', $searchConditions) . ')';
        }
        $whereSql = $where === [] ? '' : ' WHERE ' . implode(' AND ', $where);

        try {
            $countStatement = $database->prepare('SELECT COUNT(*) FROM users u' . $whereSql);
            $countStatement->execute($parameters);
            $total = (int) $countStatement->fetchColumn();
            $pages = max(1, (int) ceil($total / self::PAGE_SIZE));
            $page = min($page, $pages);

            $listStatement = $database->prepare(
                'SELECT u.account_id, u.user_name, u.email, u.phone_number, u.display_name,
                        u.status, u.created_at, u.last_login_at, r.role_key, r.role_name,
                        m.storage_path AS avatar_url
                 FROM users u
                 JOIN roles r ON r.role_id = u.role_id
                 LEFT JOIN media m ON m.media_id = u.avatar_media_id' . $whereSql . '
                 ORDER BY u.account_id DESC
                 LIMIT :limit OFFSET :offset'
            );
            foreach ($parameters as $name => $value) {
                $listStatement->bindValue($name, $value, is_int($value) ? PDO::PARAM_INT : PDO::PARAM_STR);
            }
            $listStatement->bindValue(':limit', self::PAGE_SIZE, PDO::PARAM_INT);
            $listStatement->bindValue(':offset', ($page - 1) * self::PAGE_SIZE, PDO::PARAM_INT);
            $listStatement->execute();
            $users = $listStatement->fetchAll();

            $counts = ['all' => 0, 'active' => 0, 'suspended' => 0, 'pending' => 0, 'deleted' => 0];
            foreach ($database->query('SELECT status, COUNT(*) AS total FROM users GROUP BY status') as $row) {
                $key = (string) $row['status'];
                if (array_key_exists($key, $counts)) {
                    $counts[$key] = (int) $row['total'];
                    $counts['all'] += (int) $row['total'];
                }
            }
        } catch (PDOException $error) {
            error_log('Unable to load Admin user list: ' . $error->getMessage());
            http_response_code(500);
            return $this->emptyViewData($status, $search, $page, 'Không thể tải danh sách thành viên.');
        }

        return [
            'users' => $users,
            'counts' => $counts,
            'status' => $status,
            'search' => $search,
            'page' => $page,
            'pages' => $pages,
            'total' => $total,
            'message' => $message,
            'error' => '',
        ];
    }

    private function handleAction(PDO $database): string
    {
        $accountId = filter_var(
            $_POST['account_id'] ?? null,
            FILTER_VALIDATE_INT,
            ['options' => ['min_range' => 1]]
        );
        if ($accountId === false) {
            return 'invalid';
        }

        $statement = $database->prepare(
            'SELECT u.status, r.role_key
             FROM users u
             JOIN roles r ON r.role_id = u.role_id
             WHERE u.account_id = :account_id
             LIMIT 1'
        );
        $statement->execute([':account_id' => $accountId]);
        $user = $statement->fetch();
        if (!is_array($user)) {
            return 'not_found';
        }
        if ($user['role_key'] !== 'user') {
            return 'protected';
        }

        $action = $this->queryString($_POST['action'] ?? '', 30);
        if ($action === 'reset_password') {
            if ($user['status'] === 'deleted') {
                return 'invalid_state';
            }
            $password = is_string($_POST['new_password'] ?? null) ? $_POST['new_password'] : '';
            $confirmation = is_string($_POST['confirm_password'] ?? null) ? $_POST['confirm_password'] : '';
            if (strlen($password) < 8 || strlen($password) > 72) {
                return 'password_length';
            }
            if (!hash_equals($password, $confirmation)) {
                return 'password_mismatch';
            }
            $hash = password_hash($password, PASSWORD_DEFAULT);
            if (!is_string($hash)) {
                throw new RuntimeException('Unable to hash an Admin-reset password.');
            }
            $update = $database->prepare(
                'UPDATE users u
                 JOIN roles r ON r.role_id = u.role_id
                 SET u.password_hash = :password_hash
                 WHERE u.account_id = :account_id AND r.role_key = \'user\''
            );
            $update->execute([':password_hash' => $hash, ':account_id' => $accountId]);
            return 'password_reset';
        }

        $transitions = [
            'lock' => ['active', 'suspended', 'locked'],
            'unlock' => ['suspended', 'active', 'unlocked'],
            'delete' => [null, 'deleted', 'deleted'],
            'restore' => ['deleted', 'active', 'restored'],
        ];
        if (!isset($transitions[$action])) {
            return 'invalid';
        }

        [$requiredStatus, $newStatus, $result] = $transitions[$action];
        if ($requiredStatus !== null && $user['status'] !== $requiredStatus) {
            return 'invalid_state';
        }
        if ($action === 'delete' && $user['status'] === 'deleted') {
            return 'invalid_state';
        }

        $update = $database->prepare(
            'UPDATE users u
             JOIN roles r ON r.role_id = u.role_id
             SET u.status = :new_status
             WHERE u.account_id = :account_id
               AND r.role_key = \'user\'
               AND u.status = :current_status'
        );
        $update->execute([
            ':new_status' => $newStatus,
            ':account_id' => $accountId,
            ':current_status' => (string) $user['status'],
        ]);
        return $update->rowCount() === 1 ? $result : 'invalid_state';
    }

    private function emptyViewData(string $status, string $search, int $page, string $error): array
    {
        return [
            'users' => [],
            'counts' => ['all' => 0, 'active' => 0, 'suspended' => 0, 'pending' => 0, 'deleted' => 0],
            'status' => $status,
            'search' => $search,
            'page' => $page,
            'pages' => 1,
            'total' => 0,
            'message' => '',
            'error' => $error,
        ];
    }

    private function queryString(mixed $value, int $maxLength): string
    {
        return is_string($value) ? mb_substr(trim($value), 0, $maxLength) : '';
    }

    private function positiveInt(mixed $value, int $default): int
    {
        $number = filter_var($value, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        return $number === false ? $default : (int) $number;
    }

    private function redirectWithMessage(string $message, string $status, string $search, int $page): never
    {
        $query = ['status' => $status, 'q' => $search, 'page' => $page, 'msg' => $message];
        header('Location: ' . BASE_URL . '/admin/users?' . http_build_query($query), true, 303);
        exit;
    }
}
