# 冷蔵庫食材レスキューアプリ API設計書

## 目次

- [1. API設計概要](#1-api設計概要)
  - [1.1 前提](#11-前提)
  - [1.2 API設計方針](#12-api設計方針)
  - [1.3 認証方針](#13-認証方針)
  - [1.4 共通URL設計](#14-共通url設計)
  - [1.5 共通レスポンス方針](#15-共通レスポンス方針)
- [2. API一覧](#2-api一覧)
  - [2.1 認証API](#21-認証api)
  - [2.2 ユーザーAPI](#22-ユーザーapi)
  - [2.3 画像アップロードAPI](#23-画像アップロードapi)
  - [2.4 食材API](#24-食材api)
  - [2.5 カテゴリAPI](#25-カテゴリapi)
  - [2.6 保存場所API](#26-保存場所api)
  - [2.7 消費API](#27-消費api)
  - [2.8 廃棄API](#28-廃棄api)
  - [2.9 食材テンプレートAPI](#29-食材テンプレートapi)
  - [2.10 レシピAPI](#210-レシピapi)
  - [2.11 買い物リストAPI](#211-買い物リストapi)
  - [2.12 ダッシュボードAPI](#212-ダッシュボードapi)
- [3. 優先度Aで最初に作成するAPI](#3-優先度aで最初に作成するapi)
- [4. API詳細設計：認証API](#4-api詳細設計認証api)
- [5. API詳細設計：ユーザーAPI](#5-api詳細設計ユーザーapi)
- [6. API詳細設計：画像アップロードAPI](#6-api詳細設計画像アップロードapi)
- [7. API詳細設計：食材API](#7-api詳細設計食材api)
- [8. API詳細設計：カテゴリAPI](#8-api詳細設計カテゴリapi)
- [9. API詳細設計：保存場所API](#9-api詳細設計保存場所api)
- [10. API詳細設計：消費API](#10-api詳細設計消費api)
- [11. API詳細設計：廃棄API](#11-api詳細設計廃棄api)
- [12. API詳細設計：食材テンプレートAPI](#12-api詳細設計食材テンプレートapi)
- [13. API詳細設計：レシピAPI](#13-api詳細設計レシピapi)
- [14. API詳細設計：買い物リストAPI](#14-api詳細設計買い物リストapi)
- [15. API詳細設計：ダッシュボードAPI](#15-api詳細設計ダッシュボードapi)
- [16. エラーレスポンス方針](#16-エラーレスポンス方針)
- [17. Controller構成案](#17-controller構成案)
- [18. 実装順序](#18-実装順序)
- [19. 設計上の補足](#19-設計上の補足)

---

# 1. API設計概要

## 1.1 前提

本書は、冷蔵庫食材レスキューアプリのAPI設計を定義するものである。

本アプリは、冷蔵庫内の食材を登録し、賞味期限・在庫数・カテゴリ・保存場所を管理する。  
また、食材の消費・廃棄をログとして記録し、食品ロス削減状況をダッシュボードで可視化する。

現在の画面設計に存在する機能は、原則としてすべてAPIで実現する。

対象機能は以下の通りである。

- ユーザー登録
- ログイン
- ログアウト
- ログイン中ユーザー情報取得
- ユーザー設定取得・更新
- 画像アップロード
- 食材追加
- 食材一覧
- 食材編集
- 食材削除
- テンプレートから食材追加
- 最近登録した食材表示
- 買い物リスト管理
- 在庫切れ・残り少ない食材の表示
- レシピ一覧
- レシピ詳細
- レシピ登録
- レシピ下書き保存
- レシピ手順管理
- レシピ画像登録
- レシピから買い物リスト追加
- ダッシュボード集計
- 廃棄履歴表示
- 設定画面

| 項目 | 内容 |
|---|---|
| アプリ名 | 冷蔵庫食材レスキューアプリ |
| フロントエンド | React |
| バックエンド | Spring Boot |
| DB | PostgreSQL |
| DBアクセス | JdbcTemplate |
| API形式 | REST API |
| データ形式 | JSON |
| 認証方式 | JWT認証 |
| 画像アップロード方式 | multipart/form-data |
| ユーザー管理 | 実装対象 |

---

## 1.2 API設計方針

本アプリでは、REST APIの考え方に沿ってURLとHTTPメソッドを設計する。

| 操作 | HTTPメソッド | 例 |
|---|---|---|
| 一覧取得 | GET | `/api/ingredients` |
| 詳細取得 | GET | `/api/ingredients/{id}` |
| 登録 | POST | `/api/ingredients` |
| 更新 | PUT | `/api/ingredients/{id}` |
| 一部更新 | PATCH | `/api/shopping-list-items/{id}/purchased` |
| 削除 | DELETE | `/api/ingredients/{id}` |
| ログイン | POST | `/api/auth/login` |
| ログアウト | POST | `/api/auth/logout` |
| 画像アップロード | POST | `/api/files/images` |

基本的に、URLは小文字・複数形で定義する。

---

## 1.3 認証方針

本アプリでは、ログイン後にJWTを発行し、以降のAPIアクセスではリクエストヘッダーにJWTを付与する。

### 認証ヘッダー

```http
Authorization: Bearer {accessToken}
```

### 認証が必要なAPI

ログイン・ユーザー登録以外のAPIは、原則として認証必須とする。

| API分類 | 認証 |
|---|---|
| ユーザー登録 | 不要 |
| ログイン | 不要 |
| ログアウト | 必要 |
| 食材API | 必要 |
| レシピAPI | 必要 |
| 買い物リストAPI | 必要 |
| ダッシュボードAPI | 必要 |
| 画像アップロードAPI | 必要 |
| 設定API | 必要 |

---

## 1.4 共通URL設計

| 対象 | URL |
|---|---|
| 認証 | `/api/auth` |
| ユーザー | `/api/users` |
| ファイル | `/api/files` |
| 食材 | `/api/ingredients` |
| カテゴリ | `/api/categories` |
| 保存場所 | `/api/storage-locations` |
| 消費ログ | `/api/consumption-logs` |
| 廃棄ログ | `/api/disposal-logs` |
| 食材テンプレート | `/api/ingredient-templates` |
| レシピ | `/api/recipes` |
| 買い物リスト | `/api/shopping-list-items` |
| ダッシュボード | `/api/dashboard` |

---

## 1.5 共通レスポンス方針

### 1.5.1 一覧取得レスポンス

一覧取得APIは、原則として配列で返す。

```json
[
  {
    "id": 1,
    "name": "牛乳"
  }
]
```

### 1.5.2 詳細取得レスポンス

詳細取得APIは、1件のオブジェクトで返す。

```json
{
  "id": 1,
  "name": "牛乳"
}
```

### 1.5.3 登録・更新レスポンス

登録・更新APIは、登録・更新後のデータを返す。

```json
{
  "id": 1,
  "name": "牛乳"
}
```

### 1.5.4 削除レスポンス

削除APIは、メッセージを返す。

```json
{
  "message": "削除しました。"
}
```

### 1.5.5 認証レスポンス

ログイン成功時は、アクセストークンとログインユーザー情報を返す。

```json
{
  "accessToken": "xxxxx.yyyyy.zzzzz",
  "tokenType": "Bearer",
  "user": {
    "id": 1,
    "name": "田中太郎",
    "email": "taro@example.com"
  }
}
```

---

# 2. API一覧

---

## 2.1 認証API

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | ユーザー登録 | POST | `/api/auth/register` | 不要 | A |
| 2 | ログイン | POST | `/api/auth/login` | 不要 | A |
| 3 | ログアウト | POST | `/api/auth/logout` | 必要 | A |
| 4 | ログイン中ユーザー取得 | GET | `/api/auth/me` | 必要 | A |

---

## 2.2 ユーザーAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | ユーザー情報取得 | GET | `/api/users/me` | 必要 | A |
| 2 | ユーザー情報更新 | PUT | `/api/users/me` | 必要 | B |
| 3 | パスワード変更 | PUT | `/api/users/me/password` | 必要 | B |
| 4 | ユーザー設定取得 | GET | `/api/users/me/settings` | 必要 | A |
| 5 | ユーザー設定更新 | PUT | `/api/users/me/settings` | 必要 | B |

---

## 2.3 画像アップロードAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | 画像アップロード | POST | `/api/files/images` | 必要 | A |
| 2 | 画像取得 | GET | `/api/files/images/{fileName}` | 必要 | B |
| 3 | 画像削除 | DELETE | `/api/files/images/{fileName}` | 必要 | C |

---

## 2.4 食材API

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | 食材一覧取得 | GET | `/api/ingredients` | 必要 | A |
| 2 | 食材詳細取得 | GET | `/api/ingredients/{id}` | 必要 | A |
| 3 | 食材登録 | POST | `/api/ingredients` | 必要 | A |
| 4 | 食材更新 | PUT | `/api/ingredients/{id}` | 必要 | A |
| 5 | 食材削除 | DELETE | `/api/ingredients/{id}` | 必要 | A |
| 6 | 最近登録した食材取得 | GET | `/api/ingredients/recent` | 必要 | A |
| 7 | 期限間近食材取得 | GET | `/api/ingredients/expiring-soon` | 必要 | A |
| 8 | 在庫切れ食材取得 | GET | `/api/ingredients/out-of-stock` | 必要 | A |
| 9 | 残り少ない食材取得 | GET | `/api/ingredients/running-low` | 必要 | B |

---

## 2.5 カテゴリAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | カテゴリ一覧取得 | GET | `/api/categories` | 必要 | A |
| 2 | カテゴリ登録 | POST | `/api/categories` | 必要 | B |
| 3 | カテゴリ更新 | PUT | `/api/categories/{id}` | 必要 | B |
| 4 | カテゴリ削除 | DELETE | `/api/categories/{id}` | 必要 | B |

---

## 2.6 保存場所API

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | 保存場所一覧取得 | GET | `/api/storage-locations` | 必要 | A |
| 2 | 保存場所登録 | POST | `/api/storage-locations` | 必要 | B |
| 3 | 保存場所更新 | PUT | `/api/storage-locations/{id}` | 必要 | B |
| 4 | 保存場所削除 | DELETE | `/api/storage-locations/{id}` | 必要 | B |

---

## 2.7 消費API

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | 消費登録 | POST | `/api/ingredients/{id}/consume` | 必要 | A |
| 2 | 消費履歴一覧取得 | GET | `/api/consumption-logs` | 必要 | B |
| 3 | 食材別消費履歴取得 | GET | `/api/ingredients/{id}/consumption-logs` | 必要 | B |

---

## 2.8 廃棄API

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | 廃棄登録 | POST | `/api/ingredients/{id}/dispose` | 必要 | A |
| 2 | 廃棄履歴一覧取得 | GET | `/api/disposal-logs` | 必要 | A |
| 3 | 食材別廃棄履歴取得 | GET | `/api/ingredients/{id}/disposal-logs` | 必要 | B |

---

## 2.9 食材テンプレートAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | テンプレート一覧取得 | GET | `/api/ingredient-templates` | 必要 | A |
| 2 | テンプレート詳細取得 | GET | `/api/ingredient-templates/{id}` | 必要 | B |
| 3 | テンプレート登録 | POST | `/api/ingredient-templates` | 必要 | A |
| 4 | テンプレート更新 | PUT | `/api/ingredient-templates/{id}` | 必要 | B |
| 5 | テンプレート削除 | DELETE | `/api/ingredient-templates/{id}` | 必要 | B |
| 6 | テンプレートから食材追加 | POST | `/api/ingredient-templates/{id}/create-ingredient` | 必要 | A |

---

## 2.10 レシピAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | レシピ一覧取得 | GET | `/api/recipes` | 必要 | A |
| 2 | レシピ詳細取得 | GET | `/api/recipes/{id}` | 必要 | A |
| 3 | レシピ登録 | POST | `/api/recipes` | 必要 | A |
| 4 | レシピ更新 | PUT | `/api/recipes/{id}` | 必要 | B |
| 5 | レシピ削除 | DELETE | `/api/recipes/{id}` | 必要 | B |
| 6 | 下書きレシピ一覧取得 | GET | `/api/recipes/drafts` | 必要 | B |
| 7 | レシピから買い物リスト追加 | POST | `/api/recipes/{id}/add-to-shopping-list` | 必要 | A |
| 8 | 登録食材からレシピ提案 | GET | `/api/recipes/suggestions` | 必要 | C |
| 9 | 期限間近食材優先レシピ提案 | GET | `/api/recipes/suggestions/expiring-soon` | 必要 | C |

---

## 2.11 買い物リストAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | 買い物リスト一覧取得 | GET | `/api/shopping-list-items` | 必要 | A |
| 2 | 買い物リスト追加 | POST | `/api/shopping-list-items` | 必要 | A |
| 3 | 買い物リスト更新 | PUT | `/api/shopping-list-items/{id}` | 必要 | B |
| 4 | 買い物リスト削除 | DELETE | `/api/shopping-list-items/{id}` | 必要 | A |
| 5 | 購入済み状態更新 | PATCH | `/api/shopping-list-items/{id}/purchased` | 必要 | A |
| 6 | 購入済み項目を削除 | DELETE | `/api/shopping-list-items/purchased` | 必要 | B |

---

## 2.12 ダッシュボードAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 |
|---:|---|---|---|---|---|
| 1 | 集計情報取得 | GET | `/api/dashboard/summary` | 必要 | A |
| 2 | 最近の廃棄履歴取得 | GET | `/api/dashboard/recent-disposals` | 必要 | A |
| 3 | 月別消費・廃棄グラフ用データ取得 | GET | `/api/dashboard/monthly-stats` | 必要 | B |
| 4 | よく廃棄される食材ランキング取得 | GET | `/api/dashboard/disposal-ranking` | 必要 | C |

---

# 3. 優先度Aで最初に作成するAPI

```http
POST   /api/auth/register
POST   /api/auth/login
POST   /api/auth/logout
GET    /api/auth/me

GET    /api/users/me
GET    /api/users/me/settings

POST   /api/files/images

GET    /api/categories
GET    /api/storage-locations

GET    /api/ingredients
GET    /api/ingredients/{id}
POST   /api/ingredients
PUT    /api/ingredients/{id}
DELETE /api/ingredients/{id}
GET    /api/ingredients/recent
GET    /api/ingredients/expiring-soon
GET    /api/ingredients/out-of-stock

POST   /api/ingredients/{id}/consume
POST   /api/ingredients/{id}/dispose
GET    /api/disposal-logs

GET    /api/ingredient-templates
POST   /api/ingredient-templates
POST   /api/ingredient-templates/{id}/create-ingredient

GET    /api/recipes
GET    /api/recipes/{id}
POST   /api/recipes
POST   /api/recipes/{id}/add-to-shopping-list

GET    /api/shopping-list-items
POST   /api/shopping-list-items
DELETE /api/shopping-list-items/{id}
PATCH  /api/shopping-list-items/{id}/purchased

GET    /api/dashboard/summary
GET    /api/dashboard/recent-disposals
```

---

# 4. API詳細設計：認証API

---

## 4.1 ユーザー登録

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ユーザー登録 |
| メソッド | POST |
| URL | `/api/auth/register` |
| 認証 | 不要 |
| 優先度 | A |
| 使用テーブル | users, user_settings |

### リクエスト例

```json
{
  "name": "田中太郎",
  "email": "taro@example.com",
  "password": "password123"
}
```

### レスポンス例

```json
{
  "id": 1,
  "name": "田中太郎",
  "email": "taro@example.com",
  "message": "ユーザー登録が完了しました。"
}
```

### 処理概要

1. メールアドレスの重複を確認する。
2. パスワードをハッシュ化する。
3. `users` に登録する。
4. `user_settings` に初期設定を登録する。
5. 登録結果を返却する。

---

## 4.2 ログイン

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ログイン |
| メソッド | POST |
| URL | `/api/auth/login` |
| 認証 | 不要 |
| 優先度 | A |
| 使用テーブル | users |

### リクエスト例

```json
{
  "email": "taro@example.com",
  "password": "password123"
}
```

### レスポンス例

```json
{
  "accessToken": "xxxxx.yyyyy.zzzzz",
  "tokenType": "Bearer",
  "user": {
    "id": 1,
    "name": "田中太郎",
    "email": "taro@example.com"
  }
}
```

### 処理概要

1. メールアドレスからユーザーを検索する。
2. パスワードを照合する。
3. 認証成功時にJWTを発行する。
4. JWTとユーザー情報を返却する。

---

## 4.3 ログアウト

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ログアウト |
| メソッド | POST |
| URL | `/api/auth/logout` |
| 認証 | 必要 |
| 優先度 | A |
| 使用テーブル | なし、または token_blacklist |

### リクエスト例

```http
POST /api/auth/logout
Authorization: Bearer xxxxx.yyyyy.zzzzz
```

### レスポンス例

```json
{
  "message": "ログアウトしました。"
}
```

### 処理概要

JWT方式では、サーバー側でセッションを持たない場合、基本的にはフロント側でトークンを削除する。

ただし、より安全にする場合は、ログアウト時にトークンを `token_blacklist` に登録し、以降そのトークンを使用できないようにする。

今回の設計では、画面にログアウトがあるため、ログアウトAPIを用意する。

---

## 4.4 ログイン中ユーザー取得

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ログイン中ユーザー取得 |
| メソッド | GET |
| URL | `/api/auth/me` |
| 認証 | 必要 |
| 優先度 | A |
| 使用テーブル | users |

### レスポンス例

```json
{
  "id": 1,
  "name": "田中太郎",
  "email": "taro@example.com",
  "profileImageUrl": "/images/users/user-1.png"
}
```

---

# 5. API詳細設計：ユーザーAPI

---

## 5.1 ユーザー情報取得

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ユーザー情報取得 |
| メソッド | GET |
| URL | `/api/users/me` |
| 認証 | 必要 |
| 優先度 | A |
| 使用テーブル | users |

### レスポンス例

```json
{
  "id": 1,
  "name": "田中太郎",
  "email": "taro@example.com",
  "profileImageUrl": "/images/users/user-1.png",
  "createdAt": "2026-06-01T10:00:00"
}
```

---

## 5.2 ユーザー情報更新

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ユーザー情報更新 |
| メソッド | PUT |
| URL | `/api/users/me` |
| 認証 | 必要 |
| 優先度 | B |
| 使用テーブル | users |

### リクエスト例

```json
{
  "name": "田中太郎",
  "profileImageUrl": "/images/users/user-1.png"
}
```

### レスポンス例

```json
{
  "id": 1,
  "name": "田中太郎",
  "email": "taro@example.com",
  "profileImageUrl": "/images/users/user-1.png"
}
```

---

## 5.3 パスワード変更

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | パスワード変更 |
| メソッド | PUT |
| URL | `/api/users/me/password` |
| 認証 | 必要 |
| 優先度 | B |
| 使用テーブル | users |

### リクエスト例

```json
{
  "currentPassword": "password123",
  "newPassword": "newPassword123"
}
```

### レスポンス例

```json
{
  "message": "パスワードを変更しました。"
}
```

---

## 5.4 ユーザー設定取得

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ユーザー設定取得 |
| メソッド | GET |
| URL | `/api/users/me/settings` |
| 認証 | 必要 |
| 優先度 | A |
| 使用テーブル | user_settings |

### レスポンス例

```json
{
  "theme": "light",
  "expirationWarningDays": 3,
  "lowStockThreshold": 1,
  "notificationEnabled": true
}
```

---

## 5.5 ユーザー設定更新

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ユーザー設定更新 |
| メソッド | PUT |
| URL | `/api/users/me/settings` |
| 認証 | 必要 |
| 優先度 | B |
| 使用テーブル | user_settings |

### リクエスト例

```json
{
  "theme": "dark",
  "expirationWarningDays": 5,
  "lowStockThreshold": 2,
  "notificationEnabled": false
}
```

### レスポンス例

```json
{
  "theme": "dark",
  "expirationWarningDays": 5,
  "lowStockThreshold": 2,
  "notificationEnabled": false
}
```

---

# 6. API詳細設計：画像アップロードAPI

---

## 6.1 画像アップロード

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | 画像アップロード |
| メソッド | POST |
| URL | `/api/files/images` |
| 認証 | 必要 |
| 優先度 | A |
| Content-Type | multipart/form-data |
| 使用テーブル | uploaded_files |

### リクエスト例

```http
POST /api/files/images
Content-Type: multipart/form-data
Authorization: Bearer xxxxx.yyyyy.zzzzz

file: sample.jpg
uploadType: recipe
```

### リクエスト項目

| 項目 | 型 | 必須 | 内容 |
|---|---|---|---|
| file | file | ○ | アップロードする画像 |
| uploadType | string | ○ | `ingredient`, `recipe`, `user` のいずれか |

### レスポンス例

```json
{
  "id": 1,
  "fileName": "20260601100000_sample.jpg",
  "originalFileName": "sample.jpg",
  "fileUrl": "/images/recipes/20260601100000_sample.jpg",
  "uploadType": "recipe",
  "contentType": "image/jpeg",
  "fileSize": 204800
}
```

### 処理概要

1. ファイルが画像形式か確認する。
2. ファイルサイズを確認する。
3. 保存用ファイル名を生成する。
4. サーバー上の画像保存ディレクトリに保存する。
5. `uploaded_files` にファイル情報を登録する。
6. 画像URLを返却する。

---

## 6.2 画像取得

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | 画像取得 |
| メソッド | GET |
| URL | `/api/files/images/{fileName}` |
| 認証 | 必要 |
| 優先度 | B |
| 使用テーブル | uploaded_files |

### レスポンス

画像ファイルをそのまま返す。

```http
Content-Type: image/jpeg
```

---

## 6.3 画像削除

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | 画像削除 |
| メソッド | DELETE |
| URL | `/api/files/images/{fileName}` |
| 認証 | 必要 |
| 優先度 | C |
| 使用テーブル | uploaded_files |

### レスポンス例

```json
{
  "message": "画像を削除しました。"
}
```

---

# 7. API詳細設計：食材API

---

## 7.1 食材一覧取得

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | 食材一覧取得 |
| メソッド | GET |
| URL | `/api/ingredients` |
| 認証 | 必要 |
| 優先度 | A |
| 使用テーブル | ingredients, categories, storage_locations |

### クエリパラメータ

| パラメータ | 型 | 必須 | 説明 |
|---|---|---|---|
| keyword | string | 任意 | 食材名で検索する |
| categoryId | number | 任意 | カテゴリIDで絞り込む |
| storageLocationId | number | 任意 | 保存場所IDで絞り込む |
| expirationStatus | string | 任意 | `expired`, `warning`, `normal` |
| sort | string | 任意 | 並び替え項目 |
| order | string | 任意 | `asc` または `desc` |

### レスポンス例

```json
[
  {
    "id": 1,
    "name": "牛乳",
    "categoryId": 5,
    "categoryName": "乳製品",
    "storageLocationId": 1,
    "storageLocationName": "冷蔵庫",
    "quantity": 200,
    "unit": "ml",
    "expirationDate": "2026-06-03",
    "expirationStatus": "期限間近",
    "daysUntilExpiration": 2,
    "imageUrl": "/images/ingredients/milk.jpg",
    "memo": "低脂肪"
  }
]
```

---

## 7.2 食材詳細取得

```http
GET /api/ingredients/{id}
```

### レスポンス例

```json
{
  "id": 1,
  "name": "牛乳",
  "categoryId": 5,
  "categoryName": "乳製品",
  "storageLocationId": 1,
  "storageLocationName": "冷蔵庫",
  "quantity": 200,
  "unit": "ml",
  "expirationDate": "2026-06-03",
  "expirationStatus": "期限間近",
  "daysUntilExpiration": 2,
  "imageUrl": "/images/ingredients/milk.jpg",
  "memo": "低脂肪"
}
```

---

## 7.3 食材登録

```http
POST /api/ingredients
```

### リクエスト例

```json
{
  "name": "牛乳",
  "categoryId": 5,
  "storageLocationId": 1,
  "quantity": 1,
  "unit": "本",
  "expirationDate": "2026-06-05",
  "imageUrl": "/images/ingredients/milk.jpg",
  "memo": "低脂肪"
}
```

### レスポンス例

```json
{
  "id": 2,
  "name": "牛乳",
  "categoryId": 5,
  "storageLocationId": 1,
  "quantity": 1,
  "unit": "本",
  "expirationDate": "2026-06-05",
  "imageUrl": "/images/ingredients/milk.jpg",
  "memo": "低脂肪"
}
```

---

## 7.4 食材更新

```http
PUT /api/ingredients/{id}
```

---

## 7.5 食材削除

```http
DELETE /api/ingredients/{id}
```

### レスポンス例

```json
{
  "message": "食材を削除しました。"
}
```

---

## 7.6 最近登録した食材取得

```http
GET /api/ingredients/recent?limit=4
```

---

## 7.7 期限間近食材取得

```http
GET /api/ingredients/expiring-soon
```

---

## 7.8 在庫切れ食材取得

```http
GET /api/ingredients/out-of-stock
```

---

## 7.9 残り少ない食材取得

```http
GET /api/ingredients/running-low
```

---

# 8. API詳細設計：カテゴリAPI

## 8.1 カテゴリ一覧取得

```http
GET /api/categories
```

### レスポンス例

```json
[
  {
    "id": 1,
    "name": "野菜"
  }
]
```

---

## 8.2 カテゴリ登録

```http
POST /api/categories
```

---

## 8.3 カテゴリ更新

```http
PUT /api/categories/{id}
```

---

## 8.4 カテゴリ削除

```http
DELETE /api/categories/{id}
```

---

# 9. API詳細設計：保存場所API

## 9.1 保存場所一覧取得

```http
GET /api/storage-locations
```

---

## 9.2 保存場所登録

```http
POST /api/storage-locations
```

---

## 9.3 保存場所更新

```http
PUT /api/storage-locations/{id}
```

---

## 9.4 保存場所削除

```http
DELETE /api/storage-locations/{id}
```

---

# 10. API詳細設計：消費API

## 10.1 消費登録

```http
POST /api/ingredients/{id}/consume
```

### リクエスト例

```json
{
  "consumedQuantity": 1,
  "consumedDate": "2026-06-01",
  "memo": "朝食で使用"
}
```

### レスポンス例

```json
{
  "id": 1,
  "ingredientId": 2,
  "consumedQuantity": 1,
  "consumedDate": "2026-06-01",
  "remainingQuantity": 5
}
```

---

## 10.2 消費履歴一覧取得

```http
GET /api/consumption-logs
```

---

## 10.3 食材別消費履歴取得

```http
GET /api/ingredients/{id}/consumption-logs
```

---

# 11. API詳細設計：廃棄API

## 11.1 廃棄登録

```http
POST /api/ingredients/{id}/dispose
```

### リクエスト例

```json
{
  "disposedQuantity": 1,
  "disposedDate": "2026-06-01",
  "reason": "消費期限切れ",
  "memo": "傷んでいたため"
}
```

---

## 11.2 廃棄履歴一覧取得

```http
GET /api/disposal-logs
```

---

## 11.3 食材別廃棄履歴取得

```http
GET /api/ingredients/{id}/disposal-logs
```

---

# 12. API詳細設計：食材テンプレートAPI

## 12.1 テンプレート一覧取得

```http
GET /api/ingredient-templates
```

---

## 12.2 テンプレート詳細取得

```http
GET /api/ingredient-templates/{id}
```

---

## 12.3 テンプレート登録

```http
POST /api/ingredient-templates
```

---

## 12.4 テンプレート更新

```http
PUT /api/ingredient-templates/{id}
```

---

## 12.5 テンプレート削除

```http
DELETE /api/ingredient-templates/{id}
```

---

## 12.6 テンプレートから食材追加

```http
POST /api/ingredient-templates/{id}/create-ingredient
```

---

# 13. API詳細設計：レシピAPI

## 13.1 レシピ一覧取得

```http
GET /api/recipes
```

### レスポンス例

```json
[
  {
    "id": 1,
    "title": "彩り温野菜のハーブロースト",
    "subtitle": "冷蔵庫の整理にもぴったり",
    "description": "冷蔵庫に余りがちな根菜類を使う一品です。",
    "category": "主菜 / 洋食",
    "cookingTimeMinutes": 30,
    "imageUrl": "/images/recipes/roast-vegetables.jpg",
    "isDraft": false,
    "tags": ["野菜", "時短"],
    "ingredients": ["じゃがいも", "人参"]
  }
]
```

---

## 13.2 レシピ詳細取得

```http
GET /api/recipes/{id}
```

---

## 13.3 レシピ登録

```http
POST /api/recipes
```

### リクエスト例

```json
{
  "title": "彩り温野菜のハーブロースト",
  "subtitle": "冷蔵庫の整理にもぴったり",
  "description": "冷蔵庫に余りがちな根菜類を中心に使う一品です。",
  "category": "主菜 / 洋食",
  "cookingTimeMinutes": 30,
  "imageUrl": "/images/recipes/roast-vegetables.jpg",
  "memo": "ハーブは好みで調整してください。",
  "isDraft": false,
  "ingredients": [
    {
      "ingredientName": "じゃがいも",
      "requiredQuantity": 2,
      "unit": "個",
      "displayOrder": 1
    }
  ],
  "steps": [
    {
      "stepNumber": 1,
      "title": "野菜の下準備",
      "instruction": "じゃがいも、人参は一口大に切ります。"
    }
  ],
  "tags": ["野菜", "主菜"]
}
```

---

## 13.4 レシピ更新

```http
PUT /api/recipes/{id}
```

---

## 13.5 レシピ削除

```http
DELETE /api/recipes/{id}
```

---

## 13.6 下書きレシピ一覧取得

```http
GET /api/recipes/drafts
```

---

## 13.7 レシピから買い物リスト追加

```http
POST /api/recipes/{id}/add-to-shopping-list
```

### リクエスト例

```json
{
  "ingredientIds": [1, 2, 3]
}
```

### レスポンス例

```json
{
  "message": "買い物リストに追加しました。",
  "addedCount": 3
}
```

---

## 13.8 登録食材からレシピ提案

```http
GET /api/recipes/suggestions
```

---

## 13.9 期限間近食材優先レシピ提案

```http
GET /api/recipes/suggestions/expiring-soon
```

---

# 14. API詳細設計：買い物リストAPI

## 14.1 買い物リスト一覧取得

```http
GET /api/shopping-list-items
```

---

## 14.2 買い物リスト追加

```http
POST /api/shopping-list-items
```

---

## 14.3 買い物リスト更新

```http
PUT /api/shopping-list-items/{id}
```

---

## 14.4 買い物リスト削除

```http
DELETE /api/shopping-list-items/{id}
```

---

## 14.5 購入済み状態更新

```http
PATCH /api/shopping-list-items/{id}/purchased
```

---

## 14.6 購入済み項目を削除

```http
DELETE /api/shopping-list-items/purchased
```

---

# 15. API詳細設計：ダッシュボードAPI

## 15.1 集計情報取得

```http
GET /api/dashboard/summary
```

### レスポンス例

```json
{
  "weeklySavedCount": 15,
  "lastWeekSavedCount": 12,
  "weeklySavedRate": 25,
  "monthlyConsumedCount": 85,
  "monthlyDisposedCount": 15,
  "consumptionRate": 85,
  "disposalRate": 15
}
```

---

## 15.2 最近の廃棄履歴取得

```http
GET /api/dashboard/recent-disposals
```

---

## 15.3 月別消費・廃棄グラフ用データ取得

```http
GET /api/dashboard/monthly-stats
```

---

## 15.4 よく廃棄される食材ランキング取得

```http
GET /api/dashboard/disposal-ranking
```

---

# 16. エラーレスポンス方針

## 16.1 単一エラー

```json
{
  "status": 404,
  "error": "Not Found",
  "message": "指定された食材が存在しません",
  "path": "/api/ingredients/999"
}
```

## 16.2 複数エラー

```json
{
  "status": 400,
  "error": "Bad Request",
  "message": "入力内容に誤りがあります",
  "path": "/api/ingredients",
  "errors": [
    {
      "field": "name",
      "message": "食材名を入力してください"
    }
  ]
}
```

## 16.3 HTTPステータス

| ステータス | 使用場面 |
|---:|---|
| 200 | 正常に取得・更新・削除できた |
| 201 | 正常に登録できた |
| 400 | 入力チェックエラー |
| 401 | 未認証 |
| 403 | 権限なし |
| 404 | 指定されたデータが存在しない |
| 409 | 重複、在庫超過などの競合 |
| 413 | ファイルサイズ超過 |
| 415 | 対応していないファイル形式 |
| 500 | サーバー内部エラー |

---

# 17. Controller構成案

| Controller | 担当API |
|---|---|
| AuthController | 認証API |
| UserController | ユーザーAPI |
| FileController | 画像アップロードAPI |
| IngredientController | 食材API |
| CategoryController | カテゴリAPI |
| StorageLocationController | 保存場所API |
| ConsumptionLogController | 消費API |
| DisposalLogController | 廃棄API |
| IngredientTemplateController | 食材テンプレートAPI |
| RecipeController | レシピAPI |
| ShoppingListItemController | 買い物リストAPI |
| DashboardController | ダッシュボードAPI |

---

# 18. 実装順序

## 18.1 第1段階：認証・共通基盤

| 順番 | 実装内容 |
|---:|---|
| 1 | ユーザー登録 |
| 2 | ログイン |
| 3 | JWT認証処理 |
| 4 | ログイン中ユーザー取得 |
| 5 | ログアウト |
| 6 | 画像アップロード |

---

## 18.2 第2段階：マスタ・食材管理

| 順番 | 実装内容 |
|---:|---|
| 1 | カテゴリ一覧取得 |
| 2 | 保存場所一覧取得 |
| 3 | 食材登録 |
| 4 | 食材一覧取得 |
| 5 | 食材詳細取得 |
| 6 | 食材更新 |
| 7 | 食材削除 |
| 8 | 最近登録した食材取得 |

---

## 18.3 第3段階：消費・廃棄・買い物リスト

| 順番 | 実装内容 |
|---:|---|
| 1 | 消費登録 |
| 2 | 廃棄登録 |
| 3 | 期限間近食材取得 |
| 4 | 在庫切れ食材取得 |
| 5 | 買い物リスト一覧取得 |
| 6 | 買い物リスト追加 |
| 7 | 購入済み状態更新 |
| 8 | 買い物リスト削除 |

---

## 18.4 第4段階：テンプレート・レシピ

| 順番 | 実装内容 |
|---:|---|
| 1 | テンプレート一覧取得 |
| 2 | テンプレート登録 |
| 3 | テンプレートから食材追加 |
| 4 | レシピ一覧取得 |
| 5 | レシピ詳細取得 |
| 6 | レシピ登録 |
| 7 | レシピから買い物リスト追加 |

---

## 18.5 第5段階：ダッシュボード・設定

| 順番 | 実装内容 |
|---:|---|
| 1 | 集計情報取得 |
| 2 | 最近の廃棄履歴取得 |
| 3 | ユーザー設定取得 |
| 4 | ユーザー設定更新 |
| 5 | 月別消費・廃棄グラフ用データ取得 |

---

# 19. 設計上の補足

---

## 19.1 ユーザーごとにデータを分ける

ログイン機能を実装するため、食材、レシピ、買い物リスト、テンプレート、ログ情報はユーザーごとに管理する。

そのため、DB設計では以下の主要テーブルに `user_id` を持たせる。

- ingredients
- consumption_logs
- disposal_logs
- ingredient_templates
- recipes
- shopping_list_items
- uploaded_files
- user_settings

---

## 19.2 画像はDBに直接保存しない

画像ファイルそのものはDBに保存しない。

DBには画像のパスまたはURLを保存する。

例：

```text
/images/recipes/roast-vegetables.jpg
/images/ingredients/milk.jpg
/images/users/user-1.png
```

---

## 19.3 JWTはフロント側で保持する

ログイン成功時に返却されたJWTは、React側で保持する。

保存場所は以下のどちらかとする。

| 保存場所 | 内容 |
|---|---|
| localStorage | 実装が簡単。ただしXSSに注意 |
| httpOnly Cookie | 安全性が高い。ただし実装は少し複雑 |

研修開発では、実装難易度を考慮して `localStorage` 管理でも可とする。

---

## 19.4 ログアウト処理

ログアウト時は、以下を行う。

1. `/api/auth/logout` を呼び出す。
2. React側でJWTを削除する。
3. ログイン画面へ遷移する。

---

## 19.5 画像アップロードの流れ

画像を使う画面では、以下の流れで処理する。

1. 画像アップロードAPIを呼び出す。
2. 画像URLを受け取る。
3. 食材登録、レシピ登録、プロフィール更新のリクエストに `imageUrl` として含める。

---

## 19.6 レシピ登録・更新はトランザクションで行う

レシピ登録・更新では、以下の複数テーブルを同時に更新する。

- recipes
- recipe_ingredients
- recipe_steps
- recipe_tags

途中で失敗した場合は、すべてロールバックする。

---

# 20. 備考

本API設計書は、現在の画面設計に存在する機能をすべて実現することを前提としている。

そのため、以下の機能も実装対象とする。

- ログイン
- ログアウト
- ユーザー登録
- ユーザー設定
- 画像アップロード
- ユーザー別データ管理

以上。