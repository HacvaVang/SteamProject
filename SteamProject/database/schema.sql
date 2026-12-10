-- Game store + community platform database
-- Target: MariaDB 10.4+ (XAMPP) or MySQL 8.0.16+ / InnoDB / utf8mb4
CREATE DATABASE IF NOT EXISTS game_store
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE game_store;

SET NAMES utf8mb4;

CREATE TABLE roles (
  role_id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_key VARCHAR(30) NOT NULL,
  role_name VARCHAR(60) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (role_id), UNIQUE KEY uq_roles_key (role_key)
) ENGINE=InnoDB;

CREATE TABLE users (
  account_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_id SMALLINT UNSIGNED NOT NULL,
  user_name VARCHAR(50) NOT NULL,
  email VARCHAR(254) NOT NULL,
  phone_number VARCHAR(20) NULL,
  password_hash VARCHAR(255) NOT NULL,
  display_name VARCHAR(80) NULL,
  avatar_media_id BIGINT UNSIGNED NULL,
  bio VARCHAR(500) NULL,
  status ENUM('active','pending','suspended','deleted') NOT NULL DEFAULT 'active',
  email_verified_at DATETIME NULL,
  last_login_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (account_id),
  UNIQUE KEY uq_users_username (user_name),
  UNIQUE KEY uq_users_email (email),
  KEY idx_users_role_status (role_id,status),
  CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(role_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE media (
  media_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  uploaded_by BIGINT UNSIGNED NULL,
  storage_disk VARCHAR(30) NOT NULL DEFAULT 'local',
  storage_path VARCHAR(500) NOT NULL,
  original_name VARCHAR(255) NULL,
  mime_type VARCHAR(100) NOT NULL,
  file_size BIGINT UNSIGNED NOT NULL DEFAULT 0,
  width INT UNSIGNED NULL,
  height INT UNSIGNED NULL,
  alt_text VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (media_id),
  KEY idx_media_uploader (uploaded_by),
  CONSTRAINT fk_media_uploader FOREIGN KEY (uploaded_by) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

ALTER TABLE users ADD CONSTRAINT fk_users_avatar FOREIGN KEY (avatar_media_id)
  REFERENCES media(media_id) ON UPDATE CASCADE ON DELETE SET NULL;

CREATE TABLE games (
  game_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  steam_app_id BIGINT UNSIGNED NULL,
  name VARCHAR(180) NOT NULL,
  slug VARCHAR(200) NULL,
  description TEXT NULL,
  image_url VARCHAR(500) NULL,
  base_price BIGINT UNSIGNED NOT NULL DEFAULT 0,
  final_price BIGINT UNSIGNED NOT NULL DEFAULT 0,
  discount_check TINYINT(1) NOT NULL DEFAULT 0,
  currency CHAR(3) NOT NULL DEFAULT 'VND',
  release_date DATE NULL,
  developer VARCHAR(180) NULL,
  publisher VARCHAR(180) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (game_id),
  UNIQUE KEY uq_games_steam_app (steam_app_id),
  UNIQUE KEY uq_games_slug (slug),
  KEY idx_games_active_name (is_active,name),
  CONSTRAINT chk_games_prices CHECK (final_price <= base_price OR base_price = 0)
) ENGINE=InnoDB;

CREATE TABLE categories (
  category_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  parent_id INT UNSIGNED NULL,
  name VARCHAR(100) NOT NULL,
  slug VARCHAR(120) NOT NULL,
  description VARCHAR(500) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (category_id), UNIQUE KEY uq_categories_slug (slug),
  KEY idx_categories_parent (parent_id),
  CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id) REFERENCES categories(category_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE product_categories (
  game_id BIGINT UNSIGNED NOT NULL,
  category_id INT UNSIGNED NOT NULL,
  PRIMARY KEY (game_id,category_id),
  CONSTRAINT fk_pc_game FOREIGN KEY (game_id) REFERENCES games(game_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_pc_category FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- Retains the simple (game_id, tag) shape used by the current catalog helper.
CREATE TABLE game_tags (
  game_id BIGINT UNSIGNED NOT NULL,
  tag VARCHAR(80) NOT NULL,
  PRIMARY KEY (game_id,tag), KEY idx_game_tags_tag (tag),
  CONSTRAINT fk_game_tags_game FOREIGN KEY (game_id) REFERENCES games(game_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE reviews (
  review_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  game_id BIGINT UNSIGNED NOT NULL,
  rating_score TINYINT UNSIGNED NOT NULL,
  comment TEXT NULL,
  is_recommended TINYINT(1) NULL,
  hours_played DECIMAL(8,1) NULL,
  helpful_count INT UNSIGNED NOT NULL DEFAULT 0,
  status ENUM('published','hidden','removed') NOT NULL DEFAULT 'published',
  date_posted DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (review_id),
  UNIQUE KEY uq_review_user_game (account_id,game_id),
  KEY idx_reviews_game_date (game_id,date_posted),
  CONSTRAINT chk_review_rating CHECK (rating_score BETWEEN 1 AND 5),
  CONSTRAINT fk_reviews_user FOREIGN KEY (account_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_reviews_game FOREIGN KEY (game_id) REFERENCES games(game_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Existing product announcements / promotions; distinct from editorial articles.
CREATE TABLE news (
  news_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(180) NOT NULL,
  duration SMALLINT UNSIGNED NULL,
  date_start DATETIME NOT NULL,
  date_end DATETIME NULL,
  description TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (news_id), KEY idx_news_dates (date_start,date_end)
) ENGINE=InnoDB;

CREATE TABLE game_news (
  game_id BIGINT UNSIGNED NOT NULL,
  news_id BIGINT UNSIGNED NOT NULL,
  pct_discounted DECIMAL(5,2) NOT NULL DEFAULT 0,
  PRIMARY KEY (game_id,news_id),
  CONSTRAINT chk_game_news_discount CHECK (pct_discounted BETWEEN 0 AND 100),
  CONSTRAINT fk_game_news_game FOREIGN KEY (game_id) REFERENCES games(game_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_game_news_news FOREIGN KEY (news_id) REFERENCES news(news_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE wishlist_items (
  account_id BIGINT UNSIGNED NOT NULL,
  game_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (account_id,game_id),
  CONSTRAINT fk_wishlist_user FOREIGN KEY (account_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_wishlist_game FOREIGN KEY (game_id) REFERENCES games(game_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE carts (
  cart_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  status ENUM('active','converted','abandoned') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (cart_id), KEY idx_carts_user_status (account_id,status),
  CONSTRAINT fk_carts_user FOREIGN KEY (account_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE cart_items (
  cart_item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  cart_id BIGINT UNSIGNED NOT NULL,
  game_id BIGINT UNSIGNED NOT NULL,
  quantity SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  unit_price BIGINT UNSIGNED NOT NULL,
  added_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (cart_item_id), UNIQUE KEY uq_cart_game (cart_id,game_id),
  CONSTRAINT chk_cart_quantity CHECK (quantity > 0),
  CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_id) REFERENCES carts(cart_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_cart_items_game FOREIGN KEY (game_id) REFERENCES games(game_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE orders (
  order_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NOT NULL,
  order_number VARCHAR(40) NOT NULL,
  status ENUM('pending','paid','processing','completed','cancelled','refunded') NOT NULL DEFAULT 'pending',
  subtotal BIGINT UNSIGNED NOT NULL DEFAULT 0,
  discount_total BIGINT UNSIGNED NOT NULL DEFAULT 0,
  grand_total BIGINT UNSIGNED NOT NULL DEFAULT 0,
  currency CHAR(3) NOT NULL DEFAULT 'VND',
  billing_name VARCHAR(120) NULL,
  billing_email VARCHAR(254) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (order_id), UNIQUE KEY uq_orders_number (order_number),
  KEY idx_orders_user_date (account_id,created_at),
  CONSTRAINT fk_orders_user FOREIGN KEY (account_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE order_items (
  order_item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  game_id BIGINT UNSIGNED NOT NULL,
  product_name_snapshot VARCHAR(180) NOT NULL,
  unit_price BIGINT UNSIGNED NOT NULL,
  quantity SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  line_total BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (order_item_id), KEY idx_order_items_order (order_id),
  CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_order_items_game FOREIGN KEY (game_id) REFERENCES games(game_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE payments (
  payment_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  provider VARCHAR(50) NOT NULL,
  provider_reference VARCHAR(150) NULL,
  amount BIGINT UNSIGNED NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'VND',
  status ENUM('initiated','pending','succeeded','failed','refunded') NOT NULL DEFAULT 'initiated',
  paid_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (payment_id), UNIQUE KEY uq_payment_provider_ref (provider,provider_reference),
  KEY idx_payments_order (order_id),
  CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(order_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Session-based cart and checkout records used by the current Store/Admin UI.
CREATE TABLE store_orders (
  order_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id BIGINT UNSIGNED NULL,
  session_key VARCHAR(128) NOT NULL,
  customer_name VARCHAR(120) NOT NULL DEFAULT 'Guest',
  status ENUM('pending','processing','completed','cancelled') NOT NULL DEFAULT 'pending',
  total_price BIGINT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (order_id),
  KEY idx_store_orders_status_created (status,created_at),
  KEY idx_store_orders_account_created (account_id,created_at),
  CONSTRAINT fk_store_orders_account FOREIGN KEY (account_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE store_carts (
  cart_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  session_key VARCHAR(128) NOT NULL,
  customer_name VARCHAR(120) NOT NULL DEFAULT 'Guest',
  status ENUM('active','abandoned','converted') NOT NULL DEFAULT 'active',
  converted_order_id BIGINT UNSIGNED NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (cart_id),
  KEY idx_store_carts_session_status (session_key,status,cart_id),
  KEY idx_store_carts_status_updated (status,updated_at),
  KEY idx_store_carts_converted_order (converted_order_id),
  CONSTRAINT fk_store_carts_order FOREIGN KEY (converted_order_id) REFERENCES store_orders(order_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE store_cart_items (
  cart_id BIGINT UNSIGNED NOT NULL,
  game_id BIGINT UNSIGNED NOT NULL,
  quantity SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (cart_id,game_id),
  CONSTRAINT chk_store_cart_items_quantity CHECK (quantity > 0),
  CONSTRAINT fk_store_cart_items_cart FOREIGN KEY (cart_id) REFERENCES store_carts(cart_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_store_cart_items_game FOREIGN KEY (game_id) REFERENCES games(game_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE store_order_items (
  order_item_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  game_id BIGINT UNSIGNED NOT NULL,
  game_name VARCHAR(180) NOT NULL,
  unit_price BIGINT UNSIGNED NOT NULL,
  quantity SMALLINT UNSIGNED NOT NULL,
  line_total BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (order_item_id),
  KEY idx_store_order_items_order (order_id),
  CONSTRAINT chk_store_order_items_quantity CHECK (quantity > 0),
  CONSTRAINT fk_store_order_items_order FOREIGN KEY (order_id) REFERENCES store_orders(order_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE news_categories (
  category_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  slug VARCHAR(120) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (category_id), UNIQUE KEY uq_news_categories_slug (slug)
) ENGINE=InnoDB;

-- Editorial CMS articles. Every article belongs to exactly one product.
CREATE TABLE product_news (
  article_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  game_id BIGINT UNSIGNED NOT NULL,
  category_id INT UNSIGNED NOT NULL,
  author_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(150) NOT NULL,
  slug VARCHAR(120) NOT NULL,
  excerpt VARCHAR(300) NOT NULL,
  content LONGTEXT NOT NULL,
  status ENUM('draft','published','archived') NOT NULL DEFAULT 'draft',
  thumbnail_media_id BIGINT UNSIGNED NULL,
  thumbnail_url VARCHAR(500) NULL,
  published_at DATETIME NULL,
  meta_title VARCHAR(70) NULL,
  meta_description VARCHAR(160) NULL,
  keywords VARCHAR(500) NULL,
  view_count BIGINT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (article_id),
  UNIQUE KEY uq_product_news_slug (slug),
  KEY idx_product_news_game_status_date (game_id,status,published_at),
  KEY idx_product_news_category (category_id),
  KEY idx_product_news_author (author_id),
  CONSTRAINT fk_product_news_game FOREIGN KEY (game_id) REFERENCES games(game_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_product_news_category FOREIGN KEY (category_id) REFERENCES news_categories(category_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_product_news_author FOREIGN KEY (author_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_product_news_media FOREIGN KEY (thumbnail_media_id) REFERENCES media(media_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE product_news_comments (
  comment_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  article_id BIGINT UNSIGNED NOT NULL,
  account_id BIGINT UNSIGNED NULL,
  guest_name VARCHAR(80) NULL,
  content VARCHAR(2000) NOT NULL,
  status ENUM('pending','approved','hidden','removed') NOT NULL DEFAULT 'pending',
  parent_comment_id BIGINT UNSIGNED NULL,
  moderated_by BIGINT UNSIGNED NULL,
  moderated_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (comment_id),
  KEY idx_pnc_article_status_date (article_id,status,created_at),
  KEY idx_pnc_account (account_id),
  CONSTRAINT fk_pnc_article FOREIGN KEY (article_id) REFERENCES product_news(article_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_pnc_user FOREIGN KEY (account_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_pnc_parent FOREIGN KEY (parent_comment_id) REFERENCES product_news_comments(comment_id)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_pnc_moderator FOREIGN KEY (moderated_by) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE community_posts (
  post_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  game_id BIGINT UNSIGNED NOT NULL,
  account_id BIGINT UNSIGNED NOT NULL,
  post_type ENUM('Discussion','Artwork','Screenshot','Video','Guide') NOT NULL,
  title VARCHAR(150) NOT NULL,
  body LONGTEXT NOT NULL,
  guide_category VARCHAR(80) NULL,
  sub_category VARCHAR(80) NULL,
  media_id BIGINT UNSIGNED NULL,
  external_video_url VARCHAR(500) NULL,
  is_pinned TINYINT(1) NOT NULL DEFAULT 0,
  status ENUM('published','pending','hidden','removed') NOT NULL DEFAULT 'published',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (post_id),
  KEY idx_community_game_type_status_date (game_id,post_type,status,created_at),
  KEY idx_community_author (account_id),
  CONSTRAINT fk_community_game FOREIGN KEY (game_id) REFERENCES games(game_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_community_user FOREIGN KEY (account_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_community_media FOREIGN KEY (media_id) REFERENCES media(media_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE community_post_comments (
  comment_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  post_id BIGINT UNSIGNED NOT NULL,
  account_id BIGINT UNSIGNED NOT NULL,
  parent_comment_id BIGINT UNSIGNED NULL,
  content VARCHAR(2000) NOT NULL,
  status ENUM('published','pending','hidden','removed') NOT NULL DEFAULT 'published',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (comment_id), KEY idx_cpc_post_date (post_id,status,created_at),
  CONSTRAINT fk_cpc_post FOREIGN KEY (post_id) REFERENCES community_posts(post_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_cpc_user FOREIGN KEY (account_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_cpc_parent FOREIGN KEY (parent_comment_id) REFERENCES community_post_comments(comment_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE post_reactions (
  account_id BIGINT UNSIGNED NOT NULL,
  post_id BIGINT UNSIGNED NOT NULL,
  reaction ENUM('like','helpful','funny') NOT NULL DEFAULT 'like',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (account_id,post_id,reaction),
  CONSTRAINT fk_reactions_user FOREIGN KEY (account_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_reactions_post FOREIGN KEY (post_id) REFERENCES community_posts(post_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE comment_reports (
  report_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  comment_type ENUM('article','community') NOT NULL,
  comment_id BIGINT UNSIGNED NOT NULL,
  reporter_id BIGINT UNSIGNED NOT NULL,
  reason VARCHAR(500) NOT NULL,
  status ENUM('open','reviewed','dismissed','actioned') NOT NULL DEFAULT 'open',
  reviewed_by BIGINT UNSIGNED NULL,
  reviewed_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (report_id),
  KEY idx_reports_status_date (status,created_at),
  KEY idx_reports_comment (comment_type,comment_id),
  CONSTRAINT fk_reports_reporter FOREIGN KEY (reporter_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_reports_reviewer FOREIGN KEY (reviewed_by) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

INSERT INTO roles (role_key,role_name) VALUES
  ('admin','Administrator'),
  ('user','Member')
ON DUPLICATE KEY UPDATE role_name = VALUES(role_name);

INSERT INTO news_categories (name,slug) VALUES
  ('Cập nhật','cap-nhat'),
  ('Sự kiện','su-kien'),
  ('Cộng đồng','cong-dong'),
  ('Bảo trì','bao-tri'),
  ('Hướng dẫn','huong-dan')
ON DUPLICATE KEY UPDATE name = VALUES(name);

CREATE TABLE faq_articles (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  title VARCHAR(150) NOT NULL,
  category VARCHAR(100) NOT NULL,
  body_json LONGTEXT NOT NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_faq_articles_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE qa_questions (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  title VARCHAR(150) NOT NULL,
  body TEXT NOT NULL,
  author VARCHAR(100) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  views INT NOT NULL DEFAULT 0,
  votes INT NOT NULL DEFAULT 0,
  tags_json TEXT NOT NULL,
  status ENUM('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  PRIMARY KEY (id),
  KEY idx_qa_questions_status_created (status, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE qa_answers (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  question_id INT UNSIGNED NOT NULL,
  body TEXT NOT NULL,
  author VARCHAR(100) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  votes INT NOT NULL DEFAULT 0,
  accepted TINYINT(1) NOT NULL DEFAULT 0,
  status ENUM('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  PRIMARY KEY (id),
  KEY idx_qa_answers_question (question_id),
  KEY idx_qa_answers_status (status),
  CONSTRAINT fk_qa_answers_question FOREIGN KEY (question_id) REFERENCES qa_questions(id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE about_page_content (
  id TINYINT UNSIGNED NOT NULL,
  stats_json LONGTEXT NOT NULL,
  features_json LONGTEXT NOT NULL,
  team_json LONGTEXT NOT NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT chk_about_page_content_singleton CHECK (id = 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE site_content_settings (
    setting_key VARCHAR(64) NOT NULL PRIMARY KEY,
    setting_value TEXT NOT NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE site_contact_messages (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(254) NOT NULL,
    phone VARCHAR(15) NOT NULL DEFAULT '',
    subject VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    status ENUM('unread','read','replied') NOT NULL DEFAULT 'unread',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_contact_status_date (status, created_at),
    INDEX idx_contact_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;