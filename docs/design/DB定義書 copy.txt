# 冷蔵庫食材レスキューアプリ DB定義書

## 目次

- [1. データベース概要](#1-データベース概要)
- [2. テーブル一覧](#2-テーブル一覧)
- [3. テーブル定義](#3-テーブル定義)
  - [3.1 categories：カテゴリテーブル](#31-categoriesカテゴリテーブル)
  - [3.2 storage_locations：保存場所テーブル](#32-storage_locations保存場所テーブル)
  - [3.3 ingredients：食材テーブル](#33-ingredients食材テーブル)
  - [3.4 consumption_logs：消費ログテーブル](#34-consumption_logs消費ログテーブル)
  - [3.5 disposal_logs：廃棄ログテーブル](#35-disposal_logs廃棄ログテーブル)
  - [3.6 recipes：レシピテーブル](#36-recipesレシピテーブル)
  - [3.7 recipe_ingredients：レシピ使用食材テーブル](#37-recipe_ingredientsレシピ使用食材テーブル)
  - [3.8 ingredient_templates：食材テンプレートテーブル](#38-ingredient_templates食材テンプレートテーブル)
  - [3.9 shopping_list_items：買い物リストテーブル](#39-shopping_list_items買い物リストテーブル)
- [4. リレーション定義](#4-リレーション定義)
- [5. コード値・判定値](#5-コード値判定値)
  - [5.1 期限状態](#51-期限状態)
  - [5.2 在庫状態](#52-在庫状態)
  - [5.3 購入済みフラグ](#53-購入済みフラグ)
- [6. 初期データ](#6-初期データ)
  - [6.1 カテゴリ初期データ](#61-カテゴリ初期データ)
  - [6.2 保存場所初期データ](#62-保存場所初期データ)
- [7. CREATE TABLE文](#7-create-table文)
- [8. DROP TABLE文](#8-drop-table文)
- [9. 設計上の補足](#9-設計上の補足)
  - [9.1 ingredientsは現在の在庫を管理する](#91-ingredientsは現在の在庫を管理する)
  - [9.2 消費・廃棄はログテーブルで管理する](#92-消費廃棄はログテーブルで管理する)
  - [9.3 ダッシュボード専用テーブルは作成しない](#93-ダッシュボード専用テーブルは作成しない)
  - [9.4 期限状態はDBに保存しない](#94-期限状態はdbに保存しない)
- [10. 優先度別使用テーブル](#10-優先度別使用テーブル)
  - [10.1 優先度A](#101-優先度a)
  - [10.2 優先度B](#102-優先度b)
  - [10.3 優先度C](#103-優先度c)
- [11. 画面別使用テーブル](#11-画面別使用テーブル)
  - [11.1 食材一覧画面](#111-食材一覧画面)
  - [11.2 食材登録画面](#112-食材登録画面)
  - [11.3 レシピ登録画面](#113-レシピ登録画面)
  - [11.4 レシピ詳細画面](#114-レシピ詳細画面)
  - [11.5 食品ロス削減状況画面](#115-食品ロス削減状況画面)
  - [11.6 レシピ一覧画面](#116-レシピ一覧画面)
  - [11.7 買い物リスト画面](#117-買い物リスト画面)
- [12. 代表的なSQL例](#12-代表的なsql例)
  - [12.1 食材一覧取得](#121-食材一覧取得)
  - [12.2 食材登録](#122-食材登録)
  - [12.3 食材更新](#123-食材更新)
  - [12.4 食材削除](#124-食材削除)
  - [12.5 食材名検索](#125-食材名検索)
  - [12.6 消費ログ登録](#126-消費ログ登録)
  - [12.7 消費後の在庫更新](#127-消費後の在庫更新)
  - [12.8 廃棄ログ登録](#128-廃棄ログ登録)
  - [12.9 廃棄後の在庫更新](#129-廃棄後の在庫更新)
  - [12.10 今月の消費数集計](#1210-今月の消費数集計)
  - [12.11 今月の廃棄数集計](#1211-今月の廃棄数集計)
  - [12.12 よく廃棄される食材ランキング](#1212-よく廃棄される食材ランキング)
  - [12.13 登録食材からレシピ提案](#1213-登録食材からレシピ提案)
- [13. 備考](#13-備考)

---
## 1. データベース概要

| 項目      | 内容                                 |
| ------- | ---------------------------------- |
| ドキュメント名 | 冷蔵庫食材レスキューアプリ DB定義書                |
| DB名     | fridge_rescue_db                   |
| 使用DB    | PostgreSQL                         |
| 使用技術    | Spring Boot、JdbcTemplate           |
| 作成目的    | アプリで使用するテーブル、カラム、リレーション、初期データを定義する |
| ユーザー管理  | ローカル環境前提のため対象外                     |
| 主キー方針   | 各テーブルに `id` を設定する                  |
| 日時管理    | `created_at`、`updated_at` を使用する    |

---

## 2. テーブル一覧

| No | テーブル名                | 論理名      | 概要                  | 優先度 |
| -: | -------------------- | -------- | ------------------- | --- |
|  1 | categories           | カテゴリ     | 食材カテゴリを管理する         | A   |
|  2 | storage_locations    | 保存場所     | 冷蔵庫・冷凍庫などの保存場所を管理する | B   |
|  3 | ingredients          | 食材       | 登録された食材の在庫情報を管理する   | A   |
|  4 | consumption_logs     | 消費ログ     | 食材を消費した履歴を管理する      | A   |
|  5 | disposal_logs        | 廃棄ログ     | 食材を廃棄した履歴を管理する      | A   |
|  6 | recipes              | レシピ      | レシピ情報を管理する          | A   |
|  7 | recipe_ingredients   | レシピ使用食材  | レシピに必要な食材を管理する      | A   |
|  8 | ingredient_templates | 食材テンプレート | よく登録する食材情報を管理する     | A   |
|  9 | shopping_list_items  | 買い物リスト   | 買い物リスト情報を管理する       | B/C |

---

# 3. テーブル定義

---

## 3.1 categories：カテゴリテーブル

### テーブル概要

食材のカテゴリ情報を管理する。
例：野菜、肉、魚、乳製品、調味料など。

### カラム定義

| No | カラム名       | 論理名    | 型            | PK | FK | NOT NULL | デフォルト             | 備考     |
| -: | ---------- | ------ | ------------ | -- | -- | -------- | ----------------- | ------ |
|  1 | id         | カテゴリID | BIGSERIAL    | ○  |    | ○        |                   | 自動採番   |
|  2 | name       | カテゴリ名  | VARCHAR(100) |    |    | ○        |                   | 一意制約あり |
|  3 | created_at | 作成日時   | TIMESTAMP    |    |    | ○        | CURRENT_TIMESTAMP |        |
|  4 | updated_at | 更新日時   | TIMESTAMP    |    |    | ○        | CURRENT_TIMESTAMP |        |

### 制約

| 制約種別   | 内容   |
| ------ | ---- |
| PK     | id   |
| UNIQUE | name |

---

## 3.2 storage_locations：保存場所テーブル

### テーブル概要

食材の保存場所を管理する。
例：冷蔵庫、冷凍庫、野菜室、常温など。

### カラム定義

| No | カラム名       | 論理名    | 型            | PK | FK | NOT NULL | デフォルト             | 備考     |
| -: | ---------- | ------ | ------------ | -- | -- | -------- | ----------------- | ------ |
|  1 | id         | 保存場所ID | BIGSERIAL    | ○  |    | ○        |                   | 自動採番   |
|  2 | name       | 保存場所名  | VARCHAR(100) |    |    | ○        |                   | 一意制約あり |
|  3 | created_at | 作成日時   | TIMESTAMP    |    |    | ○        | CURRENT_TIMESTAMP |        |
|  4 | updated_at | 更新日時   | TIMESTAMP    |    |    | ○        | CURRENT_TIMESTAMP |        |

### 制約

| 制約種別   | 内容   |
| ------ | ---- |
| PK     | id   |
| UNIQUE | name |

---

## 3.3 ingredients：食材テーブル

### テーブル概要

登録された食材の現在の在庫状態を管理する。
食材名、カテゴリ、保存場所、在庫数、賞味期限などを保持する。

### カラム定義

| No | カラム名                | 論理名    | 型             | PK | FK | NOT NULL | デフォルト             | 備考                      |
| -: | ------------------- | ------ | ------------- | -- | -- | -------- | ----------------- | ----------------------- |
|  1 | id                  | 食材ID   | BIGSERIAL     | ○  |    | ○        |                   | 自動採番                    |
|  2 | name                | 食材名    | VARCHAR(100)  |    |    | ○        |                   | 例：卵、牛乳、玉ねぎ              |
|  3 | category_id         | カテゴリID | BIGINT        |    | ○  |          |                   | categories.idを参照        |
|  4 | storage_location_id | 保存場所ID | BIGINT        |    | ○  |          |                   | storage_locations.idを参照 |
|  5 | quantity            | 在庫数    | NUMERIC(10,2) |    |    | ○        | 0                 | 小数対応                    |
|  6 | unit                | 単位     | VARCHAR(20)   |    |    | ○        | '個'               | 例：個、本、g、ml              |
|  7 | expiration_date     | 賞味期限   | DATE          |    |    |          |                   | 未設定も可                   |
|  8 | memo                | メモ     | TEXT          |    |    |          |                   | 任意入力                    |
|  9 | created_at          | 作成日時   | TIMESTAMP     |    |    | ○        | CURRENT_TIMESTAMP |                         |
| 10 | updated_at          | 更新日時   | TIMESTAMP     |    |    | ○        | CURRENT_TIMESTAMP |                         |

### 制約

| 制約種別 | 内容                                          |
| ---- | ------------------------------------------- |
| PK   | id                                          |
| FK   | category_id → categories(id)                |
| FK   | storage_location_id → storage_locations(id) |

### 補足

期限状態はDBに保存しない。
アプリ側またはSQL側で `expiration_date` から計算する。

| 期限状態 | 判定条件                                                                    |
| ---- | ----------------------------------------------------------------------- |
| 期限切れ | expiration_date < CURRENT_DATE                                          |
| 期限間近 | expiration_date >= CURRENT_DATE AND expiration_date <= CURRENT_DATE + 3 |
| 通常   | expiration_date > CURRENT_DATE + 3                                      |
| 未設定  | expiration_date IS NULL                                                 |

---

## 3.4 consumption_logs：消費ログテーブル

### テーブル概要

食材を消費した履歴を管理する。
消費登録後、対象食材の `ingredients.quantity` を減らす。

### カラム定義

| No | カラム名              | 論理名    | 型             | PK | FK | NOT NULL | デフォルト             | 備考                |
| -: | ----------------- | ------ | ------------- | -- | -- | -------- | ----------------- | ----------------- |
|  1 | id                | 消費ログID | BIGSERIAL     | ○  |    | ○        |                   | 自動採番              |
|  2 | ingredient_id     | 食材ID   | BIGINT        |    | ○  | ○        |                   | ingredients.idを参照 |
|  3 | consumed_quantity | 消費数    | NUMERIC(10,2) |    |    | ○        |                   |                   |
|  4 | consumed_date     | 消費日    | DATE          |    |    | ○        | CURRENT_DATE      |                   |
|  5 | memo              | メモ     | TEXT          |    |    |          |                   | 任意入力              |
|  6 | created_at        | 作成日時   | TIMESTAMP     |    |    | ○        | CURRENT_TIMESTAMP |                   |

### 制約

| 制約種別      | 内容                              |
| --------- | ------------------------------- |
| PK        | id                              |
| FK        | ingredient_id → ingredients(id) |
| ON DELETE | CASCADE                         |

### 補足

消費登録時は、以下の2処理をトランザクションで行う。

1. `consumption_logs` に消費履歴を登録する
2. `ingredients.quantity` を減算する

---

## 3.5 disposal_logs：廃棄ログテーブル

### テーブル概要

食材を廃棄した履歴を管理する。
食品ロス削減状況画面の集計にも使用する。

### カラム定義

| No | カラム名              | 論理名    | 型             | PK | FK | NOT NULL | デフォルト             | 備考                |
| -: | ----------------- | ------ | ------------- | -- | -- | -------- | ----------------- | ----------------- |
|  1 | id                | 廃棄ログID | BIGSERIAL     | ○  |    | ○        |                   | 自動採番              |
|  2 | ingredient_id     | 食材ID   | BIGINT        |    | ○  | ○        |                   | ingredients.idを参照 |
|  3 | disposed_quantity | 廃棄数    | NUMERIC(10,2) |    |    | ○        |                   |                   |
|  4 | disposed_date     | 廃棄日    | DATE          |    |    | ○        | CURRENT_DATE      |                   |
|  5 | reason            | 廃棄理由   | VARCHAR(255)  |    |    |          |                   | 例：期限切れ、傷み、余り      |
|  6 | memo              | メモ     | TEXT          |    |    |          |                   | 任意入力              |
|  7 | created_at        | 作成日時   | TIMESTAMP     |    |    | ○        | CURRENT_TIMESTAMP |                   |

### 制約

| 制約種別      | 内容                              |
| --------- | ------------------------------- |
| PK        | id                              |
| FK        | ingredient_id → ingredients(id) |
| ON DELETE | CASCADE                         |

### 補足

廃棄登録時は、以下の2処理をトランザクションで行う。

1. `disposal_logs` に廃棄履歴を登録する
2. `ingredients.quantity` を減算する

---

## 3.6 recipes：レシピテーブル

### テーブル概要

食材を使い切るためのレシピ情報を管理する。

### カラム定義

| No | カラム名        | 論理名   | 型            | PK | FK | NOT NULL | デフォルト             | 備考    |
| -: | ----------- | ----- | ------------ | -- | -- | -------- | ----------------- | ----- |
|  1 | id          | レシピID | BIGSERIAL    | ○  |    | ○        |                   | 自動採番  |
|  2 | name        | レシピ名  | VARCHAR(100) |    |    | ○        |                   |       |
|  3 | description | 作り方   | TEXT         |    |    |          |                   | レシピ本文 |
|  4 | memo        | メモ    | TEXT         |    |    |          |                   | 任意入力  |
|  5 | created_at  | 作成日時  | TIMESTAMP    |    |    | ○        | CURRENT_TIMESTAMP |       |
|  6 | updated_at  | 更新日時  | TIMESTAMP    |    |    | ○        | CURRENT_TIMESTAMP |       |

### 制約

| 制約種別 | 内容 |
| ---- | -- |
| PK   | id |

---

## 3.7 recipe_ingredients：レシピ使用食材テーブル

### テーブル概要

レシピに必要な食材を管理する。
1つのレシピに複数の食材を紐づけるためのテーブル。

### カラム定義

| No | カラム名              | 論理名       | 型             | PK | FK | NOT NULL | デフォルト | 備考            |
| -: | ----------------- | --------- | ------------- | -- | -- | -------- | ----- | ------------- |
|  1 | id                | レシピ使用食材ID | BIGSERIAL     | ○  |    | ○        |       | 自動採番          |
|  2 | recipe_id         | レシピID     | BIGINT        |    | ○  | ○        |       | recipes.idを参照 |
|  3 | ingredient_name   | 使用食材名     | VARCHAR(100)  |    |    | ○        |       | 食材名で管理        |
|  4 | required_quantity | 必要数       | NUMERIC(10,2) |    |    |          |       | 任意            |
|  5 | unit              | 単位        | VARCHAR(20)   |    |    |          |       | 例：個、g、ml      |

### 制約

| 制約種別      | 内容                      |
| --------- | ----------------------- |
| PK        | id                      |
| FK        | recipe_id → recipes(id) |
| ON DELETE | CASCADE                 |

### 補足

`ingredient_id` ではなく `ingredient_name` で持つ。
理由は、レシピに必要な食材が必ずしも現在の在庫に登録されているとは限らないため。

---

## 3.8 ingredient_templates：食材テンプレートテーブル

### テーブル概要

よく登録する食材をテンプレートとして管理する。
テンプレートから食材登録画面へ呼び出して、`ingredients` に登録する。

### カラム定義

| No | カラム名                | 論理名      | 型             | PK | FK | NOT NULL | デフォルト             | 備考                      |
| -: | ------------------- | -------- | ------------- | -- | -- | -------- | ----------------- | ----------------------- |
|  1 | id                  | テンプレートID | BIGSERIAL     | ○  |    | ○        |                   | 自動採番                    |
|  2 | name                | 食材名      | VARCHAR(100)  |    |    | ○        |                   |                         |
|  3 | category_id         | カテゴリID   | BIGINT        |    | ○  |          |                   | categories.idを参照        |
|  4 | storage_location_id | 保存場所ID   | BIGINT        |    | ○  |          |                   | storage_locations.idを参照 |
|  5 | default_quantity    | 初期在庫数    | NUMERIC(10,2) |    |    |          | 1                 |                         |
|  6 | unit                | 単位       | VARCHAR(20)   |    |    |          | '個'               |                         |
|  7 | memo                | メモ       | TEXT          |    |    |          |                   | 任意入力                    |
|  8 | created_at          | 作成日時     | TIMESTAMP     |    |    | ○        | CURRENT_TIMESTAMP |                         |
|  9 | updated_at          | 更新日時     | TIMESTAMP     |    |    | ○        | CURRENT_TIMESTAMP |                         |

### 制約

| 制約種別 | 内容                                          |
| ---- | ------------------------------------------- |
| PK   | id                                          |
| FK   | category_id → categories(id)                |
| FK   | storage_location_id → storage_locations(id) |

---

## 3.9 shopping_list_items：買い物リストテーブル

### テーブル概要

買い物リストに追加された食材情報を管理する。
購入済み登録にも対応する。

### カラム定義

| No | カラム名         | 論理名      | 型             | PK | FK | NOT NULL | デフォルト             | 備考        |
| -: | ------------ | -------- | ------------- | -- | -- | -------- | ----------------- | --------- |
|  1 | id           | 買い物リストID | BIGSERIAL     | ○  |    | ○        |                   | 自動採番      |
|  2 | name         | 食材名      | VARCHAR(100)  |    |    | ○        |                   |           |
|  3 | quantity     | 個数       | NUMERIC(10,2) |    |    |          | 1                 |           |
|  4 | unit         | 単位       | VARCHAR(20)   |    |    |          | '個'               |           |
|  5 | is_purchased | 購入済みフラグ  | BOOLEAN       |    |    | ○        | FALSE             | true：購入済み |
|  6 | memo         | メモ       | TEXT          |    |    |          |                   | 任意入力      |
|  7 | created_at   | 作成日時     | TIMESTAMP     |    |    | ○        | CURRENT_TIMESTAMP |           |
|  8 | updated_at   | 更新日時     | TIMESTAMP     |    |    | ○        | CURRENT_TIMESTAMP |           |

### 制約

| 制約種別 | 内容 |
| ---- | -- |
| PK   | id |

---

# 4. リレーション定義

| No | 親テーブル             | 子テーブル                | 関連  | 内容                      |
| -: | ----------------- | -------------------- | --- | ----------------------- |
|  1 | categories        | ingredients          | 1対多 | 1つのカテゴリに複数の食材が属する       |
|  2 | storage_locations | ingredients          | 1対多 | 1つの保存場所に複数の食材が属する       |
|  3 | ingredients       | consumption_logs     | 1対多 | 1つの食材に複数の消費履歴が紐づく       |
|  4 | ingredients       | disposal_logs        | 1対多 | 1つの食材に複数の廃棄履歴が紐づく       |
|  5 | recipes           | recipe_ingredients   | 1対多 | 1つのレシピに複数の使用食材が紐づく      |
|  6 | categories        | ingredient_templates | 1対多 | 1つのカテゴリに複数のテンプレート食材が属する |
|  7 | storage_locations | ingredient_templates | 1対多 | 1つの保存場所に複数のテンプレート食材が属する |

---

# 5. コード値・判定値

## 5.1 期限状態

期限状態はDBに保存せず、賞味期限から計算する。

| 表示名  | 判定条件                                                                    |
| ---- | ----------------------------------------------------------------------- |
| 期限切れ | expiration_date < CURRENT_DATE                                          |
| 期限間近 | expiration_date >= CURRENT_DATE AND expiration_date <= CURRENT_DATE + 3 |
| 通常   | expiration_date > CURRENT_DATE + 3                                      |
| 未設定  | expiration_date IS NULL                                                 |

---

## 5.2 在庫状態

在庫状態はDBに保存せず、在庫数から計算する。

| 表示名  | 判定条件          |
| ---- | ------------- |
| 在庫あり | quantity > 0  |
| 在庫切れ | quantity <= 0 |

---

## 5.3 購入済みフラグ

`shopping_list_items.is_purchased` で管理する。

| 値     | 意味   |
| ----- | ---- |
| false | 未購入  |
| true  | 購入済み |

---

# 6. 初期データ

## 6.1 カテゴリ初期データ

| id | name |
| -: | ---- |
|  1 | 野菜   |
|  2 | 肉    |
|  3 | 魚    |
|  4 | 乳製品  |
|  5 | 卵    |
|  6 | 飲料   |
|  7 | 調味料  |
|  8 | 冷凍食品 |
|  9 | その他  |

### INSERT文

```sql
INSERT INTO categories (name) VALUES
('野菜'),
('肉'),
('魚'),
('乳製品'),
('卵'),
('飲料'),
('調味料'),
('冷凍食品'),
('その他');
```

---

## 6.2 保存場所初期データ

| id | name |
| -: | ---- |
|  1 | 冷蔵庫  |
|  2 | 冷凍庫  |
|  3 | 野菜室  |
|  4 | 常温   |
|  5 | その他  |

### INSERT文

```sql
INSERT INTO storage_locations (name) VALUES
('冷蔵庫'),
('冷凍庫'),
('野菜室'),
('常温'),
('その他');
```

---

# 7. CREATE TABLE文

```sql
CREATE TABLE categories (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE storage_locations (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE ingredients (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category_id BIGINT REFERENCES categories(id),
    storage_location_id BIGINT REFERENCES storage_locations(id),
    quantity NUMERIC(10,2) NOT NULL DEFAULT 0,
    unit VARCHAR(20) NOT NULL DEFAULT '個',
    expiration_date DATE,
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE consumption_logs (
    id BIGSERIAL PRIMARY KEY,
    ingredient_id BIGINT NOT NULL REFERENCES ingredients(id) ON DELETE CASCADE,
    consumed_quantity NUMERIC(10,2) NOT NULL,
    consumed_date DATE NOT NULL DEFAULT CURRENT_DATE,
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE disposal_logs (
    id BIGSERIAL PRIMARY KEY,
    ingredient_id BIGINT NOT NULL REFERENCES ingredients(id) ON DELETE CASCADE,
    disposed_quantity NUMERIC(10,2) NOT NULL,
    disposed_date DATE NOT NULL DEFAULT CURRENT_DATE,
    reason VARCHAR(255),
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE recipes (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE recipe_ingredients (
    id BIGSERIAL PRIMARY KEY,
    recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    ingredient_name VARCHAR(100) NOT NULL,
    required_quantity NUMERIC(10,2),
    unit VARCHAR(20)
);

CREATE TABLE ingredient_templates (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category_id BIGINT REFERENCES categories(id),
    storage_location_id BIGINT REFERENCES storage_locations(id),
    default_quantity NUMERIC(10,2) DEFAULT 1,
    unit VARCHAR(20) DEFAULT '個',
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE shopping_list_items (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    quantity NUMERIC(10,2) DEFAULT 1,
    unit VARCHAR(20) DEFAULT '個',
    is_purchased BOOLEAN NOT NULL DEFAULT FALSE,
    memo TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

---

# 8. DROP TABLE文

作り直す場合は、外部キーの関係があるため以下の順番で削除する。

```sql
DROP TABLE IF EXISTS shopping_list_items;
DROP TABLE IF EXISTS ingredient_templates;
DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS disposal_logs;
DROP TABLE IF EXISTS consumption_logs;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS storage_locations;
DROP TABLE IF EXISTS categories;
```

---

# 9. 設計上の補足

## 9.1 ingredientsは現在の在庫を管理する

`ingredients` テーブルは、現在冷蔵庫にある食材の状態を管理する。

主に以下の情報を保持する。

* 食材名
* 現在の在庫数
* 単位
* 賞味期限
* カテゴリ
* 保存場所
* メモ

---

## 9.2 消費・廃棄はログテーブルで管理する

消費や廃棄の履歴は、`ingredients` に直接持たせない。

| 内容     | 使用テーブル           |
| ------ | ---------------- |
| 消費した履歴 | consumption_logs |
| 廃棄した履歴 | disposal_logs    |

これにより、食品ロス削減状況画面で集計しやすくなる。

---

## 9.3 ダッシュボード専用テーブルは作成しない

食品ロス削減状況画面の以下の項目は、ログテーブルから集計する。

| 表示項目         | 使用テーブル                               |
| ------------ | ------------------------------------ |
| 今月の消費食材数     | consumption_logs                     |
| 今月の廃棄食材数     | disposal_logs                        |
| 消費率          | consumption_logs、disposal_logs       |
| 廃棄率          | consumption_logs、disposal_logs       |
| よく余る食材ランキング  | disposal_logs、ingredients            |
| 期限切れしやすいカテゴリ | disposal_logs、ingredients、categories |

---

## 9.4 期限状態はDBに保存しない

期限状態は日付によって毎日変わるため、DBに保存しない。

例：

* 通常
* 期限間近
* 期限切れ

これらの状態は、画面表示時に `expiration_date` から判定する。

---

# 10. 優先度別使用テーブル

## 10.1 優先度A

| 機能            | 使用テーブル                           |
| ------------- | -------------------------------- |
| 食材登録・一覧・編集・削除 | ingredients                      |
| 賞味期限表示        | ingredients                      |
| 期限状態表示        | ingredients                      |
| 期限間近の強調表示     | ingredients                      |
| カテゴリ登録        | categories                       |
| 在庫数管理         | ingredients                      |
| 消費登録          | consumption_logs、ingredients     |
| 廃棄登録          | disposal_logs、ingredients        |
| 廃棄履歴表示        | disposal_logs                    |
| レシピ登録         | recipes、recipe_ingredients       |
| テンプレート登録      | ingredient_templates             |
| テンプレートから食材追加  | ingredient_templates、ingredients |
| 集計情報表示        | consumption_logs、disposal_logs   |
| 食材名検索         | ingredients                      |

---

## 10.2 優先度B

| 機能            | 使用テーブル                                   |
| ------------- | ---------------------------------------- |
| カテゴリ別表示       | ingredients、categories                   |
| カテゴリ編集・削除     | categories                               |
| 保存場所登録        | storage_locations                        |
| 保存場所別表示       | ingredients、storage_locations            |
| 消費履歴表示        | consumption_logs                         |
| 買い物リスト追加      | shopping_list_items                      |
| 買い物リスト一覧表示    | shopping_list_items                      |
| 登録食材からレシピ提案   | ingredients、recipes、recipe_ingredients   |
| 期限間近食材を優先した提案 | ingredients、recipes、recipe_ingredients   |
| グラフ表示         | consumption_logs、disposal_logs           |
| 条件絞り込み        | ingredients、categories、storage_locations |
| 並び替え          | ingredients                              |

---

## 10.3 優先度C

| 機能             | 使用テーブル                               |
| -------------- | ------------------------------------ |
| 在庫不足時の追加提案     | ingredients、shopping_list_items      |
| 購入済み登録         | shopping_list_items                  |
| よく余る食材ランキング    | disposal_logs、ingredients            |
| 期限切れしやすいカテゴリ表示 | disposal_logs、ingredients、categories |

---

# 11. 画面別使用テーブル

## 11.1 食材一覧画面

| 画面項目  | 使用テーブル・項目                                           |
| ----- | --------------------------------------------------- |
| 食材名   | ingredients.name                                    |
| 賞味期限  | ingredients.expiration_date                         |
| 個数    | ingredients.quantity                                |
| 単位    | ingredients.unit                                    |
| カテゴリ  | categories.name                                     |
| 保存場所  | storage_locations.name                              |
| 期限状態  | ingredients.expiration_date から計算                    |
| 消費ボタン | consumption_logs、ingredients                        |
| 廃棄ボタン | disposal_logs、ingredients                           |
| 更新ボタン | ingredients                                         |
| 検索欄   | ingredients.name                                    |
| 絞り込み  | ingredients、categories、storage_locations            |
| 並び替え  | ingredients.expiration_date、ingredients.quantity など |

---

## 11.2 食材登録画面

| 画面項目       | 使用テーブル・項目                   |
| ---------- | --------------------------- |
| 食材名        | ingredients.name            |
| 賞味期限       | ingredients.expiration_date |
| 個数         | ingredients.quantity        |
| 単位         | ingredients.unit            |
| カテゴリ       | categories                  |
| 保存場所       | storage_locations           |
| メモ         | ingredients.memo            |
| テンプレート呼び出し | ingredient_templates        |
| 登録ボタン      | ingredients                 |
| テンプレ登録ボタン  | ingredient_templates        |

---

## 11.3 レシピ登録画面

| 画面項目  | 使用テーブル・項目                            |
| ----- | ------------------------------------ |
| レシピ名  | recipes.name                         |
| 作り方   | recipes.description                  |
| メモ    | recipes.memo                         |
| 使用食材  | recipe_ingredients.ingredient_name   |
| 必要数   | recipe_ingredients.required_quantity |
| 単位    | recipe_ingredients.unit              |
| 登録ボタン | recipes、recipe_ingredients           |

---

## 11.4 レシピ詳細画面

| 画面項目  | 使用テーブル・項目                            |
| ----- | ------------------------------------ |
| レシピ名  | recipes.name                         |
| 作り方   | recipes.description                  |
| メモ    | recipes.memo                         |
| 使用食材名 | recipe_ingredients.ingredient_name   |
| 必要数   | recipe_ingredients.required_quantity |
| 単位    | recipe_ingredients.unit              |

---

## 11.5 食品ロス削減状況画面

| 画面項目     | 使用テーブル・項目                           |
| -------- | ----------------------------------- |
| 廃棄日      | disposal_logs.disposed_date         |
| 廃棄食材名    | ingredients.name                    |
| 廃棄数      | disposal_logs.disposed_quantity     |
| 廃棄理由     | disposal_logs.reason                |
| 廃棄メモ     | disposal_logs.memo                  |
| 消費日      | consumption_logs.consumed_date      |
| 消費食材名    | ingredients.name                    |
| 消費数      | consumption_logs.consumed_quantity  |
| 消費メモ     | consumption_logs.memo               |
| 今月の消費食材数 | consumption_logs から集計               |
| 今月の廃棄食材数 | disposal_logs から集計                  |
| 消費率      | consumption_logs、disposal_logs から計算 |
| 廃棄率      | consumption_logs、disposal_logs から計算 |

---

## 11.6 レシピ一覧画面

| 画面項目       | 使用テーブル・項目    |
| ---------- | ------------ |
| レシピ名       | recipes.name |
| ページ番号      | アプリ側で制御      |
| ページ切り替えボタン | アプリ側で制御      |

---

## 11.7 買い物リスト画面

| 画面項目       | 使用テーブル・項目                        |
| ---------- | -------------------------------- |
| 食材名        | shopping_list_items.name         |
| 個数         | shopping_list_items.quantity     |
| 単位         | shopping_list_items.unit         |
| 購入済み状態     | shopping_list_items.is_purchased |
| メモ         | shopping_list_items.memo         |
| お気に入り追加ボタン | shopping_list_items              |
| 購入済み登録     | shopping_list_items.is_purchased |

---

# 12. 代表的なSQL例

## 12.1 食材一覧取得

```sql
SELECT
    i.id,
    i.name,
    i.quantity,
    i.unit,
    i.expiration_date,
    i.memo,
    c.name AS category_name,
    s.name AS storage_location_name
FROM ingredients i
LEFT JOIN categories c
    ON i.category_id = c.id
LEFT JOIN storage_locations s
    ON i.storage_location_id = s.id
ORDER BY i.expiration_date ASC;
```

---

## 12.2 食材登録

```sql
INSERT INTO ingredients (
    name,
    category_id,
    storage_location_id,
    quantity,
    unit,
    expiration_date,
    memo
) VALUES (?, ?, ?, ?, ?, ?, ?);
```

---

## 12.3 食材更新

```sql
UPDATE ingredients
SET
    name = ?,
    category_id = ?,
    storage_location_id = ?,
    quantity = ?,
    unit = ?,
    expiration_date = ?,
    memo = ?,
    updated_at = CURRENT_TIMESTAMP
WHERE id = ?;
```

---

## 12.4 食材削除

```sql
DELETE FROM ingredients
WHERE id = ?;
```

---

## 12.5 食材名検索

```sql
SELECT
    i.id,
    i.name,
    i.quantity,
    i.unit,
    i.expiration_date,
    c.name AS category_name,
    s.name AS storage_location_name
FROM ingredients i
LEFT JOIN categories c
    ON i.category_id = c.id
LEFT JOIN storage_locations s
    ON i.storage_location_id = s.id
WHERE i.name ILIKE ?
ORDER BY i.expiration_date ASC;
```

---

## 12.6 消費ログ登録

```sql
INSERT INTO consumption_logs (
    ingredient_id,
    consumed_quantity,
    consumed_date,
    memo
) VALUES (?, ?, ?, ?);
```

---

## 12.7 消費後の在庫更新

```sql
UPDATE ingredients
SET
    quantity = quantity - ?,
    updated_at = CURRENT_TIMESTAMP
WHERE id = ?;
```

---

## 12.8 廃棄ログ登録

```sql
INSERT INTO disposal_logs (
    ingredient_id,
    disposed_quantity,
    disposed_date,
    reason,
    memo
) VALUES (?, ?, ?, ?, ?);
```

---

## 12.9 廃棄後の在庫更新

```sql
UPDATE ingredients
SET
    quantity = quantity - ?,
    updated_at = CURRENT_TIMESTAMP
WHERE id = ?;
```

---

## 12.10 今月の消費数集計

```sql
SELECT COALESCE(SUM(consumed_quantity), 0) AS total_consumed
FROM consumption_logs
WHERE consumed_date >= DATE_TRUNC('month', CURRENT_DATE);
```

---

## 12.11 今月の廃棄数集計

```sql
SELECT COALESCE(SUM(disposed_quantity), 0) AS total_disposed
FROM disposal_logs
WHERE disposed_date >= DATE_TRUNC('month', CURRENT_DATE);
```

---

## 12.12 よく廃棄される食材ランキング

```sql
SELECT
    i.name,
    SUM(d.disposed_quantity) AS total_disposed
FROM disposal_logs d
JOIN ingredients i
    ON d.ingredient_id = i.id
GROUP BY i.name
ORDER BY total_disposed DESC;
```

---

## 12.13 登録食材からレシピ提案

```sql
SELECT DISTINCT
    r.id,
    r.name,
    r.description,
    r.memo
FROM recipes r
JOIN recipe_ingredients ri
    ON r.id = ri.recipe_id
JOIN ingredients i
    ON ri.ingredient_name = i.name
WHERE i.quantity > 0;
```

---

# 13. 備考

本DB設計では、ローカル環境での研修開発を想定しているため、ユーザー管理機能は対象外とする。
また、期限状態や在庫状態など、日付や数量によって変化する値はDBに保存せず、画面表示時またはSQL実行時に計算する。

食材の現在状態は `ingredients` に保持し、消費・廃棄などの履歴は `consumption_logs`、`disposal_logs` に分けて管理する。
これにより、食品ロス削減状況画面での集計やランキング表示を行いやすくする。

以上。
