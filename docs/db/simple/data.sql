-- =========================================================
-- 冷蔵庫食材レスキューアプリ data.sql
-- 初期データ投入用SQL
-- PostgreSQL
-- docs/simple-design/04_DB定義書.md 準拠
-- =========================================================

-- =========================
-- 1. categories
-- =========================
INSERT INTO categories (id, name, display_order) VALUES
(1, '野菜', 1),
(2, '乳製品・卵', 2),
(3, '肉・魚', 3),
(4, '主食', 4),
(5, '調味料', 5),
(6, 'その他', 6);

SELECT setval(pg_get_serial_sequence('categories', 'id'), (SELECT MAX(id) FROM categories));

-- =========================
-- 2. storage_locations
-- =========================
INSERT INTO storage_locations (id, name, display_order) VALUES
(1, '冷蔵庫', 1),
(2, '冷凍庫', 2),
(3, '常温', 3);

SELECT setval(pg_get_serial_sequence('storage_locations', 'id'), (SELECT MAX(id) FROM storage_locations));

-- =========================
-- 3. recipes
-- =========================
INSERT INTO recipes (id, user_id, title, description, cooking_time_minutes, image_url) VALUES
(1, NULL, '彩り温野菜のハーブロースト', NULL, 30, NULL),
(2, NULL, '鶏むね肉のグリル', NULL, 25, NULL),
(3, NULL, '冬野菜のスープ', NULL, 40, NULL);

SELECT setval(pg_get_serial_sequence('recipes', 'id'), (SELECT MAX(id) FROM recipes));

-- =========================
-- 4. recipe_ingredients
-- =========================
INSERT INTO recipe_ingredients (recipe_id, name, quantity, unit, display_order) VALUES
(1, 'じゃがいも', 2, '個', 1),
(1, 'にんじん', 1, '本', 2),
(1, 'オリーブオイル', 1, '大さじ', 3),
(2, '鶏むね肉', 300, 'g', 1),
(2, '塩', 1, '少々', 2),
(3, 'キャベツ', 0.25, '個', 1),
(3, '玉ねぎ', 1, '個', 2);

-- =========================
-- 5. recipe_steps
-- =========================
INSERT INTO recipe_steps (recipe_id, step_number, instruction) VALUES
(1, 1, '野菜を一口大に切ります。'),
(1, 2, 'オリーブオイルと塩をからめます。'),
(1, 3, 'オーブンで焼き色がつくまで焼きます。'),
(2, 1, '鶏むね肉に塩をふります。'),
(2, 2, 'フライパンで両面を焼きます。'),
(3, 1, '野菜を食べやすい大きさに切ります。'),
(3, 2, '鍋で煮込み、塩で味を整えます。');
