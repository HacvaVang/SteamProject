<?php

require_once dirname(__DIR__, 2) . '/database/game_store_database/database/db_connect.php';

class User
{
    private PDO $database;

    public function __construct(?PDO $database = null)
    {
        $this->database = $database ?? getAppDatabaseConnection();
    }

    public function create(array $data): int
    {
        $roleStatement = $this->database->prepare("SELECT role_id FROM roles WHERE role_key = 'user' LIMIT 1");
        $roleStatement->execute();
        $roleId = $roleStatement->fetchColumn();
        if ($roleId === false) {
            throw new RuntimeException('The regular-user role is missing from the database.');
        }

        $statement = $this->database->prepare(
            'INSERT INTO users
                (role_id, user_name, email, phone_number, password_hash, display_name, status)
             VALUES
                (:role_id, :user_name, :email, :phone_number, :password_hash, :display_name, \'active\')'
        );
        $statement->execute([
            ':role_id' => (int) $roleId,
            ':user_name' => (string) $data['username'],
            ':email' => (string) $data['email'],
            ':phone_number' => (string) $data['phone_number'],
            ':password_hash' => (string) $data['password_hash'],
            ':display_name' => (string) $data['display_name'],
        ]);
        return (int) $this->database->lastInsertId();
    }

    public function findById(int $id): ?array
    {
        $statement = $this->database->prepare(
            'SELECT u.account_id, u.user_name, u.email, u.phone_number, u.password_hash,
                    u.display_name, u.status, r.role_key
             FROM users u
             JOIN roles r ON r.role_id = u.role_id
             WHERE u.account_id = :account_id
             LIMIT 1'
        );
        $statement->execute([':account_id' => $id]);
        $user = $statement->fetch();
        return is_array($user) ? $user : null;
    }

    public function findByUsername(string $username): ?array
    {
        return $this->findByIdentity($username);
    }

    public function findByEmail(string $email): ?array
    {
        $statement = $this->database->prepare(
            'SELECT account_id FROM users WHERE email = :email LIMIT 1'
        );
        $statement->execute([':email' => $email]);
        $id = $statement->fetchColumn();
        return $id === false ? null : $this->findById((int) $id);
    }

    public function findByIdentity(string $identity): ?array
    {
        $statement = $this->database->prepare(
            'SELECT u.account_id, u.user_name, u.email, u.phone_number, u.password_hash,
                    u.display_name, u.status, r.role_key
             FROM users u
             JOIN roles r ON r.role_id = u.role_id
             WHERE u.user_name = :username OR u.email = :email
             LIMIT 1'
        );
        $statement->execute([':username' => $identity, ':email' => $identity]);
        $user = $statement->fetch();
        return is_array($user) ? $user : null;
    }

    public function existsByUsername(string $username): bool
    {
        return $this->exists('user_name', $username);
    }

    public function existsByEmail(string $email): bool
    {
        return $this->exists('email', $email);
    }

    public function recordLogin(int $id): void
    {
        $statement = $this->database->prepare(
            'UPDATE users SET last_login_at = CURRENT_TIMESTAMP
             WHERE account_id = :account_id'
        );
        $statement->execute([':account_id' => $id]);
    }

    public function updateProfile(int $id, array $data): void
    {
        $statement = $this->database->prepare(
            'UPDATE users
             SET user_name = :user_name,
                 email = :email,
                 phone_number = :phone_number,
                 display_name = :display_name,
                 password_hash = :password_hash
             WHERE account_id = :account_id'
        );
        $statement->execute([
            ':user_name' => (string) $data['username'],
            ':email' => (string) $data['email'],
            ':phone_number' => (string) $data['phone_number'],
            ':display_name' => (string) $data['display_name'],
            ':password_hash' => (string) $data['password_hash'],
            ':account_id' => $id,
        ]);
    }

    private function exists(string $column, string $value): bool
    {
        if (!in_array($column, ['user_name', 'email'], true)) {
            throw new InvalidArgumentException('Unsupported account lookup field.');
        }

        $statement = $this->database->prepare(
            "SELECT 1 FROM users WHERE {$column} = :value LIMIT 1"
        );
        $statement->execute([':value' => $value]);
        return $statement->fetchColumn() !== false;
    }
}
