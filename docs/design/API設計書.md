# 冷蔵庫食材レスキューアプリ API設計書

## 目次

* [1. API設計概要](#1-api設計概要)

  * [1.1 前提](#11-前提)
  * [1.2 API設計方針](#12-api設計方針)
  * [1.3 共通URL設計](#13-共通url設計)
* [2. API一覧](#2-api一覧)

  * [2.1 食材API](#21-食材api)
  * [2.2 カテゴリAPI](#22-カテゴリapi)
  * [2.3 保存場所API](#23-保存場所api)
  * [2.4 消費API](#24-消費api)
  * [2.5 廃棄API](#25-廃棄api)
  * [2.6 レシピAPI](#26-レシピapi)
  * [2.7 食材テンプレートAPI](#27-食材テンプレートapi)
  * [2.8 買い物リストAPI](#28-買い物リストapi)
  * [2.9 ダッシュボードAPI](#29-ダッシュボードapi)
* [3. 優先度Aで最初に作成するAPI](#3-優先度aで最初に作成するapi)
* [4. API詳細設計：食材API](#4-api詳細設計食材api)

  * [4.1 食材一覧取得](#41-食材一覧取得)
  * [4.2 食材詳細取得](#42-食材詳細取得)
  * [4.3 食材登録](#43-食材登録)
  * [4.4 食材更新](#44-食材更新)
  * [4.5 食材削除](#45-食材削除)
  * [4.6 期限間近食材取得](#46-期限間近食材取得)
  * [4.7 在庫切れ食材取得](#47-在庫切れ食材取得)
* [5. API詳細設計：カテゴリAPI](#5-api詳細設計カテゴリapi)

  * [5.1 カテゴリ一覧取得](#51-カテゴリ一覧取得)
  * [5.2 カテゴリ登録](#52-カテゴリ登録)
  * [5.3 カテゴリ更新](#53-カテゴリ更新)
  * [5.4 カテゴリ削除](#54-カテゴリ削除)
* [6. API詳細設計：保存場所API](#6-api詳細設計保存場所api)

  * [6.1 保存場所一覧取得](#61-保存場所一覧取得)
  * [6.2 保存場所登録](#62-保存場所登録)
  * [6.3 保存場所更新](#63-保存場所更新)
  * [6.4 保存場所削除](#64-保存場所削除)
* [7. API詳細設計：消費API](#7-api詳細設計消費api)

  * [7.1 消費登録](#71-消費登録)
  * [7.2 消費履歴一覧取得](#72-消費履歴一覧取得)
  * [7.3 食材別消費履歴取得](#73-食材別消費履歴取得)
* [8. API詳細設計：廃棄API](#8-api詳細設計廃棄api)

  * [8.1 廃棄登録](#81-廃棄登録)
  * [8.2 廃棄履歴一覧取得](#82-廃棄履歴一覧取得)
  * [8.3 食材別廃棄履歴取得](#83-食材別廃棄履歴取得)
* [9. API詳細設計：レシピAPI](#9-api詳細設計レシピapi)

  * [9.1 レシピ一覧取得](#91-レシピ一覧取得)
  * [9.2 レシピ詳細取得](#92-レシピ詳細取得)
  * [9.3 レシピ登録](#93-レシピ登録)
  * [9.4 レシピ更新](#94-レシピ更新)
  * [9.5 レシピ削除](#95-レシピ削除)
  * [9.6 登録食材からレシピ提案](#96-登録食材からレシピ提案)
  * [9.7 期限間近食材優先レシピ提案](#97-期限間近食材優先レシピ提案)
* [10. API詳細設計：食材テンプレートAPI](#10-api詳細設計食材テンプレートapi)

  * [10.1 テンプレート一覧取得](#101-テンプレート一覧取得)
  * [10.2 テンプレート登録](#102-テンプレート登録)
  * [10.3 テンプレート更新](#103-テンプレート更新)
  * [10.4 テンプレート削除](#104-テンプレート削除)
  * [10.5 テンプレートから食材追加](#105-テンプレートから食材追加)
* [11. API詳細設計：買い物リストAPI](#11-api詳細設計買い物リストapi)

  * [11.1 買い物リスト一覧取得](#111-買い物リスト一覧取得)
  * [11.2 買い物リスト追加](#112-買い物リスト追加)
  * [11.3 買い物リスト更新](#113-買い物リスト更新)
  * [11.4 買い物リスト削除](#114-買い物リスト削除)
  * [11.5 購入済み登録](#115-購入済み登録)
* [12. API詳細設計：ダッシュボードAPI](#12-api詳細設計ダッシュボードapi)

  * [12.1 集計情報取得](#121-集計情報取得)
  * [12.2 よく廃棄される食材ランキング取得](#122-よく廃棄される食材ランキング取得)
  * [12.3 期限切れしやすいカテゴリ取得](#123-期限切れしやすいカテゴリ取得)
  * [12.4 月別消費・廃棄グラフ用データ取得](#124-月別消費廃棄グラフ用データ取得)
* [13. 共通レスポンス方針](#13-共通レスポンス方針)
* [14. エラーレスポンス方針](#14-エラーレスポンス方針)
* [15. Controller構成案](#15-controller構成案)
* [16. 実装順序](#16-実装順序)
* [17. 設計上の補足](#17-設計上の補足)

---

# 1. API設計概要

## 1.1 前提

本書は、冷蔵庫食材レスキューアプリのAPI設計を定義するものである。

本アプリは、冷蔵庫内の食材を登録し、賞味期限・在庫数・カテゴリ・保存場所を管理する。
また、食材の消費や廃棄をログとして記録し、食品ロス削減状況を可視化する。

| 項目      | 内容             |
| ------- | -------------- |
| アプリ名    | 冷蔵庫食材レスキューアプリ  |
| フロントエンド | React          |
| バックエンド  | Spring Boot    |
| DB      | PostgreSQL     |
| DBアクセス  | JdbcTemplate   |
| API形式   | REST API       |
| データ形式   | JSON           |
| ユーザー管理  | ローカル環境前提のため対象外 |

---

## 1.2 API設計方針

本アプリでは、REST APIの考え方に沿ってURLとHTTPメソッドを設計する。

| 操作   | HTTPメソッド | 例                                         |
| ---- | -------- | ----------------------------------------- |
| 一覧取得 | GET      | `/api/ingredients`                        |
| 詳細取得 | GET      | `/api/ingredients/{id}`                   |
| 登録   | POST     | `/api/ingredients`                        |
| 更新   | PUT      | `/api/ingredients/{id}`                   |
| 一部更新 | PATCH    | `/api/shopping-list-items/{id}/purchased` |
| 削除   | DELETE   | `/api/ingredients/{id}`                   |

基本的に、URLは小文字・複数形で定義する。

---

## 1.3 共通URL設計

| 対象       | URL                         |
| -------- | --------------------------- |
| 食材       | `/api/ingredients`          |
| カテゴリ     | `/api/categories`           |
| 保存場所     | `/api/storage-locations`    |
| 消費ログ     | `/api/consumption-logs`     |
| 廃棄ログ     | `/api/disposal-logs`        |
| レシピ      | `/api/recipes`              |
| 食材テンプレート | `/api/ingredient-templates` |
| 買い物リスト   | `/api/shopping-list-items`  |
| ダッシュボード  | `/api/dashboard`            |

---

# 2. API一覧

## 2.1 食材API

| No | 機能        | メソッド   | URL                                       | 優先度 |
| -: | --------- | ------ | ----------------------------------------- | --- |
|  1 | 食材一覧取得    | GET    | `/api/ingredients`                        | A   |
|  2 | 食材詳細取得    | GET    | `/api/ingredients/{id}`                   | A   |
|  3 | 食材登録      | POST   | `/api/ingredients`                        | A   |
|  4 | 食材更新      | PUT    | `/api/ingredients/{id}`                   | A   |
|  5 | 食材削除      | DELETE | `/api/ingredients/{id}`                   | A   |
|  6 | 食材検索・絞り込み | GET    | `/api/ingredients?keyword=卵&categoryId=1` | A/B |
|  7 | 期限間近食材取得  | GET    | `/api/ingredients/expiring-soon`          | A   |
|  8 | 在庫切れ食材取得  | GET    | `/api/ingredients/out-of-stock`           | A/C |

---

## 2.2 カテゴリAPI

| No | 機能       | メソッド   | URL                    | 優先度 |
| -: | -------- | ------ | ---------------------- | --- |
|  1 | カテゴリ一覧取得 | GET    | `/api/categories`      | A   |
|  2 | カテゴリ登録   | POST   | `/api/categories`      | A   |
|  3 | カテゴリ更新   | PUT    | `/api/categories/{id}` | B   |
|  4 | カテゴリ削除   | DELETE | `/api/categories/{id}` | B   |

---

## 2.3 保存場所API

| No | 機能       | メソッド   | URL                           | 優先度 |
| -: | -------- | ------ | ----------------------------- | --- |
|  1 | 保存場所一覧取得 | GET    | `/api/storage-locations`      | A/B |
|  2 | 保存場所登録   | POST   | `/api/storage-locations`      | B   |
|  3 | 保存場所更新   | PUT    | `/api/storage-locations/{id}` | B   |
|  4 | 保存場所削除   | DELETE | `/api/storage-locations/{id}` | B   |

---

## 2.4 消費API

| No | 機能        | メソッド | URL                                      | 優先度 |
| -: | --------- | ---- | ---------------------------------------- | --- |
|  1 | 消費登録      | POST | `/api/ingredients/{id}/consume`          | A   |
|  2 | 消費履歴一覧取得  | GET  | `/api/consumption-logs`                  | B   |
|  3 | 食材別消費履歴取得 | GET  | `/api/ingredients/{id}/consumption-logs` | B   |

---

## 2.5 廃棄API

| No | 機能        | メソッド | URL                                   | 優先度 |
| -: | --------- | ---- | ------------------------------------- | --- |
|  1 | 廃棄登録      | POST | `/api/ingredients/{id}/dispose`       | A   |
|  2 | 廃棄履歴一覧取得  | GET  | `/api/disposal-logs`                  | A   |
|  3 | 食材別廃棄履歴取得 | GET  | `/api/ingredients/{id}/disposal-logs` | B   |

---

## 2.6 レシピAPI

| No | 機能            | メソッド   | URL                                      | 優先度 |
| -: | ------------- | ------ | ---------------------------------------- | --- |
|  1 | レシピ一覧取得       | GET    | `/api/recipes`                           | A   |
|  2 | レシピ詳細取得       | GET    | `/api/recipes/{id}`                      | A   |
|  3 | レシピ登録         | POST   | `/api/recipes`                           | A   |
|  4 | レシピ更新         | PUT    | `/api/recipes/{id}`                      | B   |
|  5 | レシピ削除         | DELETE | `/api/recipes/{id}`                      | B   |
|  6 | 登録食材からレシピ提案   | GET    | `/api/recipes/suggestions`               | B   |
|  7 | 期限間近食材優先レシピ提案 | GET    | `/api/recipes/suggestions/expiring-soon` | B   |

---

## 2.7 食材テンプレートAPI

| No | 機能           | メソッド   | URL                                                | 優先度 |
| -: | ------------ | ------ | -------------------------------------------------- | --- |
|  1 | テンプレート一覧取得   | GET    | `/api/ingredient-templates`                        | A   |
|  2 | テンプレート登録     | POST   | `/api/ingredient-templates`                        | A   |
|  3 | テンプレート更新     | PUT    | `/api/ingredient-templates/{id}`                   | B   |
|  4 | テンプレート削除     | DELETE | `/api/ingredient-templates/{id}`                   | B   |
|  5 | テンプレートから食材追加 | POST   | `/api/ingredient-templates/{id}/create-ingredient` | A   |

---

## 2.8 買い物リストAPI

| No | 機能         | メソッド   | URL                                       | 優先度 |
| -: | ---------- | ------ | ----------------------------------------- | --- |
|  1 | 買い物リスト一覧取得 | GET    | `/api/shopping-list-items`                | B   |
|  2 | 買い物リスト追加   | POST   | `/api/shopping-list-items`                | B   |
|  3 | 買い物リスト更新   | PUT    | `/api/shopping-list-items/{id}`           | C   |
|  4 | 買い物リスト削除   | DELETE | `/api/shopping-list-items/{id}`           | C   |
|  5 | 購入済み登録     | PATCH  | `/api/shopping-list-items/{id}/purchased` | C   |

---

## 2.9 ダッシュボードAPI

| No | 機能               | メソッド | URL                                       | 優先度 |
| -: | ---------------- | ---- | ----------------------------------------- | --- |
|  1 | 集計情報取得           | GET  | `/api/dashboard/summary`                  | A   |
|  2 | よく廃棄される食材ランキング   | GET  | `/api/dashboard/disposal-ranking`         | C   |
|  3 | 期限切れしやすいカテゴリ取得   | GET  | `/api/dashboard/expired-category-ranking` | C   |
|  4 | 月別消費・廃棄グラフ用データ取得 | GET  | `/api/dashboard/monthly-stats`            | B   |

---

# 3. 優先度Aで最初に作成するAPI

3週間の研修開発では、まず優先度AのAPIを中心に実装する。

```http
GET    /api/categories
POST   /api/categories

GET    /api/storage-locations

GET    /api/ingredients
GET    /api/ingredients/{id}
POST   /api/ingredients
PUT    /api/ingredients/{id}
DELETE /api/ingredients/{id}
GET    /api/ingredients/expiring-soon

POST   /api/ingredients/{id}/consume
POST   /api/ingredients/{id}/dispose

GET    /api/disposal-logs

GET    /api/recipes
GET    /api/recipes/{id}
POST   /api/recipes

GET    /api/ingredient-templates
POST   /api/ingredient-templates
POST   /api/ingredient-templates/{id}/create-ingredient

GET    /api/dashboard/summary
```

---

# 4. API詳細設計：食材API

## 4.1 食材一覧取得

### 基本情報

| 項目     | 内容                                         |
| ------ | ------------------------------------------ |
| 機能     | 食材一覧取得                                     |
| メソッド   | GET                                        |
| URL    | `/api/ingredients`                         |
| 優先度    | A                                          |
| 使用テーブル | ingredients, categories, storage_locations |

### クエリパラメータ

| パラメータ             | 型      | 必須 | 説明               |
| ----------------- | ------ | -- | ---------------- |
| keyword           | string | 任意 | 食材名で検索する         |
| categoryId        | number | 任意 | カテゴリIDで絞り込む      |
| storageLocationId | number | 任意 | 保存場所IDで絞り込む      |
| sort              | string | 任意 | 並び替え項目           |
| order             | string | 任意 | `asc` または `desc` |

### リクエスト例

```http
GET /api/ingredients?keyword=卵&categoryId=5&sort=expirationDate&order=asc
```

### レスポンス例

```json
[
  {
    "id": 1,
    "name": "卵",
    "categoryId": 5,
    "categoryName": "卵",
    "storageLocationId": 1,
    "storageLocationName": "冷蔵庫",
    "quantity": 6,
    "unit": "個",
    "expirationDate": "2026-06-10",
    "expirationStatus": "通常",
    "memo": "朝食用"
  }
]
```

### 処理概要

1. `ingredients` から食材一覧を取得する。
2. `categories` と `storage_locations` をJOINして名称を取得する。
3. `keyword` が指定されている場合は食材名で検索する。
4. `categoryId` が指定されている場合はカテゴリで絞り込む。
5. `storageLocationId` が指定されている場合は保存場所で絞り込む。
6. 賞味期限から `expirationStatus` を計算して返却する。

---

## 4.2 食材詳細取得

### 基本情報

| 項目     | 内容                                         |
| ------ | ------------------------------------------ |
| 機能     | 食材詳細取得                                     |
| メソッド   | GET                                        |
| URL    | `/api/ingredients/{id}`                    |
| 優先度    | A                                          |
| 使用テーブル | ingredients, categories, storage_locations |

### パスパラメータ

| パラメータ | 型      | 必須 | 説明   |
| ----- | ------ | -- | ---- |
| id    | number | 必須 | 食材ID |

### リクエスト例

```http
GET /api/ingredients/1
```

### レスポンス例

```json
{
  "id": 1,
  "name": "卵",
  "categoryId": 5,
  "categoryName": "卵",
  "storageLocationId": 1,
  "storageLocationName": "冷蔵庫",
  "quantity": 6,
  "unit": "個",
  "expirationDate": "2026-06-10",
  "expirationStatus": "通常",
  "memo": "朝食用"
}
```

---

## 4.3 食材登録

### 基本情報

| 項目     | 内容                 |
| ------ | ------------------ |
| 機能     | 食材登録               |
| メソッド   | POST               |
| URL    | `/api/ingredients` |
| 優先度    | A                  |
| 使用テーブル | ingredients        |

### リクエスト例

```json
{
  "name": "牛乳",
  "categoryId": 4,
  "storageLocationId": 1,
  "quantity": 1,
  "unit": "本",
  "expirationDate": "2026-06-05",
  "memo": "低脂肪"
}
```

### レスポンス例

```json
{
  "id": 2,
  "name": "牛乳",
  "categoryId": 4,
  "storageLocationId": 1,
  "quantity": 1,
  "unit": "本",
  "expirationDate": "2026-06-05",
  "memo": "低脂肪"
}
```

### バリデーション

| 項目                | 条件  |
| ----------------- | --- |
| name              | 必須  |
| quantity          | 0以上 |
| unit              | 必須  |
| categoryId        | 任意  |
| storageLocationId | 任意  |
| expirationDate    | 任意  |

---

## 4.4 食材更新

### 基本情報

| 項目     | 内容                      |
| ------ | ----------------------- |
| 機能     | 食材更新                    |
| メソッド   | PUT                     |
| URL    | `/api/ingredients/{id}` |
| 優先度    | A                       |
| 使用テーブル | ingredients             |

### パスパラメータ

| パラメータ | 型      | 必須 | 説明   |
| ----- | ------ | -- | ---- |
| id    | number | 必須 | 食材ID |

### リクエスト例

```json
{
  "name": "牛乳",
  "categoryId": 4,
  "storageLocationId": 1,
  "quantity": 2,
  "unit": "本",
  "expirationDate": "2026-06-08",
  "memo": "買い足し済み"
}
```

### レスポンス例

```json
{
  "id": 2,
  "name": "牛乳",
  "categoryId": 4,
  "storageLocationId": 1,
  "quantity": 2,
  "unit": "本",
  "expirationDate": "2026-06-08",
  "memo": "買い足し済み"
}
```

---

## 4.5 食材削除

### 基本情報

| 項目     | 内容                      |
| ------ | ----------------------- |
| 機能     | 食材削除                    |
| メソッド   | DELETE                  |
| URL    | `/api/ingredients/{id}` |
| 優先度    | A                       |
| 使用テーブル | ingredients             |

### リクエスト例

```http
DELETE /api/ingredients/1
```

### レスポンス例

```json
{
  "message": "食材を削除しました。"
}
```

---

## 4.6 期限間近食材取得

### 基本情報

| 項目     | 内容                                         |
| ------ | ------------------------------------------ |
| 機能     | 期限間近食材取得                                   |
| メソッド   | GET                                        |
| URL    | `/api/ingredients/expiring-soon`           |
| 優先度    | A                                          |
| 使用テーブル | ingredients, categories, storage_locations |

### リクエスト例

```http
GET /api/ingredients/expiring-soon
```

### レスポンス例

```json
[
  {
    "id": 2,
    "name": "牛乳",
    "categoryName": "乳製品",
    "storageLocationName": "冷蔵庫",
    "quantity": 1,
    "unit": "本",
    "expirationDate": "2026-06-05",
    "expirationStatus": "期限間近"
  }
]
```

### 判定条件

```sql
expiration_date >= CURRENT_DATE
AND expiration_date <= CURRENT_DATE + 3
```

---

## 4.7 在庫切れ食材取得

### 基本情報

| 項目     | 内容                              |
| ------ | ------------------------------- |
| 機能     | 在庫切れ食材取得                        |
| メソッド   | GET                             |
| URL    | `/api/ingredients/out-of-stock` |
| 優先度    | A/C                             |
| 使用テーブル | ingredients                     |

### リクエスト例

```http
GET /api/ingredients/out-of-stock
```

### レスポンス例

```json
[
  {
    "id": 5,
    "name": "玉ねぎ",
    "quantity": 0,
    "unit": "個"
  }
]
```

---

# 5. API詳細設計：カテゴリAPI

## 5.1 カテゴリ一覧取得

### 基本情報

| 項目     | 内容                |
| ------ | ----------------- |
| 機能     | カテゴリ一覧取得          |
| メソッド   | GET               |
| URL    | `/api/categories` |
| 優先度    | A                 |
| 使用テーブル | categories        |

### レスポンス例

```json
[
  {
    "id": 1,
    "name": "野菜"
  },
  {
    "id": 2,
    "name": "肉"
  }
]
```

---

## 5.2 カテゴリ登録

### 基本情報

| 項目     | 内容                |
| ------ | ----------------- |
| 機能     | カテゴリ登録            |
| メソッド   | POST              |
| URL    | `/api/categories` |
| 優先度    | A                 |
| 使用テーブル | categories        |

### リクエスト例

```json
{
  "name": "果物"
}
```

### レスポンス例

```json
{
  "id": 10,
  "name": "果物"
}
```

---

## 5.3 カテゴリ更新

### 基本情報

| 項目     | 内容                     |
| ------ | ---------------------- |
| 機能     | カテゴリ更新                 |
| メソッド   | PUT                    |
| URL    | `/api/categories/{id}` |
| 優先度    | B                      |
| 使用テーブル | categories             |

### リクエスト例

```json
{
  "name": "果物・フルーツ"
}
```

### レスポンス例

```json
{
  "id": 10,
  "name": "果物・フルーツ"
}
```

---

## 5.4 カテゴリ削除

### 基本情報

| 項目     | 内容                     |
| ------ | ---------------------- |
| 機能     | カテゴリ削除                 |
| メソッド   | DELETE                 |
| URL    | `/api/categories/{id}` |
| 優先度    | B                      |
| 使用テーブル | categories             |

### レスポンス例

```json
{
  "message": "カテゴリを削除しました。"
}
```

---

# 6. API詳細設計：保存場所API

## 6.1 保存場所一覧取得

### 基本情報

| 項目     | 内容                       |
| ------ | ------------------------ |
| 機能     | 保存場所一覧取得                 |
| メソッド   | GET                      |
| URL    | `/api/storage-locations` |
| 優先度    | A/B                      |
| 使用テーブル | storage_locations        |

### レスポンス例

```json
[
  {
    "id": 1,
    "name": "冷蔵庫"
  },
  {
    "id": 2,
    "name": "冷凍庫"
  }
]
```

---

## 6.2 保存場所登録

### 基本情報

| 項目     | 内容                       |
| ------ | ------------------------ |
| 機能     | 保存場所登録                   |
| メソッド   | POST                     |
| URL    | `/api/storage-locations` |
| 優先度    | B                        |
| 使用テーブル | storage_locations        |

### リクエスト例

```json
{
  "name": "お菓子棚"
}
```

### レスポンス例

```json
{
  "id": 6,
  "name": "お菓子棚"
}
```

---

## 6.3 保存場所更新

### 基本情報

| 項目     | 内容                            |
| ------ | ----------------------------- |
| 機能     | 保存場所更新                        |
| メソッド   | PUT                           |
| URL    | `/api/storage-locations/{id}` |
| 優先度    | B                             |
| 使用テーブル | storage_locations             |

### リクエスト例

```json
{
  "name": "冷蔵庫上段"
}
```

### レスポンス例

```json
{
  "id": 1,
  "name": "冷蔵庫上段"
}
```

---

## 6.4 保存場所削除

### 基本情報

| 項目     | 内容                            |
| ------ | ----------------------------- |
| 機能     | 保存場所削除                        |
| メソッド   | DELETE                        |
| URL    | `/api/storage-locations/{id}` |
| 優先度    | B                             |
| 使用テーブル | storage_locations             |

### レスポンス例

```json
{
  "message": "保存場所を削除しました。"
}
```

---

# 7. API詳細設計：消費API

## 7.1 消費登録

### 基本情報

| 項目     | 内容                              |
| ------ | ------------------------------- |
| 機能     | 消費登録                            |
| メソッド   | POST                            |
| URL    | `/api/ingredients/{id}/consume` |
| 優先度    | A                               |
| 使用テーブル | consumption_logs, ingredients   |

### リクエスト例

```json
{
  "consumedQuantity": 2,
  "consumedDate": "2026-06-01",
  "memo": "朝食で使用"
}
```

### レスポンス例

```json
{
  "message": "消費登録が完了しました。",
  "ingredientId": 1,
  "remainingQuantity": 4
}
```

### 処理概要

1. 対象の食材が存在するか確認する。
2. `consumption_logs` に消費履歴を登録する。
3. `ingredients.quantity` を `consumedQuantity` 分だけ減らす。
4. 上記処理はトランザクションで実行する。

### 注意点

消費数が現在の在庫数を超える場合は、エラーとする。

---

## 7.2 消費履歴一覧取得

### 基本情報

| 項目     | 内容                            |
| ------ | ----------------------------- |
| 機能     | 消費履歴一覧取得                      |
| メソッド   | GET                           |
| URL    | `/api/consumption-logs`       |
| 優先度    | B                             |
| 使用テーブル | consumption_logs, ingredients |

### レスポンス例

```json
[
  {
    "id": 1,
    "ingredientId": 1,
    "ingredientName": "卵",
    "consumedQuantity": 2,
    "unit": "個",
    "consumedDate": "2026-06-01",
    "memo": "朝食で使用"
  }
]
```

---

## 7.3 食材別消費履歴取得

### 基本情報

| 項目     | 内容                                       |
| ------ | ---------------------------------------- |
| 機能     | 食材別消費履歴取得                                |
| メソッド   | GET                                      |
| URL    | `/api/ingredients/{id}/consumption-logs` |
| 優先度    | B                                        |
| 使用テーブル | consumption_logs, ingredients            |

### レスポンス例

```json
[
  {
    "id": 1,
    "ingredientId": 1,
    "ingredientName": "卵",
    "consumedQuantity": 2,
    "unit": "個",
    "consumedDate": "2026-06-01",
    "memo": "朝食で使用"
  }
]
```

---

# 8. API詳細設計：廃棄API

## 8.1 廃棄登録

### 基本情報

| 項目     | 内容                              |
| ------ | ------------------------------- |
| 機能     | 廃棄登録                            |
| メソッド   | POST                            |
| URL    | `/api/ingredients/{id}/dispose` |
| 優先度    | A                               |
| 使用テーブル | disposal_logs, ingredients      |

### リクエスト例

```json
{
  "disposedQuantity": 1,
  "disposedDate": "2026-06-01",
  "reason": "賞味期限切れ",
  "memo": "においが気になった"
}
```

### レスポンス例

```json
{
  "message": "廃棄登録が完了しました。",
  "ingredientId": 1,
  "remainingQuantity": 3
}
```

### 処理概要

1. 対象の食材が存在するか確認する。
2. `disposal_logs` に廃棄履歴を登録する。
3. `ingredients.quantity` を `disposedQuantity` 分だけ減らす。
4. 上記処理はトランザクションで実行する。

### 注意点

廃棄数が現在の在庫数を超える場合は、エラーとする。

---

## 8.2 廃棄履歴一覧取得

### 基本情報

| 項目     | 内容                         |
| ------ | -------------------------- |
| 機能     | 廃棄履歴一覧取得                   |
| メソッド   | GET                        |
| URL    | `/api/disposal-logs`       |
| 優先度    | A                          |
| 使用テーブル | disposal_logs, ingredients |

### レスポンス例

```json
[
  {
    "id": 1,
    "ingredientId": 2,
    "ingredientName": "牛乳",
    "disposedQuantity": 1,
    "unit": "本",
    "disposedDate": "2026-06-01",
    "reason": "賞味期限切れ",
    "memo": "においが気になった"
  }
]
```

---

## 8.3 食材別廃棄履歴取得

### 基本情報

| 項目     | 内容                                    |
| ------ | ------------------------------------- |
| 機能     | 食材別廃棄履歴取得                             |
| メソッド   | GET                                   |
| URL    | `/api/ingredients/{id}/disposal-logs` |
| 優先度    | B                                     |
| 使用テーブル | disposal_logs, ingredients            |

### レスポンス例

```json
[
  {
    "id": 1,
    "ingredientId": 2,
    "ingredientName": "牛乳",
    "disposedQuantity": 1,
    "unit": "本",
    "disposedDate": "2026-06-01",
    "reason": "賞味期限切れ",
    "memo": "においが気になった"
  }
]
```

---

# 9. API詳細設計：レシピAPI

## 9.1 レシピ一覧取得

### 基本情報

| 項目     | 内容             |
| ------ | -------------- |
| 機能     | レシピ一覧取得        |
| メソッド   | GET            |
| URL    | `/api/recipes` |
| 優先度    | A              |
| 使用テーブル | recipes        |

### レスポンス例

```json
[
  {
    "id": 1,
    "name": "卵焼き",
    "memo": "朝食向け"
  },
  {
    "id": 2,
    "name": "野菜炒め",
    "memo": "余り野菜向け"
  }
]
```

---

## 9.2 レシピ詳細取得

### 基本情報

| 項目     | 内容                          |
| ------ | --------------------------- |
| 機能     | レシピ詳細取得                     |
| メソッド   | GET                         |
| URL    | `/api/recipes/{id}`         |
| 優先度    | A                           |
| 使用テーブル | recipes, recipe_ingredients |

### レスポンス例

```json
{
  "id": 1,
  "name": "卵焼き",
  "description": "卵を溶いて焼く。",
  "memo": "朝食向け",
  "ingredients": [
    {
      "ingredientName": "卵",
      "requiredQuantity": 2,
      "unit": "個"
    },
    {
      "ingredientName": "醤油",
      "requiredQuantity": 1,
      "unit": "小さじ"
    }
  ]
}
```

---

## 9.3 レシピ登録

### 基本情報

| 項目     | 内容                          |
| ------ | --------------------------- |
| 機能     | レシピ登録                       |
| メソッド   | POST                        |
| URL    | `/api/recipes`              |
| 優先度    | A                           |
| 使用テーブル | recipes, recipe_ingredients |

### リクエスト例

```json
{
  "name": "卵焼き",
  "description": "卵を溶いて焼く。",
  "memo": "朝食向け",
  "ingredients": [
    {
      "ingredientName": "卵",
      "requiredQuantity": 2,
      "unit": "個"
    },
    {
      "ingredientName": "醤油",
      "requiredQuantity": 1,
      "unit": "小さじ"
    }
  ]
}
```

### レスポンス例

```json
{
  "id": 1,
  "name": "卵焼き",
  "description": "卵を溶いて焼く。",
  "memo": "朝食向け",
  "ingredients": [
    {
      "ingredientName": "卵",
      "requiredQuantity": 2,
      "unit": "個"
    },
    {
      "ingredientName": "醤油",
      "requiredQuantity": 1,
      "unit": "小さじ"
    }
  ]
}
```

### 処理概要

1. `recipes` にレシピ本体を登録する。
2. `recipe_ingredients` に使用食材を登録する。
3. 上記処理はトランザクションで実行する。

---

## 9.4 レシピ更新

### 基本情報

| 項目     | 内容                          |
| ------ | --------------------------- |
| 機能     | レシピ更新                       |
| メソッド   | PUT                         |
| URL    | `/api/recipes/{id}`         |
| 優先度    | B                           |
| 使用テーブル | recipes, recipe_ingredients |

### リクエスト例

```json
{
  "name": "甘い卵焼き",
  "description": "卵に砂糖を入れて焼く。",
  "memo": "弁当向け",
  "ingredients": [
    {
      "ingredientName": "卵",
      "requiredQuantity": 2,
      "unit": "個"
    },
    {
      "ingredientName": "砂糖",
      "requiredQuantity": 1,
      "unit": "小さじ"
    }
  ]
}
```

### 処理概要

1. `recipes` のレシピ本体を更新する。
2. 既存の `recipe_ingredients` を削除する。
3. 新しい使用食材を `recipe_ingredients` に登録する。
4. 上記処理はトランザクションで実行する。

---

## 9.5 レシピ削除

### 基本情報

| 項目     | 内容                          |
| ------ | --------------------------- |
| 機能     | レシピ削除                       |
| メソッド   | DELETE                      |
| URL    | `/api/recipes/{id}`         |
| 優先度    | B                           |
| 使用テーブル | recipes, recipe_ingredients |

### レスポンス例

```json
{
  "message": "レシピを削除しました。"
}
```

---

## 9.6 登録食材からレシピ提案

### 基本情報

| 項目     | 内容                                       |
| ------ | ---------------------------------------- |
| 機能     | 登録食材からレシピ提案                              |
| メソッド   | GET                                      |
| URL    | `/api/recipes/suggestions`               |
| 優先度    | B                                        |
| 使用テーブル | ingredients, recipes, recipe_ingredients |

### レスポンス例

```json
[
  {
    "id": 1,
    "name": "卵焼き",
    "matchedIngredients": ["卵"],
    "memo": "朝食向け"
  }
]
```

### 処理概要

1. 在庫がある食材を `ingredients` から取得する。
2. `recipe_ingredients.ingredient_name` と食材名が一致するレシピを取得する。
3. 一致したレシピを候補として返却する。

---

## 9.7 期限間近食材優先レシピ提案

### 基本情報

| 項目     | 内容                                       |
| ------ | ---------------------------------------- |
| 機能     | 期限間近食材を優先したレシピ提案                         |
| メソッド   | GET                                      |
| URL    | `/api/recipes/suggestions/expiring-soon` |
| 優先度    | B                                        |
| 使用テーブル | ingredients, recipes, recipe_ingredients |

### レスポンス例

```json
[
  {
    "id": 3,
    "name": "牛乳スープ",
    "matchedIngredients": ["牛乳"],
    "memo": "期限間近の牛乳を使える"
  }
]
```

### 処理概要

1. 期限間近の食材を `ingredients` から取得する。
2. その食材名と一致する `recipe_ingredients` を検索する。
3. 該当レシピを候補として返却する。

---

# 10. API詳細設計：食材テンプレートAPI

## 10.1 テンプレート一覧取得

### 基本情報

| 項目     | 内容                                                  |
| ------ | --------------------------------------------------- |
| 機能     | テンプレート一覧取得                                          |
| メソッド   | GET                                                 |
| URL    | `/api/ingredient-templates`                         |
| 優先度    | A                                                   |
| 使用テーブル | ingredient_templates, categories, storage_locations |

### レスポンス例

```json
[
  {
    "id": 1,
    "name": "卵",
    "categoryId": 5,
    "categoryName": "卵",
    "storageLocationId": 1,
    "storageLocationName": "冷蔵庫",
    "defaultQuantity": 10,
    "unit": "個",
    "memo": "よく買う"
  }
]
```

---

## 10.2 テンプレート登録

### 基本情報

| 項目     | 内容                          |
| ------ | --------------------------- |
| 機能     | テンプレート登録                    |
| メソッド   | POST                        |
| URL    | `/api/ingredient-templates` |
| 優先度    | A                           |
| 使用テーブル | ingredient_templates        |

### リクエスト例

```json
{
  "name": "卵",
  "categoryId": 5,
  "storageLocationId": 1,
  "defaultQuantity": 10,
  "unit": "個",
  "memo": "よく買う"
}
```

### レスポンス例

```json
{
  "id": 1,
  "name": "卵",
  "categoryId": 5,
  "storageLocationId": 1,
  "defaultQuantity": 10,
  "unit": "個",
  "memo": "よく買う"
}
```

---

## 10.3 テンプレート更新

### 基本情報

| 項目     | 内容                               |
| ------ | -------------------------------- |
| 機能     | テンプレート更新                         |
| メソッド   | PUT                              |
| URL    | `/api/ingredient-templates/{id}` |
| 優先度    | B                                |
| 使用テーブル | ingredient_templates             |

### リクエスト例

```json
{
  "name": "卵",
  "categoryId": 5,
  "storageLocationId": 1,
  "defaultQuantity": 12,
  "unit": "個",
  "memo": "毎週買う"
}
```

---

## 10.4 テンプレート削除

### 基本情報

| 項目     | 内容                               |
| ------ | -------------------------------- |
| 機能     | テンプレート削除                         |
| メソッド   | DELETE                           |
| URL    | `/api/ingredient-templates/{id}` |
| 優先度    | B                                |
| 使用テーブル | ingredient_templates             |

### レスポンス例

```json
{
  "message": "テンプレートを削除しました。"
}
```

---

## 10.5 テンプレートから食材追加

### 基本情報

| 項目     | 内容                                                 |
| ------ | -------------------------------------------------- |
| 機能     | テンプレートから食材追加                                       |
| メソッド   | POST                                               |
| URL    | `/api/ingredient-templates/{id}/create-ingredient` |
| 優先度    | A                                                  |
| 使用テーブル | ingredient_templates, ingredients                  |

### リクエスト例

```json
{
  "expirationDate": "2026-06-10",
  "quantity": 10,
  "memo": "セールで購入"
}
```

### レスポンス例

```json
{
  "id": 3,
  "name": "卵",
  "categoryId": 5,
  "storageLocationId": 1,
  "quantity": 10,
  "unit": "個",
  "expirationDate": "2026-06-10",
  "memo": "セールで購入"
}
```

### 処理概要

1. `ingredient_templates` からテンプレート情報を取得する。
2. リクエストの `expirationDate`、`quantity`、`memo` を反映する。
3. `ingredients` に新しい食材として登録する。

---

# 11. API詳細設計：買い物リストAPI

## 11.1 買い物リスト一覧取得

### 基本情報

| 項目     | 内容                         |
| ------ | -------------------------- |
| 機能     | 買い物リスト一覧取得                 |
| メソッド   | GET                        |
| URL    | `/api/shopping-list-items` |
| 優先度    | B                          |
| 使用テーブル | shopping_list_items        |

### レスポンス例

```json
[
  {
    "id": 1,
    "name": "牛乳",
    "quantity": 1,
    "unit": "本",
    "isPurchased": false,
    "memo": "低脂肪"
  }
]
```

---

## 11.2 買い物リスト追加

### 基本情報

| 項目     | 内容                         |
| ------ | -------------------------- |
| 機能     | 買い物リスト追加                   |
| メソッド   | POST                       |
| URL    | `/api/shopping-list-items` |
| 優先度    | B                          |
| 使用テーブル | shopping_list_items        |

### リクエスト例

```json
{
  "name": "牛乳",
  "quantity": 1,
  "unit": "本",
  "memo": "低脂肪"
}
```

### レスポンス例

```json
{
  "id": 1,
  "name": "牛乳",
  "quantity": 1,
  "unit": "本",
  "isPurchased": false,
  "memo": "低脂肪"
}
```

---

## 11.3 買い物リスト更新

### 基本情報

| 項目     | 内容                              |
| ------ | ------------------------------- |
| 機能     | 買い物リスト更新                        |
| メソッド   | PUT                             |
| URL    | `/api/shopping-list-items/{id}` |
| 優先度    | C                               |
| 使用テーブル | shopping_list_items             |

### リクエスト例

```json
{
  "name": "牛乳",
  "quantity": 2,
  "unit": "本",
  "isPurchased": false,
  "memo": "まとめ買い"
}
```

---

## 11.4 買い物リスト削除

### 基本情報

| 項目     | 内容                              |
| ------ | ------------------------------- |
| 機能     | 買い物リスト削除                        |
| メソッド   | DELETE                          |
| URL    | `/api/shopping-list-items/{id}` |
| 優先度    | C                               |
| 使用テーブル | shopping_list_items             |

### レスポンス例

```json
{
  "message": "買い物リストを削除しました。"
}
```

---

## 11.5 購入済み登録

### 基本情報

| 項目     | 内容                                        |
| ------ | ----------------------------------------- |
| 機能     | 購入済み登録                                    |
| メソッド   | PATCH                                     |
| URL    | `/api/shopping-list-items/{id}/purchased` |
| 優先度    | C                                         |
| 使用テーブル | shopping_list_items                       |

### リクエスト例

```json
{
  "isPurchased": true
}
```

### レスポンス例

```json
{
  "id": 1,
  "name": "牛乳",
  "quantity": 1,
  "unit": "本",
  "isPurchased": true,
  "memo": "低脂肪"
}
```

---

# 12. API詳細設計：ダッシュボードAPI

## 12.1 集計情報取得

### 基本情報

| 項目     | 内容                                           |
| ------ | -------------------------------------------- |
| 機能     | 集計情報取得                                       |
| メソッド   | GET                                          |
| URL    | `/api/dashboard/summary`                     |
| 優先度    | A                                            |
| 使用テーブル | consumption_logs, disposal_logs, ingredients |

### レスポンス例

```json
{
  "totalConsumedThisMonth": 12,
  "totalDisposedThisMonth": 3,
  "consumptionRate": 80.0,
  "disposalRate": 20.0,
  "expiringSoonCount": 5,
  "expiredCount": 2
}
```

### 計算内容

| 項目                     | 内容                     |
| ---------------------- | ---------------------- |
| totalConsumedThisMonth | 今月の消費数合計               |
| totalDisposedThisMonth | 今月の廃棄数合計               |
| consumptionRate        | 消費数 ÷ 消費数と廃棄数の合計 × 100 |
| disposalRate           | 廃棄数 ÷ 消費数と廃棄数の合計 × 100 |
| expiringSoonCount      | 期限間近の食材数               |
| expiredCount           | 期限切れの食材数               |

---

## 12.2 よく廃棄される食材ランキング取得

### 基本情報

| 項目     | 内容                                |
| ------ | --------------------------------- |
| 機能     | よく廃棄される食材ランキング取得                  |
| メソッド   | GET                               |
| URL    | `/api/dashboard/disposal-ranking` |
| 優先度    | C                                 |
| 使用テーブル | disposal_logs, ingredients        |

### レスポンス例

```json
[
  {
    "ingredientName": "牛乳",
    "totalDisposedQuantity": 5,
    "unit": "本"
  },
  {
    "ingredientName": "キャベツ",
    "totalDisposedQuantity": 3,
    "unit": "個"
  }
]
```

---

## 12.3 期限切れしやすいカテゴリ取得

### 基本情報

| 項目     | 内容                                        |
| ------ | ----------------------------------------- |
| 機能     | 期限切れしやすいカテゴリ取得                            |
| メソッド   | GET                                       |
| URL    | `/api/dashboard/expired-category-ranking` |
| 優先度    | C                                         |
| 使用テーブル | disposal_logs, ingredients, categories    |

### レスポンス例

```json
[
  {
    "categoryName": "乳製品",
    "disposedCount": 4
  },
  {
    "categoryName": "野菜",
    "disposedCount": 3
  }
]
```

---

## 12.4 月別消費・廃棄グラフ用データ取得

### 基本情報

| 項目     | 内容                              |
| ------ | ------------------------------- |
| 機能     | 月別消費・廃棄グラフ用データ取得                |
| メソッド   | GET                             |
| URL    | `/api/dashboard/monthly-stats`  |
| 優先度    | B                               |
| 使用テーブル | consumption_logs, disposal_logs |

### レスポンス例

```json
[
  {
    "month": "2026-04",
    "consumedQuantity": 20,
    "disposedQuantity": 5
  },
  {
    "month": "2026-05",
    "consumedQuantity": 24,
    "disposedQuantity": 3
  },
  {
    "month": "2026-06",
    "consumedQuantity": 12,
    "disposedQuantity": 3
  }
]
```

---

# 13. 共通レスポンス方針

## 13.1 成功時レスポンス

登録・更新系APIでは、登録後または更新後のデータを返却する。
React側で画面更新しやすくするためである。

### 例

```json
{
  "id": 1,
  "name": "卵"
}
```

---

## 13.2 削除時レスポンス

削除成功時は、メッセージを返却する。

```json
{
  "message": "削除しました。"
}
```

または、本文なしの `204 No Content` としてもよい。
本アプリでは、フロントエンド側で扱いやすいようにメッセージを返却する方針とする。

---

# 14. エラーレスポンス方針

## 14.1 HTTPステータス

| HTTPステータス | 意味                    | 使用場面         |
| --------: | --------------------- | ------------ |
|       200 | OK                    | 取得・更新成功      |
|       201 | Created               | 登録成功         |
|       400 | Bad Request           | 入力値エラー       |
|       404 | Not Found             | 対象データなし      |
|       409 | Conflict              | データ重複、在庫不足など |
|       500 | Internal Server Error | サーバー側エラー     |

---

## 14.2 エラーレスポンス例

```json
{
  "error": "入力値が不正です。",
  "details": "食材名は必須です。"
}
```

---

## 14.3 主なエラー例

| API     | エラー内容          | ステータス |
| ------- | -------------- | ----: |
| 食材登録    | 食材名が未入力        |   400 |
| 食材詳細取得  | 指定IDの食材が存在しない  |   404 |
| 消費登録    | 消費数が在庫数を超えている  |   409 |
| 廃棄登録    | 廃棄数が在庫数を超えている  |   409 |
| カテゴリ登録  | 同名カテゴリが存在する    |   409 |
| 保存場所登録  | 同名保存場所が存在する    |   409 |
| レシピ詳細取得 | 指定IDのレシピが存在しない |   404 |

---

# 15. Controller構成案

Spring Boot側のControllerは、機能単位で分割する。

```text
controller/
├─ IngredientController.java
├─ CategoryController.java
├─ StorageLocationController.java
├─ ConsumptionLogController.java
├─ DisposalLogController.java
├─ RecipeController.java
├─ IngredientTemplateController.java
├─ ShoppingListController.java
└─ DashboardController.java
```

---

# 16. 実装順序

## 16.1 第1段階：マスタ・食材管理

まず、食材登録に必要なマスタ系APIを作成する。

```http
GET  /api/categories
POST /api/categories

GET  /api/storage-locations

GET    /api/ingredients
GET    /api/ingredients/{id}
POST   /api/ingredients
PUT    /api/ingredients/{id}
DELETE /api/ingredients/{id}
```

---

## 16.2 第2段階：消費・廃棄

次に、在庫数を更新する操作を作成する。

```http
POST /api/ingredients/{id}/consume
POST /api/ingredients/{id}/dispose
GET  /api/disposal-logs
```

---

## 16.3 第3段階：ダッシュボード

食品ロス削減状況を表示するAPIを作成する。

```http
GET /api/dashboard/summary
```

---

## 16.4 第4段階：レシピ・テンプレート

余裕が出てから、レシピとテンプレート機能を作成する。

```http
GET  /api/recipes
GET  /api/recipes/{id}
POST /api/recipes

GET  /api/ingredient-templates
POST /api/ingredient-templates
POST /api/ingredient-templates/{id}/create-ingredient
```

---

## 16.5 第5段階：買い物リスト

最後に、買い物リスト機能を作成する。

```http
GET    /api/shopping-list-items
POST   /api/shopping-list-items
PUT    /api/shopping-list-items/{id}
DELETE /api/shopping-list-items/{id}
PATCH  /api/shopping-list-items/{id}/purchased
```

---

# 17. 設計上の補足

## 17.1 消費・廃棄APIはトランザクションで処理する

消費登録と廃棄登録は、ログ登録と在庫更新をセットで行う。

例えば消費登録では、以下の2つの処理を行う。

1. `consumption_logs` に消費履歴を登録する。
2. `ingredients.quantity` を減らす。

どちらか片方だけ成功するとデータ不整合が起きるため、Spring Boot側では `@Transactional` を使用する。

---

## 17.2 消費・廃棄APIのURL設計

消費・廃棄は、ログを直接登録するというよりも「特定の食材に対して消費・廃棄を行う」操作である。

そのため、以下のURLを採用する。

```http
POST /api/ingredients/{id}/consume
POST /api/ingredients/{id}/dispose
```

単純に以下のようなURLにはしない。

```http
POST /api/consumption-logs
POST /api/disposal-logs
```

理由は、React側から見た操作が「この食材を消費する」「この食材を廃棄する」だからである。

---

## 17.3 期限状態はAPIレスポンスで返却する

期限状態はDBには保存しない。
APIレスポンスで `expirationStatus` として返却する。

例：

```json
{
  "id": 1,
  "name": "卵",
  "expirationDate": "2026-06-10",
  "expirationStatus": "通常"
}
```

期限状態の判定は以下の通りとする。

| 状態   | 判定条件                              |
| ---- | --------------------------------- |
| 期限切れ | `expirationDate < 今日`             |
| 期限間近 | `今日 <= expirationDate <= 今日 + 3日` |
| 通常   | `expirationDate > 今日 + 3日`        |
| 未設定  | `expirationDate == null`          |

---

## 17.4 在庫切れ状態はAPIレスポンスで返却してもよい

在庫切れ状態もDBには保存しない。
必要に応じてAPIレスポンスで `stockStatus` として返却する。

例：

```json
{
  "id": 1,
  "name": "卵",
  "quantity": 0,
  "unit": "個",
  "stockStatus": "在庫切れ"
}
```

判定は以下の通りとする。

| 状態   | 判定条件            |
| ---- | --------------- |
| 在庫あり | `quantity > 0`  |
| 在庫切れ | `quantity <= 0` |

---

## 17.5 JdbcTemplateでの実装方針

本アプリではJdbcTemplateを使用するため、RepositoryクラスにSQLを記述する。

構成例：

```text
repository/
├─ IngredientRepository.java
├─ CategoryRepository.java
├─ StorageLocationRepository.java
├─ ConsumptionLogRepository.java
├─ DisposalLogRepository.java
├─ RecipeRepository.java
├─ IngredientTemplateRepository.java
├─ ShoppingListRepository.java
└─ DashboardRepository.java
```

Serviceクラスでは、複数テーブルをまたぐ処理やトランザクションを担当する。

特に以下の処理ではService層で `@Transactional` を使用する。

* 消費登録
* 廃棄登録
* レシピ登録
* レシピ更新
* テンプレートから食材追加

---

## 17.6 研修開発での優先方針

本アプリは3週間の研修開発を想定しているため、以下の方針で実装する。

1. API設計は全体分を決めておく。
2. 実装は優先度Aから行う。
3. レシピ提案は高度なロジックにせず、食材名の一致で判定する。
4. ダッシュボードはログテーブルから集計する。
5. ユーザー管理は今回のスコープ外とする。
6. 消費・廃棄は必ず在庫更新とセットで処理する。

以上。
