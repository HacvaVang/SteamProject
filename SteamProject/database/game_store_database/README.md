# Game Store Database (MySQL)

This is a fresh MySQL 8 database foundation for the full game-store/community application.

## Contents

- `database/schema.sql` — creates the database and all tables, keys, relationships, checks and starter roles/news categories.
- `database/db_connect.php` — PDO connection helper used by PHP (`getAppDatabaseConnection()`).
- `database/.env.example` — environment-variable template. Copy values into your web server's environment; do not expose real credentials in source control.

## Create the database

1. Install MySQL 8.0.16 or newer and ensure the InnoDB engine is enabled.
2. Create a database user with permission to create/use the `game_store` database, or run the schema with a local development account.
3. Import the schema:

   ```bash
   mysql -u root -p < database/schema.sql
   ```

   The script creates and selects the `game_store` database itself.
4. Configure `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, and `DB_PASSWORD` in the PHP runtime environment.
5. Put `database/db_connect.php` at the path expected by the application bootstrap. Existing project code calls `getAppDatabaseConnection()`.

## Main relationships

- `users` has a `role_id` referencing `roles`; both admins and regular members are supported.
- `games` is the product catalog. `game_tags` and `product_categories` classify products.
- `reviews` links one member to one product (one review per member/product).
- `news` + `game_news` are product announcements/promotions, matching the existing hub helper's naming.
- `product_news` is the editorial CMS: every article references exactly one `games.game_id`; `product_news_comments` references an article and optionally a signed-in member.
- `community_posts` and `community_post_comments` store discussions, guides, screenshots, artwork and video posts.
- `carts`, `cart_items`, `orders`, `order_items`, and `payments` provide the commerce foundation.
- `media` stores metadata and paths; actual image/video files live in filesystem or object storage, not in MySQL blobs.

## Important integration notes

This is a clean MySQL schema, not a drop-in database-engine switch for the current code. The uploaded `product_data.php` contains SQLite-specific SQL (`ON CONFLICT`, `INSERT OR IGNORE`) and must be converted to MySQL syntax (`ON DUPLICATE KEY UPDATE`, `INSERT IGNORE`) before the catalog works against this database. Its current catalog-sync routine also physically deletes products missing from an import; the new schema deliberately protects purchased/reviewed/content-linked products with foreign-key restrictions. Change catalog sync to soft-deactivate missing products (`is_active = 0`) rather than deleting them.

The current news admin and community hub still contain front-end demo/sample data. The schema creates the persistent storage foundation, but PHP CRUD/API handlers and frontend wiring are a separate implementation step. Do not enable public writes until authentication, authorization, CSRF protection, validation, upload validation and output escaping are implemented.

## Account security

- Store only password hashes generated with PHP `password_hash()`; verify with `password_verify()`.
- Never store plaintext passwords or payment-card numbers/CVV.
- Create the first admin account through a controlled setup script/CLI command; do not expose an unauthenticated public admin-registration route.
- Use HTTPS and secure, HttpOnly, SameSite session cookies in production.
