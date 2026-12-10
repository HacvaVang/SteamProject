-- Run once on an existing game_store database to associate checkout orders with accounts.
USE game_store;

ALTER TABLE store_orders
  ADD COLUMN account_id BIGINT UNSIGNED NULL AFTER order_id,
  ADD KEY idx_store_orders_account_created (account_id, created_at),
  ADD CONSTRAINT fk_store_orders_account FOREIGN KEY (account_id) REFERENCES users(account_id)
    ON UPDATE CASCADE ON DELETE SET NULL;
