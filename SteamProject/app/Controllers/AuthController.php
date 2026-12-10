<?php

require_once BASE_PATH . '/app/Models/Users.php';
require_once BASE_PATH . '/app/Helpers/csrf.php';
require_once BASE_PATH . '/app/Helpers/auth.php';
require_once BASE_PATH . '/app/Helpers/store_commerce.php';
require_once BASE_PATH . '/app/Helpers/upload.php';

class AuthController
{
    private function inputString(array $input, string $key): string
    {
        return is_string($input[$key] ?? null) ? $input[$key] : '';
    }

    public function showLogin(): void
    {
        if (currentAuthenticatedUser() !== null) {
            $this->redirect('/user');
        }

        $authError = $this->takeFlash('auth_error');
        $authNotice = $this->takeFlash('auth_notice');
        $username = (string) $this->takeFlash('auth_username');
        ob_start();
        require BASE_PATH . '/app/Views/auth/login.php';
        $content = ob_get_clean();
        $pageTitle = 'SteamProject - Đăng nhập';
        require BASE_PATH . '/app/Views/layouts/main.php';
    }

    public function showRegister(): void
    {
        if (currentAuthenticatedUser() !== null) {
            $this->redirect('/user');
        }

        $authError = $this->takeFlash('auth_error');
        $authValues = $this->takeFlash('auth_values') ?? [];
        ob_start();
        require BASE_PATH . '/app/Views/auth/register.php';
        $content = ob_get_clean();
        $pageTitle = 'SteamProject - Đăng ký';
        require BASE_PATH . '/app/Views/layouts/main.php';
    }

    public function login(): void
    {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST' || !csrf_check()) {
            http_response_code(403);
            echo 'Yêu cầu không hợp lệ hoặc phiên đã hết hạn. Vui lòng tải lại trang.';
            return;
        }

        $username = trim($this->inputString($_POST, 'username'));
        $password = $this->inputString($_POST, 'password');
        if ($username === '' || $password === '') {
            $this->flashAndRedirect('/login', [
                'auth_error' => 'Vui lòng nhập tên đăng nhập và mật khẩu.',
                'auth_username' => $username,
            ]);
        }

        try {
            $userModel = new User();
            $user = $userModel->findByIdentity($username);
        } catch (PDOException $error) {
            error_log('Unable to load account for login: ' . $error->getMessage());
            $this->flashAndRedirect('/login', [
                'auth_error' => 'Không thể đăng nhập lúc này. Vui lòng thử lại sau.',
                'auth_username' => $username,
            ]);
        } catch (RuntimeException $error) {
            error_log('Unable to load account for login: ' . $error->getMessage());
            $this->flashAndRedirect('/login', [
                'auth_error' => 'Không thể đăng nhập lúc này. Vui lòng thử lại sau.',
                'auth_username' => $username,
            ]);
        }

        if (
            $user === null
            || $user['status'] !== 'active'
            || !password_verify($password, (string) $user['password_hash'])
        ) {
            $this->flashAndRedirect('/login', [
                'auth_error' => 'Tên đăng nhập hoặc mật khẩu không đúng.',
                'auth_username' => $username,
            ]);
        }

