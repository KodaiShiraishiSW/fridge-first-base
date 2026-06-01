-- =========================================================
-- 冷蔵庫食材レスキューアプリ reset.sql
-- DBリセット用SQL
-- PostgreSQL
-- docs/simple-design/04_DB定義書.md 準拠
-- =========================================================

-- 依存関係の逆順に削除する。

DROP TABLE IF EXISTS shopping_list_items;
DROP TABLE IF EXISTS disposal_logs;
DROP TABLE IF EXISTS consumption_logs;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS recipe_steps;
DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS storage_locations;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;
