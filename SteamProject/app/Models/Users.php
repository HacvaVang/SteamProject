<?php

require_once dirname(__DIR__, 2) . '/database/db_connect.php';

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
                    u.display_name, u.avatar_media_id, m.storage_path AS avatar_url,
                    u.status, r.role_key
             FROM users u
             JOIN roles r ON r.role_id = u.role_id
             LEFT JOIN media m ON m.media_id = u.avatar_media_id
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

    public function updateAvatar(int $id, array $media): ?string
    {
        if ($id < 1) {
            throw new InvalidArgumentException('Mã tài khoản không hợp lệ.');
        }

        $this->database->beginTransaction();
        try {
            $currentStatement = $this->database->prepare(
                'SELECT u.avatar_media_id, m.uploaded_by, m.storage_path
                 FROM users u
                 LEFT JOIN media m ON m.media_id = u.avatar_media_id
                 WHERE u.account_id = :account_id
                 FOR UPDATE'
            );
            $currentStatement->execute([':account_id' => $id]);
            $current = $currentStatement->fetch();
            if (!is_array($current)) {
                throw new RuntimeException('Không tìm thấy tài khoản để cập nhật ảnh đại diện.');
            }

            $mediaId = $current['avatar_media_id'] === null
                ? null
                : (int) $current['avatar_media_id'];
            $oldPath = null;
            if ($mediaId !== null && (int) ($current['uploaded_by'] ?? 0) === $id) {
                $oldPath = (string) ($current['storage_path'] ?? '');
                $saveMedia = $this->database->prepare(
                    'UPDATE media
                     SET storage_path = :storage_path,
                         original_name = :original_name,
                         mime_type = :mime_type,
                         file_size = :file_size,
                         width = :width,
                         height = :height,
                         alt_text = :alt_text
                     WHERE media_id = :media_id'
                );
                $saveMedia->execute([
                    ':storage_path' => (string) $media['storage_path'],
                    ':original_name' => (string) $media['original_name'],
                    ':mime_type' => (string) $media['mime_type'],
                    ':file_size' => (int) $media['file_size'],
                    ':width' => (int) $media['width'],
                    ':height' => (int) $media['height'],
                    ':alt_text' => (string) $media['alt_text'],
                    ':media_id' => $mediaId,
                ]);
            } else {
                $saveMedia = $this->database->prepare(
                    'INSERT INTO media
                        (uploaded_by, storage_disk, storage_path, original_name, mime_type,
                         file_size, width, height, alt_text)
                     VALUES
                        (:uploaded_by, \'local\', :storage_path, :original_name, :mime_type,
                         :file_size, :width, :height, :alt_text)'
                );
                $saveMedia->execute([
                    ':uploaded_by' => $id,
                    ':storage_path' => (string) $media['storage_path'],
                    ':original_name' => (string) $media['original_name'],
                    ':mime_type' => (string) $media['mime_type'],
                    ':file_size' => (int) $media['file_size'],
                    ':width' => (int) $media['width'],
                    ':height' => (int) $media['height'],
                    ':alt_text' => (string) $media['alt_text'],
                ]);
                $mediaId = (int) $this->database->lastInsertId();
            }

            $updateUser = $this->database->prepare(
                'UPDATE users SET avatar_media_id = :media_id WHERE account_id = :account_id'
            );
            $updateUser->execute([':media_id' => $mediaId, ':account_id' => $id]);
            $this->database->commit();
            return $oldPath;
        } catch (Throwable $error) {
            if ($this->database->inTransaction()) {
                $this->database->rollBack();
            }
            throw $error;
        }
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
