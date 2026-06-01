-- =========================================================
-- 冷蔵庫食材レスキューアプリ schema.sql
-- テーブル作成用SQL
-- PostgreSQL
-- docs/simple-design/04_DB定義書.md 準拠
-- =========================================================

-- 外部キーの依存順に作成する。

-- =========================
-- 1. users
-- =========================
CREATE TABLE users (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 2. categories
-- =========================
CREATE TABLE categories (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  display_order INTEGER NOT NULL DEFAULT 1
);

-- =========================
-- 3. storage_locations
-- =========================
CREATE TABLE storage_locations (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  display_order INTEGER NOT NULL DEFAULT 1
);

-- =========================
-- 4. recipes
-- =========================
CREATE TABLE recipes (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id),
  title VARCHAR(100) NOT NULL,
  description TEXT,
  cooking_time_minutes INTEGER NOT NULL CHECK (cooking_time_minutes > 0),
  image_url TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 5. recipe_ingredients
-- =========================
CREATE TABLE recipe_ingredients (
  id BIGSERIAL PRIMARY KEY,
  recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  quantity NUMERIC(10,2) CHECK (quantity IS NULL OR quantity > 0),
  unit VARCHAR(20),
  display_order INTEGER NOT NULL CHECK (display_order > 0)
);

-- =========================
-- 6. recipe_steps
-- =========================
CREATE TABLE recipe_steps (
  id BIGSERIAL PRIMARY KEY,
  recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
  step_number INTEGER NOT NULL CHECK (step_number > 0),
  instruction TEXT NOT NULL,
  UNIQUE (recipe_id, step_number)
);

-- =========================
-- 7. ingredients
-- =========================
CREATE TABLE ingredients (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id),
  name VARCHAR(100) NOT NULL,
  category_id BIGINT NOT NULL REFERENCES categories(id),
  storage_location_id BIGINT NOT NULL REFERENCES storage_locations(id),
  quantity NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (quantity >= 0),
  unit VARCHAR(20) NOT NULL,
  expiration_date DATE NOT NULL,
  image_url TEXT,
  memo TEXT,
  is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
  deleted_at TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 8. consumption_logs
-- =========================
CREATE TABLE consumption_logs (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id),
  ingredient_id BIGINT NOT NULL REFERENCES ingredients(id),
  quantity NUMERIC(10,2) NOT NULL CHECK (quantity > 0),
  consumed_date DATE NOT NULL,
  memo TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 9. disposal_logs
-- =========================
CREATE TABLE disposal_logs (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id),
  ingredient_id BIGINT NOT NULL REFERENCES ingredients(id),
  quantity NUMERIC(10,2) NOT NULL CHECK (quantity > 0),
  disposed_date DATE NOT NULL,
  reason VARCHAR(100) NOT NULL,
  memo TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 10. shopping_list_items
-- =========================
CREATE TABLE shopping_list_items (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id),
  name VARCHAR(100) NOT NULL,
  quantity NUMERIC(10,2) NOT NULL CHECK (quantity > 0),
  unit VARCHAR(20) NOT NULL,
  is_purchased BOOLEAN NOT NULL DEFAULT FALSE,
  source_type VARCHAR(20) NOT NULL DEFAULT 'manual'
    CHECK (source_type IN ('manual', 'ingredient', 'recipe')),
  source_ingredient_id BIGINT REFERENCES ingredients(id),
  source_recipe_id BIGINT REFERENCES recipes(id),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 11. indexes
-- =========================
CREATE INDEX idx_ingredients_user_id ON ingredients(user_id);
CREATE INDEX idx_ingredients_user_active ON ingredients(user_id, is_deleted);
CREATE INDEX idx_ingredients_expiration_date ON ingredients(expiration_date);
CREATE INDEX idx_consumption_logs_user_date ON consumption_logs(user_id, consumed_date);
CREATE INDEX idx_disposal_logs_user_date ON disposal_logs(user_id, disposed_date);
CREATE INDEX idx_shopping_list_items_user_id ON shopping_list_items(user_id);
