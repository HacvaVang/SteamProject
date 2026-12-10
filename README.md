# Steam Project
## How to host web server on Xampp
 1. Download Xampp
 2. Open httpd.conf file in `<Config>` tab (next to Apache module)
 3. Looking for DocumentRoot, change directory into `<Installed location>/SteamProject/`

````bash
cd SteamProject
php -S localhost:8000 -t . public/index.php
````

Truy cập web tại đường dẫn sau:
````
http://localhost:8000
````

## Xuất HTML/CSS/JS cho từng trang

Để tạo bộ giao diện tĩnh cho từng trang (phục vụ nộp BTL đợt 1), chạy ở thư mục gốc repository:

```bash
python3 SteamProject/scripts/export_page_packs.py
```

Script tự bật PHP server tạm thời trên cổng `8765`, render các trang GET của Store,
Admin và đăng nhập/đăng ký, rồi lưu mỗi trang cùng CSS/JS và tài nguyên nội bộ
đang được tham chiếu vào `SteamProject/exports/page-packs/`. Server sẽ tự dừng
sau khi xuất xong. Để xuất các trang Admin, cần truyền cookie của một phiên Admin
đã đăng nhập bằng `--session-cookie` hoặc biến môi trường
`STEAMPROJECT_SESSION_COOKIE` (ví dụ `PHPSESSID=<cookie-value>`); script không tự
cấp quyền Admin. Không chia sẻ hoặc commit giá trị cookie. Các trang chi tiết dùng
mẫu `id=1`; nếu dữ liệu hiện tại không có ID này, trang vẫn được xuất với nội dung
fallback của ứng dụng.

Có thể đổi thư mục xuất hoặc dùng một server đang chạy; hãy đặt
`STEAMPROJECT_SESSION_COOKIE` trước khi chạy:

```bash
python3 SteamProject/scripts/export_page_packs.py --output ./page-packs
python3 SteamProject/scripts/export_page_packs.py --base-url http://localhost:8000
```

Mở file `index.html` trong thư mục của từng trang để xem. Các thao tác cần backend
PHP/MySQL (đăng nhập, gửi form, giỏ hàng...) không hoạt động trong bản tĩnh.

