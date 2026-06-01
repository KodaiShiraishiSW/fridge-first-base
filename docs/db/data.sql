-- =========================================================
-- 冷蔵庫食材レスキューアプリ data.sql
-- 初期データ・サンプルデータ投入用SQL
-- PostgreSQL
-- =========================================================

-- 注意：
-- password_hash は仮の値。
-- 実装時は Spring Boot 側で BCrypt などを使ってハッシュ化した値を入れること。

-- =========================
-- 1. ユーザー初期データ
-- =========================
INSERT INTO users
(name, email, password_hash, profile_image_url)
VALUES
(
    'テストユーザー',
    'test@example.com',
    '$2a$10$exampleHashedPasswordForTrainingOnly',
    '/images/users/default-user.png'
);

-- =========================
-- 2. ユーザー設定初期データ
-- =========================
INSERT INTO user_settings
(user_id, theme, expiration_warning_days, low_stock_threshold, notification_enabled)
VALUES
(
    1,
    'light',
    3,
    1,
    TRUE
);

-- =========================
-- 3. カテゴリ初期データ
-- =========================
INSERT INTO categories (name) VALUES
('野菜'),
('果物'),
('肉'),
('魚'),
('乳製品'),
('卵'),
('パン類'),
('調味料'),
('飲料'),
('その他');

-- =========================
-- 4. 保存場所初期データ
-- =========================
INSERT INTO storage_locations (name) VALUES
('冷蔵庫'),
('冷凍庫'),
('常温'),
('野菜室'),
('その他');

-- =========================
-- 5. アップロードファイルサンプル
-- =========================
INSERT INTO uploaded_files
(user_id, file_name, original_file_name, file_url, file_path, upload_type, content_type, file_size)
VALUES
(
    1,
    'sample_milk.jpg',
    'milk.jpg',
    '/images/ingredients/sample_milk.jpg',
    '/upload/images/ingredients/sample_milk.jpg',
    'ingredient',
    'image/jpeg',
    204800
),
(
    1,
    'sample_roast_vegetables.jpg',
    'roast_vegetables.jpg',
    '/images/recipes/sample_roast_vegetables.jpg',
    '/upload/images/recipes/sample_roast_vegetables.jpg',
    'recipe',
    'image/jpeg',
    307200
);

-- =========================
-- 6. 食材サンプルデータ
-- category_id:
-- 1 野菜
-- 2 果物
-- 3 肉
-- 4 魚
-- 5 乳製品
-- 6 卵
-- 7 パン類
-- 8 調味料
-- 9 飲料
-- 10 その他
--
-- storage_location_id:
-- 1 冷蔵庫
-- 2 冷凍庫
-- 3 常温
-- 4 野菜室
-- 5 その他
-- =========================
INSERT INTO ingredients
(user_id, name, category_id, storage_location_id, quantity, unit, expiration_date, image_url, memo)
VALUES
(1, '牛乳', 5, 1, 1, '本', CURRENT_DATE + INTERVAL '2 days', '/images/ingredients/sample_milk.jpg', '朝食用'),
(1, '卵', 6, 1, 6, '個', CURRENT_DATE + INTERVAL '7 days', NULL, '10個入りの残り'),
(1, '玉ねぎ', 1, 3, 3, '個', CURRENT_DATE + INTERVAL '14 days', NULL, '常温保存'),
(1, 'バナナ', 2, 3, 1, '房', CURRENT_DATE + INTERVAL '1 days', NULL, '早めに食べる'),
(1, '鶏もも肉', 3, 2, 300, 'g', CURRENT_DATE + INTERVAL '10 days', NULL, '冷凍保存'),
(1, '食パン', 7, 3, 0, '袋', CURRENT_DATE - INTERVAL '1 days', NULL, '在庫切れ');

-- =========================
-- 7. 消費ログサンプルデータ
-- =========================
INSERT INTO consumption_logs
(user_id, ingredient_id, consumed_quantity, consumed_date, memo)
VALUES
(1, 1, 1, CURRENT_DATE - INTERVAL '1 days', '朝食で使用'),
(1, 2, 2, CURRENT_DATE - INTERVAL '2 days', '卵焼きで使用'),
(1, 3, 1, CURRENT_DATE - INTERVAL '3 days', 'カレーで使用'),
(1, 4, 1, CURRENT_DATE - INTERVAL '8 days', '朝食で消費');

-- =========================
-- 8. 廃棄ログサンプルデータ
-- =========================
INSERT INTO disposal_logs
(user_id, ingredient_id, disposed_quantity, disposed_date, reason, memo)
VALUES
(1, 6, 1, CURRENT_DATE - INTERVAL '1 days', '消費期限切れ', '期限が切れていたため'),
(1, 4, 1, CURRENT_DATE - INTERVAL '5 days', '傷み', '黒くなっていたため');

