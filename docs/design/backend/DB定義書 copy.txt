# 冷蔵庫食材レスキューアプリ DB定義書

## 目次

- [1. データベース概要](#1-データベース概要)
- [2. 設計方針](#2-設計方針)
- [3. テーブル一覧](#3-テーブル一覧)
- [4. テーブル定義](#4-テーブル定義)
  - [4.1 users：ユーザーテーブル](#41-usersユーザーテーブル)
  - [4.2 user_settings：ユーザー設定テーブル](#42-user_settingsユーザー設定テーブル)
  - [4.3 token_blacklist：無効トークンテーブル](#43-token_blacklist無効トークンテーブル)
  - [4.4 uploaded_files：アップロードファイルテーブル](#44-uploaded_filesアップロードファイルテーブル)
  - [4.5 categories：カテゴリテーブル](#45-categoriesカテゴリテーブル)
  - [4.6 storage_locations：保存場所テーブル](#46-storage_locations保存場所テーブル)
  - [4.7 ingredients：食材テーブル](#47-ingredients食材テーブル)
  - [4.8 consumption_logs：消費ログテーブル](#48-consumption_logs消費ログテーブル)
  - [4.9 disposal_logs：廃棄ログテーブル](#49-disposal_logs廃棄ログテーブル)
  - [4.10 ingredient_templates：食材テンプレートテーブル](#410-ingredient_templates食材テンプレートテーブル)
  - [4.11 recipes：レシピテーブル](#411-recipesレシピテーブル)
  - [4.12 recipe_ingredients：レシピ使用食材テーブル](#412-recipe_ingredientsレシピ使用食材テーブル)
  - [4.13 recipe_steps：レシピ手順テーブル](#413-recipe_stepsレシピ手順テーブル)
  - [4.14 recipe_tags：レシピタグテーブル](#414-recipe_tagsレシピタグテーブル)
  - [4.15 shopping_list_items：買い物リストテーブル](#415-shopping_list_items買い物リストテーブル)
- [5. リレーション定義](#5-リレーション定義)
- [6. コード値・判定値](#6-コード値判定値)
- [7. 画面別使用テーブル](#7-画面別使用テーブル)
- [8. 初期データ](#8-初期データ)
- [9. CREATE TABLE文](#9-create-table文)
- [10. DROP TABLE文](#10-drop-table文)
- [11. 代表的なSQL例](#11-代表的なsql例)
- [12. 設計上の補足](#12-設計上の補足)

---

# 1. データベース概要

| 項目 | 内容 |
|---|---|
| ドキュメント名 | 冷蔵庫食材レスキューアプリ DB定義書 |
| DB名 | fridge_rescue_db |
| 使用DB | PostgreSQL |
| 使用技術 | Spring Boot、React、JdbcTemplate |
| 作成目的 | 画面設計とAPI設計を実現するために必要なテーブル、カラム、リレーション、初期データを定義する |
| 認証方式 | JWT認証 |
| 画像管理 | 画像ファイルはサーバーに保存し、DBには画像URLまたはパスを保存する |
| ユーザー管理 | 実装対象 |
| 主キー方針 | 各テーブルに `id` を設定する |
| 日時管理 | 原則として `created_at`、`updated_at` を使用する |

---

# 2. 設計方針

本DB設計では、以下の画面・API機能をすべて実現できることを前提とする。

- ユーザー登録
- ログイン
- ログアウト
- ログイン中ユーザー情報取得
- ユーザー情報更新
- パスワード変更
- ユーザー設定取得・更新
- 画像アップロード
- 食材追加
- 食材一覧
- 食材編集
- 食材削除
- 食材テンプレート管理
- テンプレートから食材追加
- 最近登録した食材表示
- 消費登録
- 廃棄登録
- 買い物リスト管理
- 在庫切れ・残り少ない食材表示
- レシピ一覧
- レシピ詳細
- レシピ登録
- レシピ編集
- レシピ削除
- レシピ下書き保存
- レシピ画像登録
- レシピ手順管理
- レシピタグ管理
- レシピから買い物リスト追加
- 登録食材からレシピ提案
- 期限間近食材優先レシピ提案
- ダッシュボード集計
- 最近の廃棄履歴表示
- 月別消費・廃棄グラフ
- よく廃棄される食材ランキング

## 2.1 基本方針

| 方針 | 内容 |
|---|---|
| ユーザーごとにデータを管理する | 食材、レシピ、買い物リスト、ログ、テンプレートなどは `user_id` で紐づける |
| パスワードはハッシュ化して保存する | 平文パスワードはDBに保存しない |
| JWTログアウトに対応する | 必要に応じて無効化トークンを `token_blacklist` に保存する |
| 画像本体はDBに保存しない | DBには画像URL、ファイル名、保存パス、ファイルサイズなどのメタ情報を保存する |
| 現在の在庫は `ingredients` で管理する | 食材名、カテゴリ、保存場所、在庫数、単位、賞味期限を保持する |
| 消費・廃棄はログで管理する | 食材の消費・廃棄履歴を残し、ダッシュボード集計に利用する |
| 期限状態はDBに保存しない | `expiration_date` からアプリ側またはSQL側で計算する |
| 在庫状態はDBに保存しない | `quantity` とユーザー設定の `low_stock_threshold` から計算する |
| レシピは画像・調理時間・手順に対応する | レシピ一覧、詳細、登録画面を実現する |
| 買い物リストは在庫・レシピと任意で紐づける | 手入力、在庫食材、レシピの3経路で追加できるようにする |

---

# 3. テーブル一覧

| No | テーブル名 | 論理名 | 概要 | 優先度 |
|---:|---|---|---|---|
| 1 | users | ユーザー | ログインユーザー情報を管理する | A |
| 2 | user_settings | ユーザー設定 | 期限警告日数、在庫少判定などの設定を管理する | A |
| 3 | token_blacklist | 無効トークン | ログアウト済みJWTを管理する | B |
| 4 | uploaded_files | アップロードファイル | 画像ファイルのメタ情報を管理する | A |
| 5 | categories | カテゴリ | 食材カテゴリを管理する | A |
| 6 | storage_locations | 保存場所 | 冷蔵・冷凍・常温などの保存場所を管理する | A |
| 7 | ingredients | 食材 | 現在の在庫情報を管理する | A |
| 8 | consumption_logs | 消費ログ | 食材を消費した履歴を管理する | A |
| 9 | disposal_logs | 廃棄ログ | 食材を廃棄した履歴を管理する | A |
| 10 | ingredient_templates | 食材テンプレート | よく登録する食材をテンプレート化する | A |
| 11 | recipes | レシピ | レシピ本体情報を管理する | A |
| 12 | recipe_ingredients | レシピ使用食材 | レシピに必要な食材を管理する | A |
| 13 | recipe_steps | レシピ手順 | レシピの調理手順をステップ形式で管理する | A |
| 14 | recipe_tags | レシピタグ | レシピ一覧画面に表示するタグを管理する | B |
| 15 | shopping_list_items | 買い物リスト | 買い物リスト項目を管理する | A |

---

# 4. テーブル定義

---

## 4.1 users：ユーザーテーブル

### テーブル概要

ログインユーザー情報を管理する。

ユーザー登録、ログイン、ログイン中ユーザー取得、ユーザー情報更新、パスワード変更で使用する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | ユーザーID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | name | ユーザー名 | VARCHAR(100) |  |  | ○ |  | 画面表示名 |
| 3 | email | メールアドレス | VARCHAR(255) |  |  | ○ |  | ログインID。一意制約あり |
| 4 | password_hash | パスワードハッシュ | VARCHAR(255) |  |  | ○ |  | BCryptなどでハッシュ化 |
| 5 | profile_image_url | プロフィール画像URL | TEXT |  |  |  |  | 任意 |
| 6 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |
| 7 | updated_at | 更新日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| UNIQUE | email |

---

## 4.2 user_settings：ユーザー設定テーブル

### テーブル概要

ユーザーごとの設定情報を管理する。

設定画面、期限間近判定、在庫少判定で使用する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | 設定ID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | user_id | ユーザーID | BIGINT |  | ○ | ○ |  | users.idを参照。一意制約あり |
| 3 | theme | テーマ | VARCHAR(20) |  |  | ○ | 'light' | light、dark |
| 4 | expiration_warning_days | 期限警告日数 | INTEGER |  |  | ○ | 3 | 期限間近の判定日数 |
| 5 | low_stock_threshold | 在庫少判定値 | NUMERIC(10,2) |  |  | ○ | 1 | 残り少ない判定に使用 |
| 6 | notification_enabled | 通知有効フラグ | BOOLEAN |  |  | ○ | TRUE | true：通知ON |
| 7 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |
| 8 | updated_at | 更新日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | user_id → users(id) |
| UNIQUE | user_id |
| CHECK | theme IN ('light', 'dark') |
| CHECK | expiration_warning_days >= 0 |
| CHECK | low_stock_threshold >= 0 |

---

## 4.3 token_blacklist：無効トークンテーブル

### テーブル概要

ログアウト済みのJWTを管理する。

JWT認証は基本的にサーバー側でセッションを持たないが、ログアウト後に同じトークンを使わせない設計にする場合に使用する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | 無効トークンID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | user_id | ユーザーID | BIGINT |  | ○ | ○ |  | users.idを参照 |
| 3 | token | JWT | TEXT |  |  | ○ |  | 無効化したトークン |
| 4 | expires_at | 有効期限 | TIMESTAMP |  |  | ○ |  | JWTの有効期限 |
| 5 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP | ログアウト日時 |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | user_id → users(id) |
| UNIQUE | token |

---

## 4.4 uploaded_files：アップロードファイルテーブル

### テーブル概要

画像アップロードAPIで登録されたファイル情報を管理する。

画像本体はサーバーのディレクトリに保存し、DBにはURLやファイル名などのメタ情報を保存する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | ファイルID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | user_id | ユーザーID | BIGINT |  | ○ | ○ |  | users.idを参照 |
| 3 | file_name | 保存ファイル名 | VARCHAR(255) |  |  | ○ |  | サーバー保存名 |
| 4 | original_file_name | 元ファイル名 | VARCHAR(255) |  |  | ○ |  | アップロード時のファイル名 |
| 5 | file_url | ファイルURL | TEXT |  |  | ○ |  | 画面表示用URL |
| 6 | file_path | 保存パス | TEXT |  |  | ○ |  | サーバー内部の保存先 |
| 7 | upload_type | アップロード種別 | VARCHAR(30) |  |  | ○ |  | ingredient、recipe、user |
| 8 | content_type | MIMEタイプ | VARCHAR(100) |  |  | ○ |  | image/jpegなど |
| 9 | file_size | ファイルサイズ | BIGINT |  |  | ○ |  | byte単位 |
| 10 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | user_id → users(id) |
| UNIQUE | file_name |
| CHECK | upload_type IN ('ingredient', 'recipe', 'user') |
| CHECK | file_size > 0 |

---

## 4.5 categories：カテゴリテーブル

### テーブル概要

食材のカテゴリ情報を管理する。

カテゴリは全ユーザー共通のマスタデータとして扱う。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | カテゴリID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | name | カテゴリ名 | VARCHAR(100) |  |  | ○ |  | 一意制約あり |
| 3 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |
| 4 | updated_at | 更新日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| UNIQUE | name |

---

## 4.6 storage_locations：保存場所テーブル

### テーブル概要

食材の保存場所を管理する。

保存場所は全ユーザー共通のマスタデータとして扱う。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | 保存場所ID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | name | 保存場所名 | VARCHAR(100) |  |  | ○ |  | 一意制約あり |
| 3 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |
| 4 | updated_at | 更新日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| UNIQUE | name |

---

## 4.7 ingredients：食材テーブル

### テーブル概要

ユーザーが登録した食材の現在の在庫情報を管理する。

食材追加画面、食材一覧画面、買い物リスト画面、ダッシュボード集計で使用する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | 食材ID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | user_id | ユーザーID | BIGINT |  | ○ | ○ |  | users.idを参照 |
| 3 | name | 食材名 | VARCHAR(100) |  |  | ○ |  | 例：卵、牛乳、玉ねぎ |
| 4 | category_id | カテゴリID | BIGINT |  | ○ |  |  | categories.idを参照 |
| 5 | storage_location_id | 保存場所ID | BIGINT |  | ○ |  |  | storage_locations.idを参照 |
| 6 | quantity | 在庫数 | NUMERIC(10,2) |  |  | ○ | 0 | 小数対応 |
| 7 | unit | 単位 | VARCHAR(20) |  |  | ○ | '個' | 例：個、本、g、ml、房 |
| 8 | expiration_date | 賞味期限 | DATE |  |  |  |  | 未設定も可 |
| 9 | image_url | 画像URL | TEXT |  |  |  |  | uploaded_files.file_urlを保存 |
| 10 | memo | メモ | TEXT |  |  |  |  | 開封後の目安など |
| 11 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP | 最近登録したアイテム表示に使用 |
| 12 | updated_at | 更新日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | user_id → users(id) |
| FK | category_id → categories(id) |
| FK | storage_location_id → storage_locations(id) |
| CHECK | quantity >= 0 |

---

## 4.8 consumption_logs：消費ログテーブル

### テーブル概要

食材を消費した履歴を管理する。

食材一覧画面の「消費」ボタン、ダッシュボード画面の消費率・救った食材数の集計に使用する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | 消費ログID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | user_id | ユーザーID | BIGINT |  | ○ | ○ |  | users.idを参照 |
| 3 | ingredient_id | 食材ID | BIGINT |  | ○ | ○ |  | ingredients.idを参照 |
| 4 | consumed_quantity | 消費数 | NUMERIC(10,2) |  |  | ○ |  |  |
| 5 | consumed_date | 消費日 | DATE |  |  | ○ | CURRENT_DATE |  |
| 6 | memo | メモ | TEXT |  |  |  |  | 任意入力 |
| 7 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | user_id → users(id) |
| FK | ingredient_id → ingredients(id) |
| ON DELETE | CASCADE |
| CHECK | consumed_quantity > 0 |

---

## 4.9 disposal_logs：廃棄ログテーブル

### テーブル概要

食材を廃棄した履歴を管理する。

ダッシュボード画面の廃棄率、最近の廃棄履歴、廃棄理由の表示に使用する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | 廃棄ログID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | user_id | ユーザーID | BIGINT |  | ○ | ○ |  | users.idを参照 |
| 3 | ingredient_id | 食材ID | BIGINT |  | ○ | ○ |  | ingredients.idを参照 |
| 4 | disposed_quantity | 廃棄数 | NUMERIC(10,2) |  |  | ○ |  |  |
| 5 | disposed_date | 廃棄日 | DATE |  |  | ○ | CURRENT_DATE |  |
| 6 | reason | 廃棄理由 | VARCHAR(255) |  |  |  |  | 例：消費期限切れ、変質・傷み |
| 7 | memo | メモ | TEXT |  |  |  |  | 任意入力 |
| 8 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | user_id → users(id) |
| FK | ingredient_id → ingredients(id) |
| ON DELETE | CASCADE |
| CHECK | disposed_quantity > 0 |

---

## 4.10 ingredient_templates：食材テンプレートテーブル

### テーブル概要

よく登録する食材をテンプレートとして管理する。

食材追加画面のテンプレート一覧、テンプレート登録、テンプレートから食材登録に使用する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | テンプレートID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | user_id | ユーザーID | BIGINT |  | ○ | ○ |  | users.idを参照 |
| 3 | name | 食材名 | VARCHAR(100) |  |  | ○ |  | 例：たまご、牛乳 |
| 4 | category_id | カテゴリID | BIGINT |  | ○ |  |  | categories.idを参照 |
| 5 | storage_location_id | 保存場所ID | BIGINT |  | ○ |  |  | storage_locations.idを参照 |
| 6 | default_quantity | 初期在庫数 | NUMERIC(10,2) |  |  |  | 1 |  |
| 7 | unit | 単位 | VARCHAR(20) |  |  |  | '個' |  |
| 8 | image_url | 画像URL | TEXT |  |  |  |  | テンプレートカード表示用 |
| 9 | memo | メモ | TEXT |  |  |  |  | 任意入力 |
| 10 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |
| 11 | updated_at | 更新日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | user_id → users(id) |
| FK | category_id → categories(id) |
| FK | storage_location_id → storage_locations(id) |
| CHECK | default_quantity IS NULL OR default_quantity >= 0 |

---

## 4.11 recipes：レシピテーブル

### テーブル概要

レシピ本体情報を管理する。

レシピ一覧画面、レシピ詳細画面、レシピ登録画面、下書き保存で使用する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | レシピID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | user_id | ユーザーID | BIGINT |  | ○ | ○ |  | users.idを参照 |
| 3 | title | レシピ名 | VARCHAR(100) |  |  | ○ |  | 例：彩り温野菜のハーブロースト |
| 4 | subtitle | サブタイトル | VARCHAR(255) |  |  |  |  | 例：冷蔵庫の整理にもぴったり |
| 5 | description | レシピ説明 | TEXT |  |  |  |  | レシピ概要 |
| 6 | category | レシピ分類 | VARCHAR(100) |  |  |  |  | 例：主菜 / 洋食 |
| 7 | cooking_time_minutes | 調理時間 | INTEGER |  |  |  |  | 例：30 |
| 8 | image_url | 画像URL | TEXT |  |  |  |  | レシピ画像 |
| 9 | memo | メモ | TEXT |  |  |  |  | 任意入力 |
| 10 | is_draft | 下書きフラグ | BOOLEAN |  |  | ○ | FALSE | true：下書き |
| 11 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |
| 12 | updated_at | 更新日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | user_id → users(id) |
| CHECK | cooking_time_minutes IS NULL OR cooking_time_minutes > 0 |

---

## 4.12 recipe_ingredients：レシピ使用食材テーブル

### テーブル概要

レシピに必要な食材を管理する。

レシピ詳細画面の食材一覧、レシピ提案、買い物リスト追加で使用する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | レシピ使用食材ID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | recipe_id | レシピID | BIGINT |  | ○ | ○ |  | recipes.idを参照 |
| 3 | ingredient_name | 使用食材名 | VARCHAR(100) |  |  | ○ |  | 例：じゃがいも |
| 4 | required_quantity | 必要数 | NUMERIC(10,2) |  |  |  |  | 例：2 |
| 5 | unit | 単位 | VARCHAR(20) |  |  |  |  | 例：個、g、ml |
| 6 | display_order | 表示順 | INTEGER |  |  | ○ | 1 | レシピ詳細の表示順 |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | recipe_id → recipes(id) |
| ON DELETE | CASCADE |
| CHECK | required_quantity IS NULL OR required_quantity > 0 |
| CHECK | display_order > 0 |

### 補足

`ingredient_id` ではなく `ingredient_name` で管理する。

理由は、レシピに必要な食材が必ずしも現在の在庫に登録されているとは限らないためである。

---

## 4.13 recipe_steps：レシピ手順テーブル

### テーブル概要

レシピの調理手順をステップ形式で管理する。

レシピ詳細画面の「調理手順」、レシピ登録画面の「ステップ追加」に対応する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | 手順ID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | recipe_id | レシピID | BIGINT |  | ○ | ○ |  | recipes.idを参照 |
| 3 | step_number | 手順番号 | INTEGER |  |  | ○ |  | 1、2、3... |
| 4 | title | 手順タイトル | VARCHAR(100) |  |  |  |  | 例：野菜の下準備 |
| 5 | instruction | 手順内容 | TEXT |  |  | ○ |  | 調理手順の本文 |
| 6 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |
| 7 | updated_at | 更新日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | recipe_id → recipes(id) |
| ON DELETE | CASCADE |
| UNIQUE | recipe_id, step_number |
| CHECK | step_number > 0 |

---

## 4.14 recipe_tags：レシピタグテーブル

### テーブル概要

レシピ一覧画面に表示するタグ情報を管理する。

例：野菜、時短、主菜、鶏胸肉、アボカドなど。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | タグID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | recipe_id | レシピID | BIGINT |  | ○ | ○ |  | recipes.idを参照 |
| 3 | name | タグ名 | VARCHAR(50) |  |  | ○ |  | 例：時短、野菜 |
| 4 | display_order | 表示順 | INTEGER |  |  | ○ | 1 |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | recipe_id → recipes(id) |
| ON DELETE | CASCADE |
| CHECK | display_order > 0 |

---

## 4.15 shopping_list_items：買い物リストテーブル

### テーブル概要

買い物リストに追加された食材を管理する。

買い物リスト画面、レシピ詳細画面からの買い物リスト追加、在庫切れ食材の追加に使用する。

### カラム定義

| No | カラム名 | 論理名 | 型 | PK | FK | NOT NULL | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|
| 1 | id | 買い物リストID | BIGSERIAL | ○ |  | ○ |  | 自動採番 |
| 2 | user_id | ユーザーID | BIGINT |  | ○ | ○ |  | users.idを参照 |
| 3 | ingredient_id | 食材ID | BIGINT |  | ○ |  |  | ingredients.idを任意参照 |
| 4 | recipe_id | レシピID | BIGINT |  | ○ |  |  | recipes.idを任意参照 |
| 5 | name | 食材名 | VARCHAR(100) |  |  | ○ |  | 例：牛乳 |
| 6 | quantity | 必要数 | NUMERIC(10,2) |  |  |  | 1 |  |
| 7 | unit | 単位 | VARCHAR(20) |  |  |  | '個' |  |
| 8 | is_purchased | 購入済みフラグ | BOOLEAN |  |  | ○ | FALSE | true：購入済み |
| 9 | source_type | 追加元 | VARCHAR(30) |  |  | ○ | 'manual' | manual、ingredient、recipe |
| 10 | memo | メモ | TEXT |  |  |  |  | 任意入力 |
| 11 | created_at | 作成日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |
| 12 | updated_at | 更新日時 | TIMESTAMP |  |  | ○ | CURRENT_TIMESTAMP |  |

### 制約

| 制約種別 | 内容 |
|---|---|
| PK | id |
| FK | user_id → users(id) |
| FK | ingredient_id → ingredients(id) |
| FK | recipe_id → recipes(id) |
| CHECK | quantity IS NULL OR quantity > 0 |
| CHECK | source_type IN ('manual', 'ingredient', 'recipe') |

---

# 5. リレーション定義

| No | 親テーブル | 子テーブル | 関係 | 内容 |
|---:|---|---|---|---|
| 1 | users | user_settings | 1対1 | 1ユーザーに1設定 |
| 2 | users | token_blacklist | 1対多 | 1ユーザーが複数の無効トークンを持つ |
| 3 | users | uploaded_files | 1対多 | 1ユーザーが複数画像をアップロードする |
| 4 | users | ingredients | 1対多 | 1ユーザーが複数食材を持つ |
| 5 | users | consumption_logs | 1対多 | 1ユーザーが複数消費ログを持つ |
| 6 | users | disposal_logs | 1対多 | 1ユーザーが複数廃棄ログを持つ |
| 7 | users | ingredient_templates | 1対多 | 1ユーザーが複数テンプレートを持つ |
| 8 | users | recipes | 1対多 | 1ユーザーが複数レシピを持つ |
| 9 | users | shopping_list_items | 1対多 | 1ユーザーが複数買い物リスト項目を持つ |
| 10 | categories | ingredients | 1対多 | 1カテゴリに複数食材 |
| 11 | storage_locations | ingredients | 1対多 | 1保存場所に複数食材 |
| 12 | categories | ingredient_templates | 1対多 | 1カテゴリに複数テンプレート |
| 13 | storage_locations | ingredient_templates | 1対多 | 1保存場所に複数テンプレート |
| 14 | ingredients | consumption_logs | 1対多 | 1食材に複数消費ログ |
| 15 | ingredients | disposal_logs | 1対多 | 1食材に複数廃棄ログ |
| 16 | recipes | recipe_ingredients | 1対多 | 1レシピに複数使用食材 |
| 17 | recipes | recipe_steps | 1対多 | 1レシピに複数手順 |
| 18 | recipes | recipe_tags | 1対多 | 1レシピに複数タグ |
| 19 | ingredients | shopping_list_items | 1対多 | 1食材から複数買い物リスト項目 |
| 20 | recipes | shopping_list_items | 1対多 | 1レシピから複数買い物リスト項目 |

---

# 6. コード値・判定値

---

## 6.1 テーマ

| 値 | 内容 |
|---|---|
| light | ライトテーマ |
| dark | ダークテーマ |

---

## 6.2 アップロード種別

| 値 | 内容 |
|---|---|
| ingredient | 食材画像 |
| recipe | レシピ画像 |
| user | ユーザープロフィール画像 |

---

## 6.3 期限状態

期限状態はDBには保存せず、API側で計算する。

| 表示名 | 判定条件 | 用途 |
|---|---|---|
| 期限切れ | expiration_date < CURRENT_DATE | 食材一覧カードの警告表示 |
| 期限間近 | expiration_date >= CURRENT_DATE AND expiration_date <= CURRENT_DATE + expiration_warning_days | 食材一覧カードの警告表示 |
| 通常 | expiration_date > CURRENT_DATE + expiration_warning_days | 通常表示 |
| 未設定 | expiration_date IS NULL | 期限なし表示 |

---

## 6.4 在庫状態

在庫状態はDBには保存せず、API側で計算する。

| 表示名 | 判定条件 | 用途 |
|---|---|---|
| 在庫なし | quantity = 0 | 買い物リスト候補表示 |
| 残り少ない | quantity > 0 AND quantity <= low_stock_threshold | もうすぐなくなりそう表示 |
| 在庫あり | quantity > low_stock_threshold | 通常表示 |

---

## 6.5 購入状態

| 値 | 表示 | 内容 |
|---|---|---|
| false | 未購入 | まだ購入していない |
| true | 購入済み | 購入済み |

---

## 6.6 買い物リスト追加元

| 値 | 内容 |
|---|---|
| manual | 手入力で追加 |
| ingredient | 食材在庫から追加 |
| recipe | レシピから追加 |

---

## 6.7 レシピ公開状態

| カラム | 値 | 内容 |
|---|---|---|
| is_draft | false | 通常のレシピとして表示 |
| is_draft | true | 下書きとして保存 |

---

# 7. 画面別使用テーブル

---

## 7.1 ユーザー登録画面

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| ユーザー名入力 | users | name |
| メールアドレス入力 | users | email |
| パスワード入力 | users | password_hash |
| 登録ボタン | users, user_settings | ユーザー作成、初期設定作成 |

---

## 7.2 ログイン画面

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| メールアドレス入力 | users | email |
| パスワード入力 | users | password_hash |
| ログインボタン | users | パスワード照合、JWT発行 |

---

## 7.3 ログアウト

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| ログアウトボタン | token_blacklist | JWTを無効化する場合に登録 |

---

## 7.4 設定画面

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| ユーザー情報表示 | users | name、email、profile_image_url |
| ユーザー情報更新 | users | name、profile_image_url |
| パスワード変更 | users | password_hash |
| テーマ設定 | user_settings | theme |
| 期限警告日数設定 | user_settings | expiration_warning_days |
| 在庫少判定値設定 | user_settings | low_stock_threshold |
| 通知設定 | user_settings | notification_enabled |

---

## 7.5 画像アップロード

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| 食材画像アップロード | uploaded_files, ingredients | 画像保存後、ingredients.image_urlに設定 |
| レシピ画像アップロード | uploaded_files, recipes | 画像保存後、recipes.image_urlに設定 |
| プロフィール画像アップロード | uploaded_files, users | 画像保存後、users.profile_image_urlに設定 |

---

## 7.6 食材追加画面

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| 食材名入力 | ingredients | name |
| 期限入力 | ingredients | expiration_date |
| 個数・単位入力 | ingredients | quantity, unit |
| カテゴリ選択 | categories | category_id |
| 保存場所選択 | storage_locations | storage_location_id |
| 画像設定 | ingredients | image_url |
| メモ入力 | ingredients | memo |
| 登録ボタン | ingredients | 新規登録 |
| テンプレート表示 | ingredient_templates | 一覧取得 |
| テンプレート登録 | ingredient_templates | 新規登録 |
| 最近登録したアイテム | ingredients | created_at 降順で取得 |

---

## 7.7 食材一覧画面

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| 食材カード一覧 | ingredients | 食材一覧取得 |
| カテゴリ絞り込み | categories, ingredients | category_idで絞り込み |
| 保存場所絞り込み | storage_locations, ingredients | storage_location_idで絞り込み |
| 期限切れ・警告件数 | ingredients, user_settings | expiration_dateとexpiration_warning_daysから計算 |
| 並び替え | ingredients | expiration_date、created_atなど |
| 消費ボタン | consumption_logs, ingredients | 消費ログ登録、在庫減算 |
| 廃棄ボタン | disposal_logs, ingredients | 廃棄ログ登録、在庫減算 |

---

## 7.8 買い物リスト画面

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| 買い物リスト一覧 | shopping_list_items | 未購入・購入済みを取得 |
| 検索 | shopping_list_items | nameで検索 |
| 必要数表示 | shopping_list_items | quantity, unit |
| 購入済みチェック | shopping_list_items | is_purchased更新 |
| 済をかたづける | shopping_list_items | 購入済み項目の削除 |
| もうすぐなくなりそう | ingredients, user_settings | quantityとlow_stock_thresholdから判定 |
| 在庫なし表示 | ingredients | quantity = 0 |

---

## 7.9 レシピ一覧画面

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| レシピカード一覧 | recipes | title、description、image_url、cooking_time_minutes |
| タグ表示 | recipe_tags | タグ一覧 |
| 使用食材表示 | recipe_ingredients | ingredient_name |
| レシピ詳細遷移 | recipes | idを使用 |
| 下書き非表示 | recipes | is_draft = false のみ表示 |

---

## 7.10 レシピ詳細画面

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| レシピ名 | recipes | title |
| サブタイトル | recipes | subtitle |
| レシピ説明 | recipes | description |
| 調理時間 | recipes | cooking_time_minutes |
| レシピ画像 | recipes | image_url |
| 食材一覧 | recipe_ingredients | ingredient_name、required_quantity、unit |
| 調理手順 | recipe_steps | step_number、title、instruction |
| 買い物リストに追加 | shopping_list_items | レシピ食材を追加 |

---

## 7.11 レシピ登録画面

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| レシピ名入力 | recipes | title |
| サブタイトル入力 | recipes | subtitle |
| 説明入力 | recipes | description |
| レシピ分類 | recipes | category |
| 調理時間 | recipes | cooking_time_minutes |
| 画像登録 | uploaded_files, recipes | image_url |
| 食材追加 | recipe_ingredients | 複数登録 |
| 手順追加 | recipe_steps | 複数登録 |
| タグ登録 | recipe_tags | 任意登録 |
| 下書き保存 | recipes | is_draft = true |
| 登録 | recipes | is_draft = false |

---

## 7.12 ダッシュボード画面

| 表示・操作 | 使用テーブル | 内容 |
|---|---|---|
| 今週救った食材数 | consumption_logs | 今週の消費数を集計 |
| 先週比 | consumption_logs | 今週と先週を比較 |
| 消費率 | consumption_logs, disposal_logs | 消費数 / 消費数 + 廃棄数 |
| 廃棄率 | consumption_logs, disposal_logs | 廃棄数 / 消費数 + 廃棄数 |
| 最近の廃棄履歴 | disposal_logs, ingredients | 廃棄日降順で取得 |
| 廃棄理由 | disposal_logs | reason |
| 月別グラフ | consumption_logs, disposal_logs | 月別集計 |
| 廃棄ランキング | disposal_logs, ingredients | 食材名ごとに廃棄数を集計 |

---

# 8. 初期データ

---

## 8.1 カテゴリ初期データ

```sql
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
```

---

## 8.2 保存場所初期データ

```sql
INSERT INTO storage_locations (name) VALUES
('冷蔵庫'),
('冷凍庫'),
('常温'),
('野菜室'),
('その他');
```

---

# 9. CREATE TABLE文

---

## 9.1 users

```sql
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    profile_image_url TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

---

## 9.2 user_settings

```sql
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
```

---

## 9.3 token_blacklist

```sql
CREATE TABLE token_blacklist (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

---

## 9.4 uploaded_files

```sql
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
```

---

## 9.5 categories

```sql
CREATE TABLE categories (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

---

## 9.6 storage_locations

```sql
CREATE TABLE storage_locations (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

---

## 9.7 ingredients

```sql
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
```

---

## 9.8 consumption_logs

```sql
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
```

---

## 9.9 disposal_logs

```sql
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
```

---

## 9.10 ingredient_templates

```sql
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
```

---

## 9.11 recipes

```sql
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
```

---

## 9.12 recipe_ingredients

```sql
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
```

---

## 9.13 recipe_steps

```sql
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
```

---

## 9.14 recipe_tags

```sql
CREATE TABLE recipe_tags (
    id BIGSERIAL PRIMARY KEY,
    recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,
    display_order INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT chk_recipe_tag_order CHECK (display_order > 0)
);
```

---

## 9.15 shopping_list_items

```sql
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
```

---

# 10. DROP TABLE文

外部キー制約があるため、子テーブルから順に削除する。

```sql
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
```

---

# 11. 代表的なSQL例

---

## 11.1 ユーザー登録

```sql
INSERT INTO users
(name, email, password_hash)
VALUES
('田中太郎', 'taro@example.com', '$2a$10$hashedpassword');
```

---

## 11.2 ユーザー初期設定登録

```sql
INSERT INTO user_settings
(user_id, theme, expiration_warning_days, low_stock_threshold, notification_enabled)
VALUES
(1, 'light', 3, 1, TRUE);
```

---

## 11.3 ログイン用ユーザー取得

```sql
SELECT
    id,
    name,
    email,
    password_hash,
    profile_image_url
FROM users
WHERE email = 'taro@example.com';
```

---

## 11.4 ログアウト時のトークン無効化

```sql
INSERT INTO token_blacklist
(user_id, token, expires_at)
VALUES
(1, 'xxxxx.yyyyy.zzzzz', '2026-06-01 18:00:00');
```

---

## 11.5 画像アップロード情報登録

```sql
INSERT INTO uploaded_files
(user_id, file_name, original_file_name, file_url, file_path, upload_type, content_type, file_size)
VALUES
(
    1,
    '20260601100000_sample.jpg',
    'sample.jpg',
    '/images/recipes/20260601100000_sample.jpg',
    '/upload/images/recipes/20260601100000_sample.jpg',
    'recipe',
    'image/jpeg',
    204800
);
```

---

## 11.6 食材一覧取得

```sql
SELECT
    i.id,
    i.name,
    c.name AS category_name,
    s.name AS storage_location_name,
    i.quantity,
    i.unit,
    i.expiration_date,
    i.image_url,
    i.memo,
    CASE
        WHEN i.expiration_date IS NULL THEN '未設定'
        WHEN i.expiration_date < CURRENT_DATE THEN '期限切れ'
        WHEN i.expiration_date <= CURRENT_DATE + us.expiration_warning_days THEN '期限間近'
        ELSE '通常'
    END AS expiration_status
FROM ingredients i
LEFT JOIN categories c
    ON i.category_id = c.id
LEFT JOIN storage_locations s
    ON i.storage_location_id = s.id
JOIN user_settings us
    ON i.user_id = us.user_id
WHERE i.user_id = 1
ORDER BY i.expiration_date ASC NULLS LAST;
```

---

## 11.7 食材登録

```sql
INSERT INTO ingredients
(user_id, name, category_id, storage_location_id, quantity, unit, expiration_date, image_url, memo)
VALUES
(1, '牛乳', 5, 1, 1, '本', '2026-06-05', '/images/ingredients/milk.jpg', '低脂肪');
```

---

## 11.8 最近登録した食材取得

```sql
SELECT
    id,
    name,
    quantity,
    unit,
    expiration_date,
    image_url
FROM ingredients
WHERE user_id = 1
ORDER BY created_at DESC
LIMIT 4;
```

---

## 11.9 期限間近食材取得

```sql
SELECT
    i.id,
    i.name,
    i.quantity,
    i.unit,
    i.expiration_date,
    i.image_url
FROM ingredients i
JOIN user_settings us
    ON i.user_id = us.user_id
WHERE i.user_id = 1
  AND i.expiration_date >= CURRENT_DATE
  AND i.expiration_date <= CURRENT_DATE + us.expiration_warning_days
ORDER BY i.expiration_date ASC;
```

---

## 11.10 残り少ない食材取得

```sql
SELECT
    i.id,
    i.name,
    i.quantity,
    i.unit
FROM ingredients i
JOIN user_settings us
    ON i.user_id = us.user_id
WHERE i.user_id = 1
  AND i.quantity > 0
  AND i.quantity <= us.low_stock_threshold
ORDER BY i.quantity ASC;
```

---

## 11.11 在庫切れ食材取得

```sql
SELECT
    id,
    name,
    quantity,
    unit
FROM ingredients
WHERE user_id = 1
  AND quantity = 0
ORDER BY updated_at DESC;
```

---

## 11.12 消費ログ登録

```sql
INSERT INTO consumption_logs
(user_id, ingredient_id, consumed_quantity, consumed_date, memo)
VALUES
(1, 2, 1, CURRENT_DATE, '朝食で使用');
```

---

## 11.13 消費後の在庫更新

```sql
UPDATE ingredients
SET
    quantity = quantity - 1,
    updated_at = CURRENT_TIMESTAMP
WHERE id = 2
  AND user_id = 1
  AND quantity >= 1;
```

---

## 11.14 廃棄ログ登録

```sql
INSERT INTO disposal_logs
(user_id, ingredient_id, disposed_quantity, disposed_date, reason, memo)
VALUES
(1, 2, 1, CURRENT_DATE, '消費期限切れ', '傷んでいたため');
```

---

## 11.15 廃棄後の在庫更新

```sql
UPDATE ingredients
SET
    quantity = quantity - 1,
    updated_at = CURRENT_TIMESTAMP
WHERE id = 2
  AND user_id = 1
  AND quantity >= 1;
```

---

## 11.16 買い物リスト一覧取得

```sql
SELECT
    sli.id,
    sli.name,
    sli.quantity,
    sli.unit,
    sli.is_purchased,
    sli.source_type,
    i.quantity AS current_quantity,
    i.unit AS current_unit,
    i.expiration_date
FROM shopping_list_items sli
LEFT JOIN ingredients i
    ON sli.ingredient_id = i.id
WHERE sli.user_id = 1
ORDER BY sli.is_purchased ASC, sli.created_at DESC;
```

---

## 11.17 レシピ一覧取得

```sql
SELECT
    r.id,
    r.title,
    r.subtitle,
    r.description,
    r.category,
    r.cooking_time_minutes,
    r.image_url,
    r.is_draft
FROM recipes r
WHERE r.user_id = 1
  AND r.is_draft = FALSE
ORDER BY r.created_at DESC;
```

---

## 11.18 レシピ詳細取得

```sql
SELECT
    id,
    title,
    subtitle,
    description,
    category,
    cooking_time_minutes,
    image_url,
    memo,
    is_draft
FROM recipes
WHERE id = 1
  AND user_id = 1;
```

---

## 11.19 レシピ使用食材取得

```sql
SELECT
    id,
    ingredient_name,
    required_quantity,
    unit,
    display_order
FROM recipe_ingredients
WHERE recipe_id = 1
ORDER BY display_order ASC;
```

---

## 11.20 レシピ手順取得

```sql
SELECT
    id,
    step_number,
    title,
    instruction
FROM recipe_steps
WHERE recipe_id = 1
ORDER BY step_number ASC;
```

---

## 11.21 レシピタグ取得

```sql
SELECT
    id,
    name,
    display_order
FROM recipe_tags
WHERE recipe_id = 1
ORDER BY display_order ASC;
```

---

## 11.22 レシピから買い物リスト追加

```sql
INSERT INTO shopping_list_items
(user_id, recipe_id, name, quantity, unit, source_type)
SELECT
    r.user_id,
    r.id,
    ri.ingredient_name,
    ri.required_quantity,
    ri.unit,
    'recipe'
FROM recipes r
JOIN recipe_ingredients ri
    ON r.id = ri.recipe_id
WHERE r.id = 1
  AND r.user_id = 1;
```

---

## 11.23 今週救った食材数取得

```sql
SELECT
    COALESCE(SUM(consumed_quantity), 0) AS weekly_saved_count
FROM consumption_logs
WHERE user_id = 1
  AND consumed_date >= date_trunc('week', CURRENT_DATE)
  AND consumed_date < date_trunc('week', CURRENT_DATE) + INTERVAL '7 days';
```

---

## 11.24 先週救った食材数取得

```sql
SELECT
    COALESCE(SUM(consumed_quantity), 0) AS last_week_saved_count
FROM consumption_logs
WHERE user_id = 1
  AND consumed_date >= date_trunc('week', CURRENT_DATE) - INTERVAL '7 days'
  AND consumed_date < date_trunc('week', CURRENT_DATE);
```

---

## 11.25 消費率・廃棄率取得

```sql
WITH consumed AS (
    SELECT COALESCE(SUM(consumed_quantity), 0) AS consumed_count
    FROM consumption_logs
    WHERE user_id = 1
      AND consumed_date >= date_trunc('month', CURRENT_DATE)
),
disposed AS (
    SELECT COALESCE(SUM(disposed_quantity), 0) AS disposed_count
    FROM disposal_logs
    WHERE user_id = 1
      AND disposed_date >= date_trunc('month', CURRENT_DATE)
)
SELECT
    consumed.consumed_count,
    disposed.disposed_count,
    CASE
        WHEN consumed.consumed_count + disposed.disposed_count = 0 THEN 0
        ELSE ROUND(
            consumed.consumed_count /
            (consumed.consumed_count + disposed.disposed_count) * 100,
            1
        )
    END AS consumption_rate,
    CASE
        WHEN consumed.consumed_count + disposed.disposed_count = 0 THEN 0
        ELSE ROUND(
            disposed.disposed_count /
            (consumed.consumed_count + disposed.disposed_count) * 100,
            1
        )
    END AS disposal_rate
FROM consumed, disposed;
```

---

## 11.26 最近の廃棄履歴取得

```sql
SELECT
    d.id,
    d.disposed_date,
    i.name AS ingredient_name,
    d.disposed_quantity,
    i.unit,
    d.reason
FROM disposal_logs d
JOIN ingredients i
    ON d.ingredient_id = i.id
WHERE d.user_id = 1
ORDER BY d.disposed_date DESC, d.created_at DESC
LIMIT 5;
```

---

## 11.27 月別消費・廃棄グラフ用データ取得

```sql
WITH monthly_consumed AS (
    SELECT
        TO_CHAR(consumed_date, 'YYYY-MM') AS month,
        SUM(consumed_quantity) AS consumed_count
    FROM consumption_logs
    WHERE user_id = 1
    GROUP BY TO_CHAR(consumed_date, 'YYYY-MM')
),
monthly_disposed AS (
    SELECT
        TO_CHAR(disposed_date, 'YYYY-MM') AS month,
        SUM(disposed_quantity) AS disposed_count
    FROM disposal_logs
    WHERE user_id = 1
    GROUP BY TO_CHAR(disposed_date, 'YYYY-MM')
)
SELECT
    COALESCE(mc.month, md.month) AS month,
    COALESCE(mc.consumed_count, 0) AS consumed_count,
    COALESCE(md.disposed_count, 0) AS disposed_count
FROM monthly_consumed mc
FULL OUTER JOIN monthly_disposed md
    ON mc.month = md.month
ORDER BY month;
```

---

## 11.28 よく廃棄される食材ランキング取得

```sql
SELECT
    i.name AS ingredient_name,
    SUM(d.disposed_quantity) AS disposed_count,
    i.unit
FROM disposal_logs d
JOIN ingredients i
    ON d.ingredient_id = i.id
WHERE d.user_id = 1
GROUP BY i.name, i.unit
ORDER BY disposed_count DESC
LIMIT 10;
```

---

# 12. 設計上の補足

---

## 12.1 ユーザー別データ管理

ログイン機能を実装するため、ユーザーごとに管理すべきテーブルには `user_id` を持たせる。

対象は以下である。

- ingredients
- consumption_logs
- disposal_logs
- ingredient_templates
- recipes
- shopping_list_items
- uploaded_files
- user_settings
- token_blacklist

API実装時は、URLでユーザーIDを受け取るのではなく、JWTからログイン中ユーザーIDを取得して検索条件に使用する。

---

## 12.2 categories と storage_locations は共通マスタ

カテゴリと保存場所は、初期データとして全ユーザー共通で利用する。

そのため、`categories` と `storage_locations` には `user_id` を持たせない。

ただし、将来的にユーザーごとにカテゴリや保存場所を自由に作成できるようにする場合は、`user_id` を追加する設計も検討する。

---

## 12.3 画像はDBに直接保存しない

画像ファイルそのものはDBに保存しない。

DBには以下の情報のみ保存する。

- 保存ファイル名
- 元ファイル名
- ファイルURL
- ファイルパス
- MIMEタイプ
- ファイルサイズ
- アップロード種別

食材・レシピ・プロフィール画像では、`image_url` または `profile_image_url` に画像URLを保存する。

---

## 12.4 パスワードは平文保存しない

`users.password_hash` には、ハッシュ化済みのパスワードを保存する。

平文パスワードはDBに保存しない。

---

## 12.5 期限状態は保存しない

期限切れ、期限間近、通常などの状態は、日付によって毎日変わる。

そのため、DBには保存せず、`expiration_date` と `user_settings.expiration_warning_days` から計算する。

---

## 12.6 在庫状態は保存しない

在庫なし、残り少ない、在庫ありなどの状態は、`quantity` と `user_settings.low_stock_threshold` から計算できる。

そのため、DBには保存しない。

---

## 12.7 消費・廃棄はトランザクションで処理する

消費登録・廃棄登録では、ログ登録と在庫数更新をセットで行う。

途中でどちらかが失敗した場合は、両方の処理を取り消す。

---

## 12.8 レシピ登録・更新はトランザクションで処理する

レシピ登録・更新では、以下の複数テーブルを同時に更新する。

- recipes
- recipe_ingredients
- recipe_steps
- recipe_tags

途中で失敗した場合は、すべてロールバックする。

---

## 12.9 レシピ食材は食材IDではなく食材名で管理する

レシピに必要な食材は、現在の在庫に登録されているとは限らない。

そのため、`recipe_ingredients` では `ingredient_id` ではなく `ingredient_name` を保持する。

---

## 12.10 買い物リストは食材・レシピと任意で紐づける

買い物リストは、以下の3パターンで追加される。

1. 手入力で追加
2. 在庫切れ・残り少ない食材から追加
3. レシピ詳細画面から追加

そのため、`shopping_list_items` では `ingredient_id` と `recipe_id` を任意項目として保持する。

---

## 12.11 token_blacklist は必須ではないが設計に含める

JWT認証では、ログアウト時にフロント側でトークンを削除するだけでも最低限のログアウトは実現できる。

ただし、ログアウト済みトークンをサーバー側でも無効化したい場合に備えて、`token_blacklist` を用意する。

研修開発で時間が足りない場合は、`token_blacklist` を使わず、フロント側のトークン削除のみで実装してもよい。

---

## 12.12 今後追加を検討するテーブル

今回の画面設計には含めないが、将来的に以下のテーブル追加を検討できる。

| テーブル名 | 用途 |
|---|---|
| recipe_favorites | お気に入りレシピ管理 |
| notifications | 通知履歴管理 |
| password_reset_tokens | パスワード再設定 |
| email_verification_tokens | メール認証 |
| user_categories | ユーザー独自カテゴリ |
| user_storage_locations | ユーザー独自保存場所 |

---

# 13. 備考

本DB定義書は、現在のAPI設計と画面設計に存在する機能をすべて実現することを前提としている。

そのため、以下を実装対象に含める。

- ユーザー登録
- ログイン
- ログアウト
- ユーザー別データ管理
- ユーザー設定
- 画像アップロード
- 食材管理
- 消費・廃棄管理
- 買い物リスト管理
- レシピ管理
- ダッシュボード集計

以上。