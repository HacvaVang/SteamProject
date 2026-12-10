<?php
require_once BASE_PATH . '/app/Helpers/product_data.php';
require_once BASE_PATH . '/app/Helpers/store_commerce.php';
require_once BASE_PATH . '/app/Helpers/csrf.php';

class StoreAdminApiController
{
    public function products(): void
    {
        if (!$this->requireAdmin()) {
            return;
        }

        if ($_SERVER['REQUEST_METHOD'] === 'GET') {
            try {
                $products = getStoreProducts();
            } catch (PDOException $error) {
                error_log('Unable to list admin products: ' . $error->getMessage());
                $this->respond(['ok' => false, 'message' => 'Không thể tải sản phẩm.'], 500);
                return;
            }
            $this->respond(['ok' => true, 'csrf' => csrf_token(), 'products' => $products]);
            return;
        }

        $payload = $this->readPayload();
        if ($payload === null || !$this->verifyCsrf($payload)) {
            return;
        }

        try {
            $products = getStoreProducts();
        } catch (PDOException $error) {
            error_log('Unable to read products for Admin API: ' . $error->getMessage());
            $this->respond(['ok' => false, 'message' => 'Không thể tải sản phẩm.'], 500);
            return;
        }
        $action = (string) ($payload['action'] ?? '');
        $id = trim((string) ($payload['id'] ?? ''));
        $requestedSteamAppId = null;
        if (array_key_exists('steam_app_id', $payload) && $payload['steam_app_id'] !== null && $payload['steam_app_id'] !== '') {
            $requestedSteamAppId = filter_var(
                $payload['steam_app_id'],
                FILTER_VALIDATE_INT,
                ['options' => ['min_range' => 1]]
            );
            if ($requestedSteamAppId === false) {
                $this->respond(['ok' => false, 'message' => 'Steam App ID không hợp lệ.'], 422);
                return;
            }
        }
        $index = null;
        foreach ($products as $productIndex => $product) {
            if ((string) ($product['game_id'] ?? '') === $id) {
                $index = $productIndex;
                break;
            }
        }
        $reactivateGameId = null;
        if ($action === 'create' && $requestedSteamAppId !== null) {
            foreach ($products as $productIndex => $product) {
                if ((string) ($product['steam_app_id'] ?? '') === (string) $requestedSteamAppId) {
                    $index = $productIndex;
                    $id = (string) $product['game_id'];
                    break;
                }
            }

            if ($index === null) {
                try {
                    $reactivateGameId = findStoreGameIdBySteamAppId((int) $requestedSteamAppId);
                } catch (PDOException $error) {
                    error_log('Unable to check Steam App ID before import: ' . $error->getMessage());
                    $this->respond(['ok' => false, 'message' => 'Không thể kiểm tra Steam App ID.'], 500);
                    return;
                }
            }
        }

        if ($action === 'delete') {
            if ($index === null) {
                $this->respond(['ok' => false, 'message' => 'Không tìm thấy sản phẩm.'], 404);
                return;
            }
            array_splice($products, $index, 1);
        } elseif ($action === 'create' || $action === 'update') {
            if ($action === 'update' && $index === null) {
                $this->respond(['ok' => false, 'message' => 'Không tìm thấy sản phẩm cần cập nhật.'], 404);
                return;
            }

            $existing = $index === null ? [] : $products[$index];
            $name = trim((string) ($payload['name'] ?? $existing['name'] ?? ''));
            $basePrice = filter_var(
                $payload['base_price'] ?? $existing['base_price'] ?? null,
                FILTER_VALIDATE_INT,
                ['options' => ['min_range' => 0]]
            );
            $discount = $payload['discount_check'] ?? $existing['discount_check'] ?? 0;
            if ($name === '' || $basePrice === false || !is_numeric($discount) || (float) $discount < 0 || (float) $discount > 100) {
                $this->respond(['ok' => false, 'message' => 'Tên, giá hoặc phần trăm giảm giá không hợp lệ.'], 422);
                return;
            }

            $rawTags = $payload['tags'] ?? $existing['tags'] ?? [];
            if (is_string($rawTags)) {
                $rawTags = explode(',', $rawTags);
            }
            if (!is_array($rawTags)) {
                $this->respond(['ok' => false, 'message' => 'Danh sách tag không hợp lệ.'], 422);
                return;
            }

            $steamAppId = $requestedSteamAppId ?? ($existing['steam_app_id'] ?? null);
            $record = [
                'game_id' => $index === null
                    ? ($reactivateGameId ?? generateNextProductId($products))
                    : $id,
                'steam_app_id' => $steamAppId,
                'name' => $name,
                'summary' => trim((string) ($payload['summary'] ?? $existing['summary'] ?? '')),
                'description' => trim((string) ($payload['description'] ?? $existing['description'] ?? '')),
                'base_price' => $basePrice,
                'discount_check' => (float) $discount,
                'tags' => $rawTags,
                'reviews' => $existing['reviews'] ?? [],
                'image' => trim((string) ($payload['image'] ?? $existing['image'] ?? '')),
            ];
            if ($record['description'] === '') {
                $record['description'] = $record['summary'];
            }

            if ($index === null) {
                $products[] = $record;
            } else {
                $products[$index] = $record;
            }
        } else {
            $this->respond(['ok' => false, 'message' => 'Thao tác sản phẩm không hợp lệ.'], 422);
            return;
        }

        if (!saveStoreProducts($products)) {
            $this->respond(['ok' => false, 'message' => 'Không thể cập nhật sản phẩm trong database.'], 500);
            return;
        }

        try {
            $products = getStoreProducts();
        } catch (PDOException $error) {
            error_log('Unable to reload products after Admin API update: ' . $error->getMessage());
            $this->respond(['ok' => false, 'message' => 'Đã lưu nhưng không thể tải lại danh sách.'], 500);
            return;
        }
        $this->respond(['ok' => true, 'products' => $products]);
    }