        $this->establishSession($user, $userModel);
        $this->redirect('/user');
    }

    public function apiLogin(): void
    {
        try {
            $payload = json_decode((string) file_get_contents('php://input'), true, 512, JSON_THROW_ON_ERROR);
        } catch (JsonException) {
            $this->respond(['ok' => false, 'message' => 'JSON không hợp lệ.'], 400);
            return;
        }
        if (!is_array($payload)) {
            $this->respond(['ok' => false, 'message' => 'Nội dung yêu cầu không hợp lệ.'], 400);
            return;
        }

        $sessionToken = (string) ($_SESSION['csrf'] ?? '');
        $requestToken = $this->inputString($_SERVER, 'HTTP_X_CSRF_TOKEN')
            ?: $this->inputString($payload, 'csrf');
        if ($sessionToken === '' || !hash_equals($sessionToken, $requestToken)) {
            $this->respond(['ok' => false, 'message' => 'CSRF token không hợp lệ.'], 403);
            return;
        }

        $username = trim($this->inputString($payload, 'username'));
        $password = $this->inputString($payload, 'password');
        if ($username === '' || $password === '') {
            $this->respond(['ok' => false, 'message' => 'Vui lòng nhập tên đăng nhập và mật khẩu.'], 422);
            return;
        }

        try {
            $userModel = new User();
            $user = $userModel->findByIdentity($username);
        } catch (PDOException | RuntimeException $error) {
            error_log('Unable to load account for API login: ' . $error->getMessage());
            $this->respond(['ok' => false, 'message' => 'Không thể đăng nhập lúc này.'], 500);
            return;
        }

        if (
            $user === null
            || $user['status'] !== 'active'
            || !password_verify($password, (string) $user['password_hash'])
        ) {
            $this->respond(['ok' => false, 'message' => 'Tên đăng nhập hoặc mật khẩu không đúng.'], 401);
            return;
        }

        $this->establishSession($user, $userModel);
        $this->respond([
            'ok' => true,
            'user' => [
                'account_id' => (int) $user['account_id'],
                'username' => (string) $user['user_name'],
                'email' => (string) $user['email'],
                'name' => (string) ($user['display_name'] ?: $user['user_name']),
                'role' => (string) $user['role_key'],
            ],
            'csrf' => csrf_token(),
        ]);
    }

    public function register(): void
    {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST' || !csrf_check()) {
            http_response_code(403);
            echo 'Yêu cầu không hợp lệ hoặc phiên đã hết hạn. Vui lòng tải lại trang.';
            return;
        }

        $username = trim($this->inputString($_POST, 'username'));
        $email = strtolower(trim($this->inputString($_POST, 'email')));
        $phone = trim($this->inputString($_POST, 'phone'));
        $password = $this->inputString($_POST, 'password');
        $values = ['username' => $username, 'email' => $email, 'phone' => $phone];
        $validationError = $this->validateRegistration($username, $email, $phone, $password);
        if ($validationError !== null) {
            $this->flashAndRedirect('/register', [
                'auth_error' => $validationError,
                'auth_values' => $values,
            ]);
        }

        try {
            (new User())->create([
                'username' => $username,
                'email' => $email,
                'phone_number' => $phone,
                'display_name' => $username,
                'password_hash' => password_hash($password, PASSWORD_DEFAULT),
            ]);
        } catch (PDOException $error) {
            if ($error->getCode() === '23000') {
                $this->flashAndRedirect('/register', [
                    'auth_error' => 'Tên đăng nhập hoặc email đã được sử dụng.',
                    'auth_values' => $values,
                ]);
            }
            error_log('Unable to register account: ' . $error->getMessage());
            $this->flashAndRedirect('/register', [
                'auth_error' => 'Không thể tạo tài khoản lúc này. Vui lòng thử lại sau.',
                'auth_values' => $values,
            ]);
        } catch (RuntimeException $error) {
            error_log('Unable to register account: ' . $error->getMessage());
            $this->flashAndRedirect('/register', [
                'auth_error' => 'Không thể tạo tài khoản lúc này. Vui lòng thử lại sau.',
                'auth_values' => $values,
            ]);
        }

        $this->flashAndRedirect('/login', [
            'auth_notice' => 'Tài khoản đã được tạo. Hãy đăng nhập để tiếp tục.',
            'auth_username' => $username,
        ]);
    }

    public function profile(): void
    {
        $sessionUser = currentAuthenticatedUser();
        if ($sessionUser === null) {
            $this->redirect('/login');
        }

        try {
            $user = (new User())->findById((int) $sessionUser['account_id']);
        } catch (PDOException $error) {
            error_log('Unable to load account profile: ' . $error->getMessage());
            http_response_code(500);
            echo 'Không thể tải thông tin tài khoản lúc này.';
            return;
        } catch (RuntimeException $error) {
            error_log('Unable to load account profile: ' . $error->getMessage());
            http_response_code(500);
            echo 'Không thể tải thông tin tài khoản lúc này.';
            return;
        }

        if ($user === null || $user['status'] !== 'active') {
            unset($_SESSION['user']);
            $this->flashAndRedirect('/login', [
                'auth_error' => 'Tài khoản không còn hoạt động. Vui lòng đăng nhập lại.',
            ]);
        }

        $authError = $this->takeFlash('auth_error');
        $authNotice = $this->takeFlash('auth_notice');
        $authValues = $this->takeFlash('auth_values') ?? [];
        ob_start();
        require BASE_PATH . '/app/Views/user/profile.php';
        $content = ob_get_clean();
        $pageTitle = 'SteamProject - Tài khoản';
        require BASE_PATH . '/app/Views/layouts/main.php';
    }

    public function orders(): void
    {
        $sessionUser = currentAuthenticatedUser();
        if ($sessionUser === null) {
            $this->redirect('/login');
        }

        try {
            $orders = getStoreOrdersForAccount((int) $sessionUser['account_id']);
        } catch (PDOException $error) {
            error_log('Unable to load account order history: ' . $error->getMessage());
            http_response_code(500);
            echo 'Không thể tải lịch sử đơn hàng lúc này.';
            return;
        }

        $authError = $this->takeFlash('auth_error');
        $authNotice = $this->takeFlash('auth_notice');
        $activeUserSection = 'orders';
        ob_start();
        require BASE_PATH . '/app/Views/user/orders.php';
        $content = ob_get_clean();
        $pageTitle = 'SteamProject - Đơn hàng của tôi';
        require BASE_PATH . '/app/Views/layouts/main.php';
    }

    public function updateAvatar(): void
    {
        $sessionUser = currentAuthenticatedUser();
        if ($sessionUser === null) {
            $this->redirect('/login');
        }
        if ($_SERVER['REQUEST_METHOD'] !== 'POST' || !csrf_check()) {
            http_response_code(403);
            echo 'Yêu cầu không hợp lệ hoặc phiên đã hết hạn. Vui lòng tải lại trang.';
            return;
        }

        $uploadError = '';
        $avatarPath = uploadImage(
            $_FILES['avatar'] ?? ['error' => UPLOAD_ERR_NO_FILE],
            'avatars',
            $uploadError
        );
        if ($uploadError !== '' || $avatarPath === '') {
            $this->flashAndRedirect('/user', [
                'auth_error' => $uploadError !== '' ? $uploadError : 'Vui lòng chọn ảnh đại diện.',
            ]);
        }

        $absolutePath = BASE_PATH . $avatarPath;
        $imageInfo = @getimagesize($absolutePath);
        $mimeType = (new finfo(FILEINFO_MIME_TYPE))->file($absolutePath);
        $fileSize = filesize($absolutePath);
        if (
            !is_array($imageInfo)
            || !is_string($mimeType)
            || !str_starts_with($mimeType, 'image/')
            || $fileSize === false
        ) {
            deleteUploadedImage($avatarPath, 'avatars');
            $this->flashAndRedirect('/user', [
                'auth_error' => 'Không thể xác thực ảnh đại diện đã tải lên.',
            ]);
        }

        $rawName = str_replace('\\', '/', (string) ($_FILES['avatar']['name'] ?? 'avatar'));
        $originalName = mb_substr(basename($rawName), 0, 255);
        try {
            $oldAvatarPath = (new User())->updateAvatar(
                (int) $sessionUser['account_id'],
                [
                    'storage_path' => $avatarPath,
                    'original_name' => $originalName,
                    'mime_type' => $mimeType,
                    'file_size' => (int) $fileSize,
                    'width' => (int) $imageInfo[0],
                    'height' => (int) $imageInfo[1],
                    'alt_text' => (string) ($sessionUser['name'] ?? $sessionUser['username']),
                ]
            );
        } catch (PDOException | RuntimeException $error) {
            deleteUploadedImage($avatarPath, 'avatars');
            error_log('Unable to update account avatar: ' . $error->getMessage());
            $this->flashAndRedirect('/user', [
                'auth_error' => 'Không thể lưu ảnh đại diện lúc này. Vui lòng thử lại sau.',
            ]);
        }

        if ($oldAvatarPath !== null && $oldAvatarPath !== '') {
            deleteUploadedImage($oldAvatarPath, 'avatars');
        }
        $this->flashAndRedirect('/user', ['auth_notice' => 'Đã cập nhật ảnh đại diện.']);
    }

    public function updateProfile(): void
    {
        $sessionUser = currentAuthenticatedUser();
        if ($sessionUser === null) {
            $this->redirect('/login');
        }
        if ($_SERVER['REQUEST_METHOD'] !== 'POST' || !csrf_check()) {
            http_response_code(403);
            echo 'Yêu cầu không hợp lệ hoặc phiên đã hết hạn. Vui lòng tải lại trang.';
            return;
        }

        $username = trim($this->inputString($_POST, 'username'));
        $email = strtolower(trim($this->inputString($_POST, 'email')));
        $displayName = trim($this->inputString($_POST, 'display_name'));
        $phone = trim($this->inputString($_POST, 'phone'));
        $currentPassword = $this->inputString($_POST, 'current_password');
        $newPassword = $this->inputString($_POST, 'new_password');
        $confirmPassword = $this->inputString($_POST, 'confirm_password');

        $values = [
            'username' => $username,
            'email' => $email,
            'display_name' => $displayName,
            'phone' => $phone,
        ];
        $validationError = $this->validateProfile(
            $username,
            $email,
            $displayName,
            $phone,
            $currentPassword,
            $newPassword,
            $confirmPassword
        );
        if ($validationError !== null) {
            $this->flashAndRedirect('/user', [
                'auth_error' => $validationError,
                'auth_values' => $values,
            ]);
        }

        try {
            $userModel = new User();
            $user = $userModel->findById((int) $sessionUser['account_id']);
            if ($user === null || $user['status'] !== 'active') {
                unset($_SESSION['user']);
                $this->flashAndRedirect('/login', [
                    'auth_error' => 'Tài khoản không còn hoạt động. Vui lòng đăng nhập lại.',
                ]);
            }
            if (!password_verify($currentPassword, (string) $user['password_hash'])) {
                $this->flashAndRedirect('/user', [
                    'auth_error' => 'Mật khẩu hiện tại không đúng.',
                    'auth_values' => $values,
                ]);
            }

            $userModel->updateProfile((int) $user['account_id'], [
                'username' => $username,
                'email' => $email,
                'display_name' => $displayName,
                'phone_number' => $phone,
                'password_hash' => $newPassword === ''
                    ? (string) $user['password_hash']
                    : password_hash($newPassword, PASSWORD_DEFAULT),
            ]);
            $updatedUser = $userModel->findById((int) $user['account_id']);
        } catch (PDOException $error) {
            if ($error->getCode() === '23000') {
                $this->flashAndRedirect('/user', [
                    'auth_error' => 'Tên đăng nhập hoặc email đã được sử dụng.',
                    'auth_values' => $values,
                ]);
            }
            error_log('Unable to update account profile: ' . $error->getMessage());
            $this->flashAndRedirect('/user', [
                'auth_error' => 'Không thể cập nhật tài khoản lúc này. Vui lòng thử lại sau.',
                'auth_values' => $values,
            ]);
        } catch (RuntimeException $error) {
            error_log('Unable to update account profile: ' . $error->getMessage());
            $this->flashAndRedirect('/user', [
                'auth_error' => 'Không thể cập nhật tài khoản lúc này. Vui lòng thử lại sau.',
                'auth_values' => $values,
            ]);
        }

        if ($updatedUser === null) {
            http_response_code(500);
            echo 'Tài khoản đã cập nhật nhưng không thể tải lại thông tin.';
            return;
        }

        session_regenerate_id(true);
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
        $_SESSION['user'] = $this->sessionUser($updatedUser);
        $this->flashAndRedirect('/user', ['auth_notice' => 'Đã cập nhật thông tin tài khoản.']);
    }

    public function sessionStatus(): void
    {
        $user = currentAuthenticatedUser();
        $publicUser = is_array($user)
            ? [
                'account_id' => (int) ($user['account_id'] ?? 0),
                'username' => (string) ($user['username'] ?? ''),
                'email' => (string) ($user['email'] ?? ''),
                'name' => (string) ($user['name'] ?? ''),
                'role' => (string) ($user['role'] ?? 'user'),
            ]
            : null;

        $this->respond([
            'ok' => true,
            'authenticated' => $publicUser !== null,
            'user' => $publicUser,
            'csrf' => csrf_token(),
        ]);
    }

    public function logout(): void
    {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST' || !csrf_check()) {
            http_response_code(403);
            echo 'Yêu cầu không hợp lệ hoặc phiên đã hết hạn. Vui lòng tải lại trang.';
            return;
        }

        $_SESSION = [];
        if (ini_get('session.use_cookies')) {
            $params = session_get_cookie_params();
            setcookie(session_name(), '', [
                'expires' => time() - 42000,
                'path' => $params['path'],
                'domain' => $params['domain'],
                'secure' => $params['secure'],
                'httponly' => $params['httponly'],
                'samesite' => $params['samesite'] ?? 'Lax',
            ]);
        }
        session_destroy();
        $this->redirect('/');
    }

    private function validateRegistration(string $username, string $email, string $phone, string $password): ?string
    {
        if (!preg_match('/^[A-Za-z0-9_.-]{3,50}$/', $username)) {
            return 'Tên đăng nhập cần dài 3–50 ký tự, chỉ gồm chữ, số, dấu chấm, gạch dưới hoặc gạch nối.';
        }
        if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 254) {
            return 'Địa chỉ email không hợp lệ.';
        }
        if (!preg_match('/^[0-9]{10}$/', $phone)) {
            return 'Số điện thoại cần gồm đúng 10 chữ số.';
        }
        if (strlen($password) < 8 || strlen($password) > 72) {
            return 'Mật khẩu cần dài từ 8 đến 72 ký tự.';
        }
        return null;
    }

    private function validateProfile(
        string $username,
        string $email,
        string $displayName,
        string $phone,
        string $currentPassword,
        string $newPassword,
        string $confirmPassword
    ): ?string {
        if (!preg_match('/^[A-Za-z0-9_.-]{3,50}$/', $username)) {
            return 'Tên đăng nhập cần dài 3–50 ký tự, chỉ gồm chữ, số, dấu chấm, gạch dưới hoặc gạch nối.';
        }
        if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 254) {
            return 'Địa chỉ email không hợp lệ.';
        }
        $displayNameLength = preg_match_all('/./us', $displayName);
        if ($displayName === '' || $displayNameLength === false || $displayNameLength > 80) {
            return 'Tên hiển thị không được để trống và tối đa 80 ký tự.';
        }
        if (!preg_match('/^[0-9]{10}$/', $phone)) {
            return 'Số điện thoại cần gồm đúng 10 chữ số.';
        }
        if ($currentPassword === '') {
            return 'Vui lòng nhập mật khẩu hiện tại để xác nhận thay đổi.';
        }
        if ($newPassword !== '' && (strlen($newPassword) < 8 || strlen($newPassword) > 72)) {
            return 'Mật khẩu mới cần dài từ 8 đến 72 ký tự.';
        }
        if ($newPassword !== $confirmPassword) {
            return 'Mật khẩu mới và xác nhận mật khẩu không khớp.';
        }
        return null;
    }

    private function sessionUser(array $user): array
    {
        return [
            '_auth_version' => 1,
            'account_id' => (int) $user['account_id'],
            'username' => (string) $user['user_name'],
            'name' => (string) ($user['display_name'] ?: $user['user_name']),
            'email' => (string) $user['email'],
            'role' => (string) $user['role_key'],
        ];
    }

    private function establishSession(array $user, User $userModel): void
    {
        session_regenerate_id(true);
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
        $_SESSION['user'] = $this->sessionUser($user);

        try {
            $userModel->recordLogin((int) $user['account_id']);
        } catch (PDOException $error) {
            error_log('Unable to record account login: ' . $error->getMessage());
        }
    }

    private function takeFlash(string $key): mixed
    {
        $value = $_SESSION[$key] ?? null;
        unset($_SESSION[$key]);
        return $value;
    }

    private function flashAndRedirect(string $path, array $values): never
    {
        foreach ($values as $key => $value) {
            $_SESSION[$key] = $value;
        }
        $this->redirect($path);
    }

    private function redirect(string $path): never
    {
        header('Location: ' . BASE_URL . $path, true, 303);
        exit;
    }

    private function respond(array $payload, int $status = 200): void
    {
        http_response_code($status);
        header('Content-Type: application/json; charset=utf-8');
        header('Cache-Control: no-store');
        echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR);
    }
}