-- =========================
-- 9. 食材テンプレートサンプルデータ
-- =========================
INSERT INTO ingredient_templates
(user_id, name, category_id, storage_location_id, default_quantity, unit, image_url, memo)
VALUES
(1, 'たまご', 6, 1, 10, '個', NULL, '冷蔵保存'),
(1, '牛乳', 5, 1, 1, '本', '/images/ingredients/sample_milk.jpg', '開封後は早めに消費'),
(1, '玉ねぎ', 1, 3, 3, '個', NULL, '常温保存'),
(1, 'パン', 7, 3, 1, '袋', NULL, '食パンなど'),
(1, '鶏もも肉', 3, 2, 300, 'g', NULL, '冷凍保存');

-- =========================
-- 10. レシピサンプルデータ
-- =========================
INSERT INTO recipes
(user_id, title, subtitle, description, category, cooking_time_minutes, image_url, memo, is_draft)
VALUES
(
    1,
    '彩り温野菜のハーブロースト',
    '冷蔵庫の整理にもぴったり',
    '冷蔵庫に余りがちな根菜類を中心に、オリーブオイルとハーブで香り豊かに仕上げる一品です。',
    '主菜 / 洋食',
    30,
    '/images/recipes/sample_roast_vegetables.jpg',
    'ハーブは好みで調整してください。',
    FALSE
),
(
    1,
    '卵と牛乳のふわふわオムレツ',
    '朝食におすすめ',
    '卵と牛乳を使った簡単なオムレツです。',
    '朝食 / 洋食',
    15,
    NULL,
    'チーズを入れてもよい。',
    FALSE
),
(
    1,
    '作成途中の野菜スープ',
    '下書きレシピ',
    '野菜を使ったスープの下書きです。',
    '汁物',
    20,
    NULL,
    NULL,
    TRUE
);

-- =========================
-- 11. レシピ使用食材サンプルデータ
-- =========================
INSERT INTO recipe_ingredients
(recipe_id, ingredient_name, required_quantity, unit, display_order)
VALUES
-- 彩り温野菜のハーブロースト
(1, 'じゃがいも', 2, '個', 1),
(1, '人参', 1, '本', 2),
(1, '玉ねぎ', 1, '個', 3),
(1, 'ブロッコリー', 100, 'g', 4),

-- 卵と牛乳のふわふわオムレツ
(2, '卵', 2, '個', 1),
(2, '牛乳', 50, 'ml', 2),
(2, 'バター', 10, 'g', 3),

-- 作成途中の野菜スープ
(3, '玉ねぎ', 1, '個', 1),
(3, '人参', 1, '本', 2);

-- =========================
-- 12. レシピ手順サンプルデータ
-- =========================
INSERT INTO recipe_steps
(recipe_id, step_number, title, instruction)
VALUES
-- 彩り温野菜のハーブロースト
(1, 1, '野菜の下準備', 'じゃがいも、人参、玉ねぎを食べやすい大きさに切ります。'),
(1, 2, '味付け', 'オリーブオイル、塩、ハーブを全体にからめます。'),
(1, 3, '焼く', 'オーブンで20分ほど焼きます。'),

-- 卵と牛乳のふわふわオムレツ
(2, 1, '卵液を作る', '卵と牛乳をよく混ぜます。'),
(2, 2, '焼く', 'フライパンにバターを入れ、卵液を流し入れて焼きます。'),

-- 作成途中の野菜スープ
(3, 1, '野菜を切る', '玉ねぎと人参を薄切りにします。');

-- =========================
-- 13. レシピタグサンプルデータ
-- =========================
INSERT INTO recipe_tags
(recipe_id, name, display_order)
VALUES
(1, '野菜', 1),
(1, '主菜', 2),
(1, '冷蔵庫整理', 3),
(2, '卵', 1),
(2, '朝食', 2),
(2, '時短', 3),
(3, 'スープ', 1),
(3, '下書き', 2);

-- =========================
-- 14. 買い物リストサンプルデータ
-- =========================
INSERT INTO shopping_list_items
(user_id, ingredient_id, recipe_id, name, quantity, unit, is_purchased, source_type, memo)
VALUES
(1, 6, NULL, '食パン', 1, '袋', FALSE, 'ingredient', '在庫切れのため購入'),
(1, NULL, NULL, 'アボカド', 2, '個', FALSE, 'manual', '週末に使う'),
(1, NULL, 1, 'ブロッコリー', 100, 'g', FALSE, 'recipe', 'レシピ用'),
(1, NULL, NULL, 'ヨーグルト', 1, '個', TRUE, 'manual', '購入済み');