## Tree directory
```
SteamProject/
│
├── app/
│   │
│   ├── Controllers/                 # PHP - Xử lý yêu cầu
│   │   ├── HomeController.php
│   │   ├── AuthController.php
│   │   ├── UserController.php
│   │   ├── ProductController.php
│   │   ├── CartController.php
│   │   ├── OrderController.php
│   │   ├── NewsController.php
│   │   ├── CommentController.php
│   │   ├── ContactController.php
│   │   ├── FAQController.php
│   │   ├── AboutController.php
│   │   │
│   │   └── Admin/
│   │       ├── DashboardController.php
│   │       ├── UserController.php
│   │       ├── ProductController.php
│   │       ├── OrderController.php
│   │       ├── NewsController.php
│   │       ├── CommentController.php
│   │       ├── ContactController.php
│   │       ├── FAQController.php
│   │       └── SettingController.php
│   │
│   ├── Models/                      # PHP - Làm việc với database
│   │   ├── User.php
│   │   ├── Product.php
│   │   ├── Category.php
│   │   ├── Cart.php
│   │   ├── CartItem.php
│   │   ├── Order.php
│   │   ├── OrderItem.php
│   │   ├── News.php
│   │   ├── Comment.php
│   │   ├── Contact.php
│   │   ├── FAQ.php
│   │   └── Setting.php
│   │
│   ├── Views/                       # Giao diện HTML + PHP
│   │   │
│   │   ├── layouts/
│   │   │   ├── header.php
│   │   │   ├── navbar.php
│   │   │   ├── footer.php
│   │   │   └── main.php
│   │   │
│   │   ├── home/
│   │   │   └── index.php
│   │   │
│   │   ├── auth/
│   │   │   ├── login.php
│   │   │   └── register.php
│   │   │
│   │   ├── user/
│   │   │   ├── profile.php
│   │   │   └── change-password.php
│   │   │
│   │   ├── products/
│   │   │   ├── index.php
│   │   │   └── detail.php
│   │   │
│   │   ├── cart/
│   │   │   └── index.php
│   │   │
│   │   ├── orders/
│   │   │   ├── checkout.php
│   │   │   ├── history.php
│   │   │   └── detail.php
│   │   │
│   │   ├── news/
│   │   │   ├── index.php
│   │   │   └── detail.php
│   │   │
│   │   ├── about/
│   │   │   └── index.php
│   │   │
│   │   ├── contact/
│   │   │   └── index.php
│   │   │
│   │   ├── faq/
│   │   │   └── index.php
│   │   │
│   │   └── admin/
│   │       ├── layouts/
│   │       │   ├── header.php
│   │       │   ├── sidebar.php
│   │       │   └── footer.php
│   │       │
│   │       ├── dashboard/
│   │       │   └── index.php
│   │       ├── users/
│   │       │   └── index.php
│   │       ├── products/
│   │       │   ├── index.php
│   │       │   ├── create.php
│   │       │   └── edit.php
│   │       ├── orders/
│   │       │   └── index.php
│   │       ├── news/
│   │       │   ├── index.php
│   │       │   ├── create.php
│   │       │   └── edit.php
│   │       ├── comments/
│   │       │   └── index.php
│   │       ├── contacts/
│   │       │   └── index.php
│   │       ├── faqs/
│   │       │   └── index.php
│   │       └── settings/
│   │           └── index.php
│   │
│   ├── Core/                        # PHP - MVC tự xây dựng
│   │   ├── Database.php
│   │   ├── Router.php
│   │   ├── Controller.php
│   │   └── View.php
│   │
│   ├── Middleware/                  # PHP - Kiểm tra quyền
│   │   ├── AuthMiddleware.php
│   │   └── AdminMiddleware.php
│   │
│   └── Helpers/                     # PHP - Hàm dùng chung
│       ├── Validator.php
│       ├── Csrf.php
│       ├── Upload.php
│       ├── Pagination.php
│       └── Security.php
│
├── config/                          # PHP - Cấu hình
│   ├── database.php
│   └── app.php
│
├── database/                        # SQL - Cơ sở dữ liệu
│   ├── steamproject.sql
│   ├── schema.sql
│   └── seeders.sql
│
├── public/                          # Thư mục truy cập công khai
│   │
│   ├── index.php                    # PHP - Entry Point
│   ├── .htaccess
│   │
│   ├── html/                        # HTML - Giao diện tĩnh
│   │   ├── 404.html
│   │   └── maintenance.html
│   │
│   ├── assets/
│   │   │
│   │   ├── css/                     # CSS - Giao diện
│   │   │   ├── style.css
│   │   │   ├── responsive.css
│   │   │   ├── auth.css
│   │   │   ├── product.css
│   │   │   ├── cart.css
│   │   │   └── admin.css
│   │   │
│   │   ├── js/                      # JS - Tương tác
│   │   │   ├── main.js
│   │   │   ├── auth.js
│   │   │   ├── user.js
│   │   │   ├── product.js
│   │   │   ├── cart.js
│   │   │   ├── checkout.js
│   │   │   ├── comment.js
│   │   │   └── admin.js
│   │   │
│   │   ├── images/                  # Hình ảnh giao diện
│   │   │   ├── logo/
│   │   │   ├── banners/
│   │   │   ├── products/
│   │   │   ├── news/
│   │   │   └── avatars/
│   │   │
│   │   └── libraries/               # Thư viện frontend
│   │       ├── bootstrap/
│   │       ├── jquery/
│   │       └── tailadmin/
│   │
│   └── uploads/                     # Hình ảnh upload lên server
│       ├── products/
│       ├── news/
│       └── avatars/
│
├── routes/                          # PHP - Định tuyến
│   └── web.php
│
├── storage/
│   └── logs/
│
├── .gitignore
└── README.md
```

 


Thực hiện chỉnh sửa tại file ***public/index.php*** để tạm thời thay controller trong việc chuyển trang.

Muốn thêm rel của stylesheet thì include ở trong ***layout/main.php***

## MySQL catalog and Steam seeder

The Store catalog and cart/order management use the `game_store` MySQL
database through PDO MySQL. Create the schema and import the checked-in sample
data from the repository root:

```bash
cd SteamProject
mysql -u root -p < database/game_store_database/database/schema.sql
mysql -u root -p game_store < database/game_store_database/database/seed.sql
```

