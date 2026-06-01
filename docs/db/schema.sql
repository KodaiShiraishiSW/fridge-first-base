-- =========================================================
-- 冷蔵庫食材レスキューアプリ schema.sql
-- テーブル作成用SQL
-- PostgreSQL
-- =========================================================

-- =========================
-- 1. users
-- =========================
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    profile_image_url TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 2. user_settings
-- =========================
CREATE TABLE user_settings (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    theme VARCHAR(20) NOT NULL DEFAULT 'light',
    expiration_warning_days INTEGER NOT NULL DEFAULT 3,
    low_stock_threshold NUMERIC(10,2) NOT NULL DEFAULT 1,
    notification_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_user_settings_theme CHECK (theme IN ('light', 'dark')),
    CONSTRAINT chk_expiration_warning_days CHECK (expiration_warning_days >= 0),
    CONSTRAINT chk_low_stock_threshold CHECK (low_stock_threshold >= 0)
);

-- =========================
-- 3. token_blacklist
-- =========================
CREATE TABLE token_blacklist (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 4. uploaded_files
-- =========================
CREATE TABLE uploaded_files (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    file_name VARCHAR(255) NOT NULL UNIQUE,
    original_file_name VARCHAR(255) NOT NULL,
    file_url TEXT NOT NULL,
    file_path TEXT NOT NULL,
    upload_type VARCHAR(30) NOT NULL,
    content_type VARCHAR(100) NOT NULL,
    file_size BIGINT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_upload_type CHECK (upload_type IN ('ingredient', 'recipe', 'user')),
    CONSTRAINT chk_file_size CHECK (file_size > 0)
);

-- =========================
-- 5. categories
-- =========================
CREATE TABLE categories (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 6. storage_locations
-- =========================
CREATE TABLE storage_locations (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================
-- 7. ingredients
-- =========================
CREATE TABLE ingredients (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    category_id BIGINT REFERENCES categories(id),
    storage_location_id BIGINT REFERENCES storage_locations(id),
    quantity NUMERIC(10,2) NOT NULL DEFAULT 0,
    unit VARCHAR(20) NOT NULL DEFAULT '個',
    expiration_date DATE,
    image_url TEXT,
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_ingredients_quantity CHECK (quantity >= 0)
);

-- =========================
-- 8. consumption_logs
-- =========================
CREATE TABLE consumption_logs (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    ingredient_id BIGINT NOT NULL REFERENCES ingredients(id) ON DELETE CASCADE,
    consumed_quantity NUMERIC(10,2) NOT NULL,
    consumed_date DATE NOT NULL DEFAULT CURRENT_DATE,
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_consumed_quantity CHECK (consumed_quantity > 0)
);

-- =========================
-- 9. disposal_logs
-- =========================
CREATE TABLE disposal_logs (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    ingredient_id BIGINT NOT NULL REFERENCES ingredients(id) ON DELETE CASCADE,
    disposed_quantity NUMERIC(10,2) NOT NULL,
    disposed_date DATE NOT NULL DEFAULT CURRENT_DATE,
    reason VARCHAR(255),
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_disposed_quantity CHECK (disposed_quantity > 0)
);

-- =========================
-- 10. ingredient_templates
-- =========================
CREATE TABLE ingredient_templates (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    category_id BIGINT REFERENCES categories(id),
    storage_location_id BIGINT REFERENCES storage_locations(id),
    default_quantity NUMERIC(10,2) DEFAULT 1,
    unit VARCHAR(20) DEFAULT '個',
    image_url TEXT,
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_template_quantity CHECK (
        default_quantity IS NULL OR default_quantity >= 0
    )
);

-- =========================
-- 11. recipes
-- =========================
CREATE TABLE recipes (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(100) NOT NULL,
    subtitle VARCHAR(255),
    description TEXT,
    category VARCHAR(100),
    cooking_time_minutes INTEGER,
    image_url TEXT,
    memo TEXT,
    is_draft BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_cooking_time CHECK (
        cooking_time_minutes IS NULL OR cooking_time_minutes > 0
    )
);

-- =========================
-- 12. recipe_ingredients
-- =========================
CREATE TABLE recipe_ingredients (
    id BIGSERIAL PRIMARY KEY,
    recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    ingredient_name VARCHAR(100) NOT NULL,
    required_quantity NUMERIC(10,2),
    unit VARCHAR(20),
    display_order INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT chk_required_quantity CHECK (
        required_quantity IS NULL OR required_quantity > 0
    ),
    CONSTRAINT chk_recipe_ingredient_order CHECK (display_order > 0)
);

-- =========================
-- 13. recipe_steps
-- =========================
CREATE TABLE recipe_steps (
    id BIGSERIAL PRIMARY KEY,
    recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    step_number INTEGER NOT NULL,
    title VARCHAR(100),
    instruction TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_recipe_step UNIQUE (recipe_id, step_number),
    CONSTRAINT chk_step_number CHECK (step_number > 0)
);

-- =========================
-- 14. recipe_tags
-- =========================
CREATE TABLE recipe_tags (
    id BIGSERIAL PRIMARY KEY,
    recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,
    display_order INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT chk_recipe_tag_order CHECK (display_order > 0)
);

-- =========================
-- 15. shopping_list_items
-- =========================
CREATE TABLE shopping_list_items (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    ingredient_id BIGINT REFERENCES ingredients(id),
    recipe_id BIGINT REFERENCES recipes(id),
    name VARCHAR(100) NOT NULL,
    quantity NUMERIC(10,2) DEFAULT 1,
    unit VARCHAR(20) DEFAULT '個',
    is_purchased BOOLEAN NOT NULL DEFAULT FALSE,
    source_type VARCHAR(30) NOT NULL DEFAULT 'manual',
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_shopping_quantity CHECK (
        quantity IS NULL OR quantity > 0
    ),
    CONSTRAINT chk_shopping_source_type CHECK (
        source_type IN ('manual', 'ingredient', 'recipe')
    )
);