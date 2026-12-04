<?php

require_once BASE_PATH . '/app/Helpers/product_data.php';

class ProductApiController
{
    public function index(): void
    {
        try {
            $products = getStoreProducts();
        } catch (PDOException $error) {
            error_log('Unable to list products through API: ' . $error->getMessage());
            $this->respond(['ok' => false, 'message' => 'Không thể tải sản phẩm.'], 500);
            return;
        } catch (RuntimeException $error) {
            error_log('Unable to list products through API: ' . $error->getMessage());
            $this->respond(['ok' => false, 'message' => 'Không thể tải sản phẩm.'], 500);
            return;
        }

        $query = trim((string) ($_GET['q'] ?? ''));
        if ($query !== '') {
            $tokens = preg_split(
                '/\s+/',
                normalizeCatalogSearchText($query),
                -1,
                PREG_SPLIT_NO_EMPTY
            ) ?: [];
            $products = array_values(array_filter(
                $products,
                static function (array $product) use ($tokens): bool {
                    $searchable = normalizeCatalogSearchText(implode(' ', [
                        (string) ($product['game_id'] ?? ''),
                        (string) ($product['name'] ?? ''),
                        (string) ($product['summary'] ?? ''),
                        (string) ($product['description'] ?? ''),
                        implode(' ', $product['tags'] ?? []),
                    ]));
                    foreach ($tokens as $token) {
                        if (!str_contains($searchable, $token)) {
                            return false;
                        }
                    }
                    return true;
                }
            ));
        }

        $sessionUser = currentAuthenticatedUser();
        $actor = is_array($sessionUser)
            ? [
                'account_id' => (int) ($sessionUser['account_id'] ?? 0),
                'username' => (string) ($sessionUser['username'] ?? ''),
                'role' => (string) ($sessionUser['role'] ?? 'user'),
            ]
            : null;

        $this->respond([
            'ok' => true,
            'actor' => $actor,
            'products' => $products,
        ]);
    }

    private function respond(array $payload, int $status = 200): void
    {
        http_response_code($status);
        header('Content-Type: application/json; charset=utf-8');
        header('Cache-Control: no-store');
        echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_THROW_ON_ERROR);
    }
}
