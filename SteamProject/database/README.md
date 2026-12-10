# Game Store Database (MySQL)

This is a fresh MySQL 8 database foundation for the full game-store/community application.

## Contents

- `database/schema.sql` — creates the database and all tables, keys, relationships, checks and starter roles/news categories.
- `database/db_connect.php` — PDO connection helper used by PHP (`getAppDatabaseConnection()`).
- `database/migration_support_content.sql` — adds the FAQ, Q&A and About tables to an existing database.
- `database/.env.example` — environment-variable template. Copy values into your web server's environment; do not expose real credentials in source control.
- `schema.sql` — creates the database and all tables, keys, relationships, checks and starter roles/news categories.
- `db_connect.php` — PDO connection helper used by PHP (`getAppDatabaseConnection()`).
- `.env.example` — environment-variable template. Copy values into your web server's environment; do not expose real credentials in source control.

## Create the database

1. Install MySQL 8.0.16 or newer and ensure the InnoDB engine is enabled.
2. Create a database user with permission to create/use the `game_store` database, or run the schema with a local development account.
3. Import the schema:

   ```bash
   mysql -u root -p < database/schema.sql
   ```

   The script creates and selects the `game_store` database itself.
4. Configure `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, and `DB_PASSWORD` in the PHP runtime environment.
5. The catalog and commerce helpers load `database/db_connect.php` and call `getAppDatabaseConnection()`.

For an existing `game_store` database, apply `database/migration_support_content.sql` once to add `faq_articles`, `qa_questions`, `qa_answers`, and `about_page_content` without recreating the database.
For an existing `store_orders` table, apply `database/migration_store_orders_account.sql` once to associate new checkouts with accounts. The commerce helper also adds this column on first use when it is missing; older orders remain unassigned because they were stored only by session.

## Main relationships

- `users` has a `role_id` referencing `roles`; both admins and regular members are supported.
- `games` is the product catalog. `game_tags` and `product_categories` classify products.
- `reviews` links one member to one product (one review per member/product).
- `seed.sql` adds sample reviews for the seeded games when an active account exists. It reuses the first active account and skips any review that account has already written; it does not create login accounts.
- `news` + `game_news` are product announcements/promotions, matching the existing hub helper's naming.
- `product_news` is the editorial CMS: every article references exactly one `games.game_id`; `product_news_comments` references an article and optionally a signed-in member.
- `community_posts` and `community_post_comments` store discussions, guides, screenshots, artwork and video posts.
- `about_page_content` stores the About page stats, feature cards, team profiles and avatar URLs.
- `faq_articles`, `qa_questions`, and `qa_answers` store support articles and moderated community questions and answers.
- `carts`, `cart_items`, `orders`, `order_items`, and `payments` provide the account-based commerce foundation.
- `store_carts`, `store_cart_items`, `store_orders`, and `store_order_items` support the current session-based cart and Admin order UI.
- `media` stores metadata and paths; actual image/video files live in filesystem or object storage, not in MySQL blobs.

## Important integration notes

The catalog adapter uses MySQL upserts and `INSERT IGNORE`, and products missing from a catalog sync are soft-deactivated (`is_active = 0`) to preserve references from reviews, orders, and community content. The Steam fetch script writes a MySQL/MariaDB seeder to `storage/seeders.sql`; import it after this schema with `mysql -u root -p game_store < storage/seeders.sql`.

## Import games through the Admin API

`storage/steam_app_ids.json` is the shared list used by both Steam import scripts. It includes the existing catalog IDs and several additional examples. To preview Steam data without changing the database:

```bash
python3 scripts/import_steam_games.py --dry-run --app-id 1086940
```

To import all listed games that are not already linked to a Steam App ID, start the PHP app and run:

```bash
export API_BASE_URL=http://127.0.0.1:8000
export DEMO_USERNAME=your-admin-username
python3 scripts/import_steam_games.py
```

The script prompts for the password when it needs to create or renew the saved Admin session. The account must have the Admin role. You can pass one or more `--app-id` values to import selected games. Steam metadata and prices are fetched for Vietnam, with English/US data as a fallback; header images are cached under `public/assets/images/products/`.

The current news admin and community hub still contain front-end demo/sample data. The schema creates the persistent storage foundation, but PHP CRUD/API handlers and frontend wiring are a separate implementation step. Do not enable public writes until authentication, authorization, CSRF protection, validation, upload validation and output escaping are implemented.

## Account security

- Store only password hashes generated with PHP `password_hash()`; verify with `password_verify()`.
- Never store plaintext passwords or payment-card numbers/CVV.
- Create the first admin account through a controlled setup script/CLI command; do not expose an unauthenticated public admin-registration route.
- Use HTTPS and secure, HttpOnly, SameSite session cookies in production.
