# 冷蔵庫食材レスキューアプリ DB定義書

## 目次

- [1. 目的](#1-purpose)
- [2. DB設計方針](#2-policy)
- [3. 実装フェーズ](#3-phases)
- [4. MVPテーブル一覧](#4-mvp-tables)
- [5. users](#5-users)
- [6. categories](#6-categories)
- [7. storage_locations](#7-storage-locations)
- [8. ingredients](#8-ingredients)
- [9. consumption_logs](#9-consumption-logs)
- [10. disposal_logs](#10-disposal-logs)
- [11. shopping_list_items](#11-shopping-list-items)
- [12. recipes](#12-recipes)
- [13. recipe_ingredients](#13-recipe-ingredients)
- [14. recipe_steps](#14-recipe-steps)
- [15. リレーション](#15-relations)
- [16. 初期データ](#16-seed)
- [17. MVP CREATE TABLE文](#17-create-table)
- [18. MVP DROP TABLE文](#18-drop-table)
- [19. 拡張テーブル](#19-extension-tables)
- [20. 拡張手順](#20-extension-steps)

<a id="1-purpose"></a>
## 1. 目的

本書は、冷蔵庫食材レスキューアプリのDB設計を定義する。

MVP実装時点では必要最小限のテーブルだけを作成し、機能拡張時に追加テーブルやカラムを段階的に増やす。

<a id="2-policy"></a>
## 2. DB設計方針

| 項目 | 方針 |
|---|---|
| DB | PostgreSQL |
| 主キー | 各テーブルに `id` を持つ |
| 日時 | `created_at`, `updated_at` を使用する |
| ユーザー分離 | ユーザー所有データは `user_id` で分離する |
| 食材削除 | 履歴を残すため、食材は論理削除する |
| 画像 | MVPではアップロード管理しない。`image_url` は任意文字列 |
| 設定 | MVPでは `user_settings` を持たない |
| レシピ | MVPでは閲覧用データとして扱う |

<a id="3-phases"></a>
## 3. 実装フェーズ

| フェーズ | DB変更 |
|---|---|
| Phase 1 | MVPテーブル作成 |
| Phase 2 | `uploaded_files`, `ingredient_templates` 追加 |
| Phase 3 | レシピ登録・編集用カラム、必要なら `recipe_tags` 追加 |
| Phase 4 | `user_settings` 追加 |
| Phase 5 | 集計用インデックス追加、必要ならビュー追加 |

<a id="4-mvp-tables"></a>
## 4. MVPテーブル一覧

| No | テーブル | 用途 | 優先度 |
|---:|---|---|---|
| 1 | users | ログインユーザー | A |
| 2 | categories | 食材カテゴリ | A |
| 3 | storage_locations | 保存場所 | A |
| 4 | ingredients | 食材在庫 | A |
| 5 | consumption_logs | 消費履歴 | A |
| 6 | disposal_logs | 廃棄履歴 | A |
| 7 | shopping_list_items | 買い物リスト | A |
| 8 | recipes | レシピ本体 | A |
| 9 | recipe_ingredients | レシピ材料 | A |
| 10 | recipe_steps | レシピ手順 | A |

<a id="5-users"></a>
## 5. users

| No | カラム | 型 | 必須 | 制約 | 内容 |
|---:|---|---|---|---|---|
| 1 | id | BIGSERIAL | ○ | PK | ユーザーID |
| 2 | name | VARCHAR(100) | ○ |  | 表示名 |
| 3 | email | VARCHAR(255) | ○ | UNIQUE | ログインID |
| 4 | password_hash | VARCHAR(255) | ○ |  | BCryptハッシュ |
| 5 | created_at | TIMESTAMP | ○ | DEFAULT CURRENT_TIMESTAMP | 作成日時 |
| 6 | updated_at | TIMESTAMP | ○ | DEFAULT CURRENT_TIMESTAMP | 更新日時 |

<a id="6-categories"></a>
## 6. categories

| No | カラム | 型 | 必須 | 制約 | 内容 |
|---:|---|---|---|---|---|
| 1 | id | BIGSERIAL | ○ | PK | カテゴリID |
| 2 | name | VARCHAR(100) | ○ | UNIQUE | カテゴリ名 |
| 3 | display_order | INTEGER | ○ | DEFAULT 1 | 表示順 |

<a id="7-storage-locations"></a>
## 7. storage_locations

| No | カラム | 型 | 必須 | 制約 | 内容 |
|---:|---|---|---|---|---|
| 1 | id | BIGSERIAL | ○ | PK | 保存場所ID |
| 2 | name | VARCHAR(100) | ○ | UNIQUE | 保存場所名 |
| 3 | display_order | INTEGER | ○ | DEFAULT 1 | 表示順 |

<a id="8-ingredients"></a>
## 8. ingredients

| No | カラム | 型 | 必須 | 制約 | 内容 |
|---:|---|---|---|---|---|
| 1 | id | BIGSERIAL | ○ | PK | 食材ID |
| 2 | user_id | BIGINT | ○ | FK users(id) | 所有ユーザー |
| 3 | name | VARCHAR(100) | ○ |  | 食材名 |
| 4 | category_id | BIGINT | ○ | FK categories(id) | カテゴリ |
| 5 | storage_location_id | BIGINT | ○ | FK storage_locations(id) | 保存場所 |
| 6 | quantity | NUMERIC(10,2) | ○ | CHECK quantity >= 0 | 在庫数 |
| 7 | unit | VARCHAR(20) | ○ |  | 単位 |
| 8 | expiration_date | DATE | ○ |  | 賞味期限 |
| 9 | image_url | TEXT |  |  | 画像URL |
| 10 | memo | TEXT |  |  | メモ |
| 11 | is_deleted | BOOLEAN | ○ | DEFAULT FALSE | 論理削除フラグ |
| 12 | deleted_at | TIMESTAMP |  |  | 削除日時 |
| 13 | created_at | TIMESTAMP | ○ | DEFAULT CURRENT_TIMESTAMP | 作成日時 |
| 14 | updated_at | TIMESTAMP | ○ | DEFAULT CURRENT_TIMESTAMP | 更新日時 |

補足:

- 期限状態はDBに保存せず、APIレスポンスで計算する。
- 期限警告はMVPでは「今日から3日以内」とする。
- 食材削除時は `is_deleted = TRUE`、`deleted_at = CURRENT_TIMESTAMP` に更新する。

<a id="9-consumption-logs"></a>
## 9. consumption_logs

| No | カラム | 型 | 必須 | 制約 | 内容 |
|---:|---|---|---|---|---|
| 1 | id | BIGSERIAL | ○ | PK | 消費ログID |
| 2 | user_id | BIGINT | ○ | FK users(id) | 所有ユーザー |
| 3 | ingredient_id | BIGINT | ○ | FK ingredients(id) | 対象食材 |
| 4 | ingredient_name | VARCHAR(100) | ○ |  | 登録時点の食材名 |
| 5 | unit | VARCHAR(20) | ○ |  | 登録時点の単位 |
| 6 | quantity | NUMERIC(10,2) | ○ | CHECK quantity > 0 | 消費数 |
| 7 | consumed_date | DATE | ○ |  | 消費日 |
| 8 | memo | TEXT |  |  | メモ |
| 9 | created_at | TIMESTAMP | ○ | DEFAULT CURRENT_TIMESTAMP | 作成日時 |

食材が論理削除されても消費履歴は残す。
食材名と単位はログ登録時にスナップショット保存し、食材名や単位を後から編集しても過去履歴の表示は変えない。

<a id="10-disposal-logs"></a>
## 10. disposal_logs

| No | カラム | 型 | 必須 | 制約 | 内容 |
|---:|---|---|---|---|---|
| 1 | id | BIGSERIAL | ○ | PK | 廃棄ログID |
| 2 | user_id | BIGINT | ○ | FK users(id) | 所有ユーザー |
| 3 | ingredient_id | BIGINT | ○ | FK ingredients(id) | 対象食材 |
| 4 | ingredient_name | VARCHAR(100) | ○ |  | 登録時点の食材名 |
| 5 | unit | VARCHAR(20) | ○ |  | 登録時点の単位 |
| 6 | quantity | NUMERIC(10,2) | ○ | CHECK quantity > 0 | 廃棄数 |
| 7 | disposed_date | DATE | ○ |  | 廃棄日 |
| 8 | reason | VARCHAR(100) | ○ |  | 廃棄理由 |
| 9 | memo | TEXT |  |  | メモ |
| 10 | created_at | TIMESTAMP | ○ | DEFAULT CURRENT_TIMESTAMP | 作成日時 |

食材が論理削除されても廃棄履歴は残す。
食材名と単位はログ登録時にスナップショット保存し、食材名や単位を後から編集しても過去履歴の表示は変えない。

<a id="11-shopping-list-items"></a>
## 11. shopping_list_items

| No | カラム | 型 | 必須 | 制約 | 内容 |
|---:|---|---|---|---|---|
| 1 | id | BIGSERIAL | ○ | PK | 買い物リストID |
| 2 | user_id | BIGINT | ○ | FK users(id) | 所有ユーザー |
| 3 | name | VARCHAR(100) | ○ |  | 食材名 |
| 4 | quantity | NUMERIC(10,2) | ○ | CHECK quantity > 0 | 必要数 |
| 5 | unit | VARCHAR(20) | ○ |  | 単位 |
| 6 | is_purchased | BOOLEAN | ○ | DEFAULT FALSE | 購入済み |
| 7 | source_type | VARCHAR(20) | ○ | CHECK source_type IN ('manual','ingredient','recipe') | 追加元 |
| 8 | source_ingredient_id | BIGINT |  | FK ingredients(id) | 食材由来 |
| 9 | source_recipe_id | BIGINT |  | FK recipes(id) | レシピ由来 |
| 10 | created_at | TIMESTAMP | ○ | DEFAULT CURRENT_TIMESTAMP | 作成日時 |
| 11 | updated_at | TIMESTAMP | ○ | DEFAULT CURRENT_TIMESTAMP | 更新日時 |

MVPでは `source_type = 'manual'` を基本とする。

<a id="12-recipes"></a>
## 12. recipes

| No | カラム | 型 | 必須 | 制約 | 内容 |
|---:|---|---|---|---|---|
| 1 | id | BIGSERIAL | ○ | PK | レシピID |
| 2 | user_id | BIGINT |  | FK users(id) | ユーザー作成レシピ。初期レシピはNULL |
| 3 | title | VARCHAR(100) | ○ |  | レシピ名 |
| 4 | description | TEXT |  |  | 説明 |
| 5 | cooking_time_minutes | INTEGER | ○ | CHECK cooking_time_minutes > 0 | 調理時間 |
| 6 | image_url | TEXT |  |  | 画像URL |
| 7 | is_public | BOOLEAN | ○ | DEFAULT TRUE | 公開レシピか |
| 8 | created_at | TIMESTAMP | ○ | DEFAULT CURRENT_TIMESTAMP | 作成日時 |
| 9 | updated_at | TIMESTAMP | ○ | DEFAULT CURRENT_TIMESTAMP | 更新日時 |

MVPでは `is_public = TRUE` の初期レシピを閲覧対象にする。Phase 3でユーザー作成レシピ、下書き、非公開の扱いを拡張する。
APIでは `description` がNULLの場合は空文字として返し、`image_url` がNULLの場合は `imageUrl` をレスポンスに含めない。

<a id="13-recipe-ingredients"></a>
## 13. recipe_ingredients

| No | カラム | 型 | 必須 | 制約 | 内容 |
|---:|---|---|---|---|---|
| 1 | id | BIGSERIAL | ○ | PK | レシピ材料ID |
| 2 | recipe_id | BIGINT | ○ | FK recipes(id) | レシピ |
| 3 | name | VARCHAR(100) | ○ |  | 材料名 |
| 4 | quantity | NUMERIC(10,2) |  | CHECK quantity IS NULL OR quantity > 0 | 必要数 |
| 5 | unit | VARCHAR(20) |  |  | 単位 |
| 6 | display_order | INTEGER | ○ | CHECK display_order > 0 | 表示順 |

<a id="14-recipe-steps"></a>
## 14. recipe_steps

| No | カラム | 型 | 必須 | 制約 | 内容 |
|---:|---|---|---|---|---|
| 1 | id | BIGSERIAL | ○ | PK | 手順ID |
| 2 | recipe_id | BIGINT | ○ | FK recipes(id) | レシピ |
| 3 | step_number | INTEGER | ○ | CHECK step_number > 0 | 手順番号 |
| 4 | instruction | TEXT | ○ |  | 手順内容 |

<a id="15-relations"></a>
## 15. リレーション

| 親 | 子 | 関係 |
|---|---|---|
| users | ingredients | 1対多 |
| users | consumption_logs | 1対多 |
| users | disposal_logs | 1対多 |
| users | shopping_list_items | 1対多 |
| categories | ingredients | 1対多 |
| storage_locations | ingredients | 1対多 |
| ingredients | consumption_logs | 1対多 |
| ingredients | disposal_logs | 1対多 |
| recipes | recipe_ingredients | 1対多 |
| recipes | recipe_steps | 1対多 |

`ingredients` は論理削除のため、ログとのリレーションは保持する。
履歴表示では `consumption_logs` / `disposal_logs` に保存した `ingredient_name` と `unit` を優先する。

<a id="16-seed"></a>
## 16. 初期データ

### categories

| id | name | display_order |
|---:|---|---:|
| 1 | 野菜 | 1 |
| 2 | 乳製品・卵 | 2 |
| 3 | 肉・魚 | 3 |
| 4 | 主食 | 4 |
| 5 | 調味料 | 5 |
| 6 | その他 | 6 |

### storage_locations

| id | name | display_order |
|---:|---|---:|
| 1 | 冷蔵庫 | 1 |
| 2 | 冷凍庫 | 2 |
| 3 | 常温 | 3 |

### recipes

| id | title | description | cooking_time_minutes | image_url | is_public |
|---:|---|---|---:|---|---|
| 1 | 彩り温野菜のハーブロースト | 冷蔵庫の整理にも使いやすい一品です。 | 30 | /sample/roast-vegetables.jpg | TRUE |
| 2 | 鶏むね肉のグリル | 少ない材料で作れる主菜です。 | 25 | /sample/grilled-chicken.jpg | TRUE |
| 3 | 冬野菜のスープ | 余った野菜をまとめて使えるスープです。 | 40 | /sample/vegetable-soup.jpg | TRUE |

### recipe_ingredients

| recipe_id | name | quantity | unit | display_order |
|---:|---|---:|---|---:|
| 1 | じゃがいも | 2 | 個 | 1 |
| 1 | にんじん | 1 | 本 | 2 |
| 1 | オリーブオイル | 1 | 大さじ | 3 |
| 2 | 鶏むね肉 | 300 | g | 1 |
| 2 | 塩 | 1 | 少々 | 2 |
| 3 | キャベツ | 0.25 | 個 | 1 |
| 3 | 玉ねぎ | 1 | 個 | 2 |

### recipe_steps

| recipe_id | step_number | instruction |
|---:|---:|---|
| 1 | 1 | 野菜を一口大に切ります。 |
| 1 | 2 | オリーブオイルと塩をからめます。 |
| 1 | 3 | オーブンで焼き色がつくまで焼きます。 |
| 2 | 1 | 鶏むね肉に塩をふります。 |
| 2 | 2 | フライパンで両面を焼きます。 |
| 3 | 1 | 野菜を食べやすい大きさに切ります。 |
| 3 | 2 | 鍋で煮込み、塩で味を整えます。 |

<a id="17-create-table"></a>
## 17. MVP CREATE TABLE文

```sql
CREATE TABLE users (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  display_order INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE storage_locations (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  display_order INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE recipes (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id),
  title VARCHAR(100) NOT NULL,
  description TEXT,
  cooking_time_minutes INTEGER NOT NULL CHECK (cooking_time_minutes > 0),
  image_url TEXT,
  is_public BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE recipe_ingredients (
  id BIGSERIAL PRIMARY KEY,
  recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  quantity NUMERIC(10,2) CHECK (quantity IS NULL OR quantity > 0),
  unit VARCHAR(20),
  display_order INTEGER NOT NULL CHECK (display_order > 0)
);

CREATE TABLE recipe_steps (
  id BIGSERIAL PRIMARY KEY,
  recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
  step_number INTEGER NOT NULL CHECK (step_number > 0),
  instruction TEXT NOT NULL,
  UNIQUE (recipe_id, step_number)
);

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

CREATE TABLE consumption_logs (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id),
  ingredient_id BIGINT NOT NULL REFERENCES ingredients(id),
  ingredient_name VARCHAR(100) NOT NULL,
  unit VARCHAR(20) NOT NULL,
  quantity NUMERIC(10,2) NOT NULL CHECK (quantity > 0),
  consumed_date DATE NOT NULL,
  memo TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE disposal_logs (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id),
  ingredient_id BIGINT NOT NULL REFERENCES ingredients(id),
  ingredient_name VARCHAR(100) NOT NULL,
  unit VARCHAR(20) NOT NULL,
  quantity NUMERIC(10,2) NOT NULL CHECK (quantity > 0),
  disposed_date DATE NOT NULL,
  reason VARCHAR(100) NOT NULL,
  memo TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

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

CREATE INDEX idx_ingredients_user_active ON ingredients(user_id, is_deleted);
CREATE INDEX idx_ingredients_expiration_date ON ingredients(expiration_date);
CREATE INDEX idx_ingredients_user_category_active ON ingredients(user_id, category_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_ingredients_user_storage_active ON ingredients(user_id, storage_location_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_consumption_logs_user_date ON consumption_logs(user_id, consumed_date);
CREATE INDEX idx_disposal_logs_user_date ON disposal_logs(user_id, disposed_date);
CREATE INDEX idx_shopping_list_items_user_id ON shopping_list_items(user_id);
```

<a id="18-drop-table"></a>
## 18. MVP DROP TABLE文

```sql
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
```

<a id="19-extension-tables"></a>
## 19. 拡張テーブル

| フェーズ | テーブル | 用途 |
|---|---|---|
| Phase 2 | uploaded_files | 画像アップロード管理 |
| Phase 2 | ingredient_templates | 食材テンプレート |
| Phase 3 | recipe_tags | レシピタグ |
| Phase 4 | user_settings | ユーザー設定 |
| Phase 5 | なし | 既存ログから集計。必要ならビューを追加 |

<a id="20-extension-steps"></a>
## 20. 拡張手順

### Phase 2: 画像・テンプレート

1. `uploaded_files` を追加する。
2. `ingredient_templates` を追加する。
3. `ingredients.image_url` には `uploaded_files.file_url` を保存できるようにする。
4. 既存の食材CRUDが影響を受けないことを確認する。

### Phase 3: レシピ管理

1. `recipes` に `is_draft`、`memo` など必要なカラムを追加する。公開判定はMVPで追加済みの `is_public` を使う。
2. 必要に応じて `recipe_tags` を追加する。
3. 既存のレシピ一覧・詳細APIのレスポンス互換性を保つ。

### Phase 4: 設定

1. `user_settings` を追加する。
2. ユーザー登録時に初期設定を作成する。
3. 期限警告日数、在庫少判定値を食材一覧・ダッシュボード計算に反映する。

### Phase 5: 分析

1. 月別統計と廃棄ランキング用のインデックスを追加する。
2. 必要なら集計ビューを追加する。
3. 既存ログの保存形式を変更しない。