Set `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, and `DB_PASSWORD` for PHP.
The defaults target local MySQL at `127.0.0.1:3306`, database `game_store`,
user `root`, and an empty password.

The catalog seed does not create login accounts. Register at `/register` after
the schema is imported. Editorial sample articles are inserted by `seed.sql`
only when an active account already exists; re-run the seed after registration
if you want those examples. On an existing database, add the registration
phone field once with:

```bash
mysql -u root -p game_store < database/game_store_database/database/migration_user_auth.sql
```

To grant Admin access, register an account and run this command on the server
with the application database environment configured:

```bash
php scripts/promote-admin.php <username>
```

There is no public Admin-registration or privilege-switch route. Log out and
back in after changing a role; API scripts can force a fresh login with
`--reauth`.

To fetch the latest Steam catalog/news data and download game images:

```bash
php storage/fetch_steam_seed.php
mysql -u root -p game_store < storage/seeders.sql
```

The generator writes a repeatable MySQL/MariaDB seeder; it does not execute the
SQL itself. The application uses `games`, `game_tags`, `reviews`, `news`, and
`game_news` from this database. MySQL's `store_carts`, `store_cart_items`,
`store_orders`, and `store_order_items` tables support the existing
session-based cart and checkout UI.

## Cart and order management

The cart is synchronized to MySQL so Admin can review carts across browser
sessions. Each cart is associated with its PHP session and the displayed
customer is the session's current name. Checkout creates a pending demo order
and snapshots the product names and prices; it does not process a real payment.

Cart statuses are `active`, `abandoned`, and `converted`. Checkout changes an
active cart to `converted`; Admin can mark non-converted carts as active or
abandoned. Order statuses are `pending`, `processing`, `completed`, and
`cancelled`. Admin manages both lists at `/admin/orders`. These tables are
included in `database/game_store_database/database/schema.sql` and are also
created on first use for existing MySQL databases.

The Admin catalog and commerce pages (`/admin/products` and `/admin/orders`)
use a standalone layout separate from the Store header and footer.

## Session-cookie API

The Store product/cart pages and Admin product/cart pages load
`public/assets/js/store-cookie-api.js`. Its same-origin requests automatically
send the browser's saved PHP session cookie; cart sync/checkout and Admin CRUD
use the real application endpoints and MySQL-backed helpers. Account login,
registration, profile changes, cart writes, and Admin API mutations use CSRF
tokens. Admin API operations require a database-backed Admin role.

From the browser console on a supported page, the client is available as
`storeCookieApi`:

```js
const products = await storeCookieApi.listAdminProducts();
const created = await storeCookieApi.createProduct({
  name: "Demo game",
  base_price: 50000,
  discount_check: 0,
  tags: ["Indie"],
});
await storeCookieApi.syncCart([{ id: created.products.at(-1).id, qty: 2 }]);
const order = await storeCookieApi.checkout();
await storeCookieApi.updateAdminOrder(order.order_id, "processing");
```

The client also exposes update/delete operations for products and orders, plus
status/delete operations for Admin carts. Checkout still requires a signed-in
session, and Admin changes require Admin permissions.

### Persisted API demo scripts

`scripts/api_demo.py` calls the actual PHP APIs and MySQL-backed handlers. It
keeps a separate PHP session cookie jar per account under
`~/.cache/steamproject/` (directory mode `700`, cookie file mode `600`), outside
the repository. When the saved session is no longer authenticated, the script
calls `POST /api/auth/login` with the session CSRF token and replaces the cookie.
Passwords are prompted without echo
unless `DEMO_PASSWORD` is explicitly provided in the environment.

```bash
cd SteamProject
export API_BASE_URL=http://localhost:8000
export DEMO_USERNAME=my_registered_user
python3 scripts/api_demo.py product --search "counter strike"
python3 scripts/api_demo.py product --search "counter strike" --search "indie"
python3 scripts/api_demo.py cart --game-id 1 --quantity 2
python3 scripts/api_demo.py cart --item 1:2 --item 2:1
python3 scripts/api_demo.py order --game-id 1 --quantity 1
python3 scripts/api_demo.py order --item 1:1 --item 2:3
```

For `cart` and `order`, repeat `--item GAME_ID:QUANTITY` to send several
products in one cart. Each quantity must be 1--99; repeated game IDs are
combined and their total must not exceed 99. The older `--game-id` and
`--quantity` options remain supported. Repeat `--search` to query several
product searches in one run.

To demonstrate Admin writes, set `DEMO_USERNAME` to an account promoted by the
CLI command above. `admin-product` creates or updates the stable “API Demo
Product” record; `admin-order` changes the newest order's status and reads it
back to verify the database change:

```bash
export DEMO_USERNAME=my_admin_user
python3 scripts/api_demo.py --reauth admin-product --price 12345
python3 scripts/api_demo.py admin-order
```

To import the Steam catalog, run:

```bash
API_BASE_URL=http://localhost:8000 
python3 scripts/import_steam_games.py
```

Each command reports the authenticated account and never prints the cookie
value. Set `DEMO_COOKIE_FILE` to use a different local cookie-jar location.
