-- =========================================================
-- 冷蔵庫食材レスキューアプリ reset.sql
-- DBリセット用SQL
-- PostgreSQL
-- =========================================================

-- 外部キー制約があるため、子テーブルから順に削除する。

DROP TABLE IF EXISTS shopping_list_items;
DROP TABLE IF EXISTS recipe_tags;
DROP TABLE IF EXISTS recipe_steps;
DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS ingredient_templates;
DROP TABLE IF EXISTS disposal_logs;
DROP TABLE IF EXISTS consumption_logs;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS storage_locations;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS uploaded_files;
DROP TABLE IF EXISTS token_blacklist;
DROP TABLE IF EXISTS user_settings;
DROP TABLE IF EXISTS users;