    public function commerce(): void
    {
        if (!$this->requireAdmin()) {
            return;
        }

        if ($_SERVER['REQUEST_METHOD'] === 'GET') {
            $resource = (string) ($_GET['resource'] ?? 'orders');
            if (!in_array($resource, ['carts', 'orders'], true)) {
                $this->respond(['ok' => false, 'message' => 'Loại dữ liệu không hợp lệ.'], 422);
                return;
            }

            try {
                $records = $resource === 'carts' ? getAdminStoreCarts() : getAdminStoreOrders();
            } catch (PDOException $error) {
                error_log('Unable to list Admin commerce records: ' . $error->getMessage());
                $this->respond(['ok' => false, 'message' => 'Không thể tải dữ liệu commerce.'], 500);
                return;
            }
            $this->respond(['ok' => true, 'csrf' => csrf_token(), $resource => $records]);
            return;
        }

        $payload = $this->readPayload();
        if ($payload === null || !$this->verifyCsrf($payload)) {
            return;
        }

        $type = (string) ($payload['type'] ?? '');
        $action = (string) ($payload['action'] ?? '');
        $id = filter_var($payload['id'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        if ($id === false) {
            $this->respond(['ok' => false, 'message' => 'Mã giỏ hàng hoặc đơn hàng không hợp lệ.'], 422);
            return;
        }

        try {
            if ($type === 'cart' && $action === 'update') {
                $changed = updateAdminStoreCartStatus((int) $id, (string) ($payload['status'] ?? ''));
            } elseif ($type === 'cart' && $action === 'delete') {
                $changed = deleteAdminStoreCart((int) $id);
            } elseif ($type === 'order' && $action === 'update') {
                $changed = updateAdminStoreOrderStatus((int) $id, (string) ($payload['status'] ?? ''));
            } elseif ($type === 'order' && $action === 'delete') {
                $changed = deleteAdminStoreOrder((int) $id);
            } else {
                $this->respond(['ok' => false, 'message' => 'Thao tác commerce không hợp lệ.'], 422);
                return;
            }
        } catch (InvalidArgumentException $error) {
            $this->respond(['ok' => false, 'message' => $error->getMessage()], 422);
            return;
        } catch (PDOException $error) {
            error_log('Unable to update admin commerce record: ' . $error->getMessage());
            $this->respond(['ok' => false, 'message' => 'Không thể cập nhật dữ liệu commerce.'], 500);
            return;
        }

        if (!$changed) {
            $this->respond(['ok' => false, 'message' => 'Không tìm thấy dữ liệu cần cập nhật.'], 404);
            return;
        }

        $this->respond(['ok' => true, 'message' => 'Đã cập nhật dữ liệu.']);
    }

    private function requireAdmin(): bool
    {
        if (isAdminUser($_SESSION['user'] ?? null)) {
            return true;
        }
        $this->respond(['ok' => false, 'message' => 'Cần quyền Admin.'], 403);
        return false;
    }

    private function readPayload(): ?array
    {
        try {
            $payload = json_decode((string) file_get_contents('php://input'), true, 512, JSON_THROW_ON_ERROR);
        } catch (JsonException) {
            $this->respond(['ok' => false, 'message' => 'JSON không hợp lệ.'], 400);
            return null;
        }

        if (!is_array($payload)) {
            $this->respond(['ok' => false, 'message' => 'Nội dung yêu cầu không hợp lệ.'], 400);
            return null;
        }
        return $payload;
    }

    private function verifyCsrf(array $payload): bool
    {
        $sessionToken = (string) ($_SESSION['csrf'] ?? '');
        $requestToken = (string) ($_SERVER['HTTP_X_CSRF_TOKEN'] ?? $payload['csrf'] ?? '');
        if ($sessionToken !== '' && hash_equals($sessionToken, $requestToken)) {
            return true;
        }
        $this->respond(['ok' => false, 'message' => 'CSRF token không hợp lệ.'], 403);
        return false;
    }

    private function respond(array $payload, int $status = 200): void
    {
        http_response_code($status);
        header('Content-Type: application/json; charset=utf-8');
        header('Cache-Control: no-store');
        echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR);
    }
}
