# 冷蔵庫食材レスキューアプリ API設計書

## 目次

- [1. 目的](#1-purpose)
- [2. API設計方針](#2-policy)
- [3. 共通仕様](#3-common)
- [4. 実装フェーズ](#4-phases)
- [5. MVP API一覧](#5-mvp-list)
- [6. 認証API](#6-auth)
- [7. マスタAPI](#7-master)
- [8. 食材API](#8-ingredients)
- [9. 消費・廃棄API](#9-logs)
- [10. 買い物リストAPI](#10-shopping)
- [11. レシピ閲覧API](#11-recipes-read)
- [12. ダッシュボードAPI](#12-dashboard)
- [13. 拡張API一覧](#13-extension-list)
- [14. 拡張手順](#14-extension-steps)
- [15. TypeScript型方針](#15-typescript)

<a id="1-purpose"></a>
## 1. 目的

本書は、冷蔵庫食材レスキューアプリのAPI仕様を定義する。

設計はMVPを先に完成させ、その後に画像、食材テンプレート、レシピ登録、設定、集計強化を段階的に拡張する前提とする。

<a id="2-policy"></a>
## 2. API設計方針

| 項目 | 方針 |
|---|---|
| API形式 | REST API |
| データ形式 | JSON |
| 認証 | JWT Bearer Token |
| URL | 小文字、複数形、ケバブケース |
| JSON項目 | camelCase |
| DB項目 | snake_case |
| 日付 | `yyyy-MM-dd` |
| 日時 | ISO 8601文字列 |
| ユーザー分離 | 認証ユーザーIDで自分のデータだけ操作する |

<a id="3-common"></a>
## 3. 共通仕様

### 認証ヘッダー

```text
Authorization: Bearer {accessToken}
```

### 共通メッセージレスポンス

```json
{
  "message": "処理が完了しました"
}
```

### 共通エラーレスポンス

```json
{
  "status": 400,
  "code": "VALIDATION_ERROR",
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

### 成功HTTPステータス

MVP APIの正常系ステータスは以下で固定する。

| API | HTTP | 補足 |
|---|---:|---|
| `POST /api/auth/register` | 201 | ユーザーを新規作成する |
| `POST /api/auth/login` | 200 | JWTを発行する |
| `POST /api/auth/logout` | 200 | フロントエンド側のJWT削除を前提にメッセージを返す |
| `GET /api/auth/me` | 200 | ログイン中ユーザーを返す |
| `GET /api/categories` | 200 | 一覧を返す |
| `GET /api/storage-locations` | 200 | 一覧を返す |
| `GET /api/ingredients` | 200 | 一覧を返す |
| `GET /api/ingredients/{id}` | 200 | 詳細を返す |
| `POST /api/ingredients` | 201 | 食材を新規作成する |
| `PUT /api/ingredients/{id}` | 200 | 更新後の食材を返す |
| `DELETE /api/ingredients/{id}` | 200 | メッセージを返す。204は使わない |
| `POST /api/ingredients/{id}/consume` | 201 | 消費ログを新規作成する |
| `POST /api/ingredients/{id}/dispose` | 201 | 廃棄ログを新規作成する |
| `GET /api/shopping-list-items` | 200 | 一覧を返す |
| `POST /api/shopping-list-items` | 201 | 買い物リスト項目を新規作成する |
| `PATCH /api/shopping-list-items/{id}/purchased` | 200 | 更新後の項目を返す |
| `DELETE /api/shopping-list-items/{id}` | 200 | メッセージを返す。204は使わない |
| `DELETE /api/shopping-list-items/purchased` | 200 | メッセージを返す。204は使わない |
| `GET /api/recipes` | 200 | 一覧を返す |
| `GET /api/recipes/{id}` | 200 | 詳細を返す |
| `GET /api/dashboard` | 200 | 集計結果を返す |

### 認可エラー方針

ユーザー所有データは情報漏えいを避けるため、他ユーザー所有のIDを指定された場合は404を返す。自ユーザーの削除済み食材に対する更新、削除、消費、廃棄は409 `STATE_CONFLICT` を返す。管理権限など明示的な権限不足を扱う拡張機能では403を使う。

<a id="4-phases"></a>
## 4. 実装フェーズ

| フェーズ | 目的 | API範囲 |
|---|---|---|
| Phase 1 | MVP完成 | 認証、マスタ、食材、消費・廃棄、買い物リスト、レシピ閲覧、簡易ダッシュボード |
| Phase 2 | 日常入力の効率化 | 画像アップロード、食材テンプレート |
| Phase 3 | レシピ管理 | レシピ登録、編集、削除、下書き、買い物リスト追加 |
| Phase 4 | 個人設定 | ユーザー設定、プロフィール編集 |
| Phase 5 | 分析強化 | 月別統計、廃棄ランキング、レシピ提案 |

<a id="5-mvp-list"></a>
## 5. MVP API一覧

| No | API | 認証 | 優先度 |
|---:|---|---|---|
| 1 | `POST /api/auth/register` | 不要 | A |
| 2 | `POST /api/auth/login` | 不要 | A |
| 3 | `POST /api/auth/logout` | 必要 | A |
| 4 | `GET /api/auth/me` | 必要 | A |
| 5 | `GET /api/categories` | 必要 | A |
| 6 | `GET /api/storage-locations` | 必要 | A |
| 7 | `GET /api/ingredients` | 必要 | A |
| 8 | `GET /api/ingredients/{id}` | 必要 | A |
| 9 | `POST /api/ingredients` | 必要 | A |
| 10 | `PUT /api/ingredients/{id}` | 必要 | A |
| 11 | `DELETE /api/ingredients/{id}` | 必要 | A |
| 12 | `POST /api/ingredients/{id}/consume` | 必要 | A |
| 13 | `POST /api/ingredients/{id}/dispose` | 必要 | A |
| 14 | `GET /api/shopping-list-items` | 必要 | A |
| 15 | `POST /api/shopping-list-items` | 必要 | A |
| 16 | `PATCH /api/shopping-list-items/{id}/purchased` | 必要 | A |
| 17 | `DELETE /api/shopping-list-items/{id}` | 必要 | A |
| 18 | `DELETE /api/shopping-list-items/purchased` | 必要 | A |
| 19 | `GET /api/recipes` | 必要 | A |
| 20 | `GET /api/recipes/{id}` | 必要 | A |
| 21 | `GET /api/dashboard` | 必要 | A |

<a id="6-auth"></a>
## 6. 認証API

### 6.1 ユーザー登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/auth/register` |
| 認証 | 不要 |

リクエスト:

```json
{
  "name": "Alex Kitchen",
  "email": "alex@example.com",
  "password": "password123"
}
```

レスポンス:

```json
{
  "id": 1,
  "name": "Alex Kitchen",
  "email": "alex@example.com"
}
```

### 6.2 ログイン

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/auth/login` |
| 認証 | 不要 |

リクエスト:

```json
{
  "email": "alex@example.com",
  "password": "password123"
}
```

レスポンス:

```json
{
  "accessToken": "xxxxx.yyyyy.zzzzz",
  "tokenType": "Bearer",
  "user": {
    "id": 1,
    "name": "Alex Kitchen",
    "email": "alex@example.com"
  }
}
```

### 6.3 ログアウト

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/auth/logout` |
| 認証 | 必要 |

MVPではサーバー側のトークンブラックリスト管理を行わない。フロントエンドでJWTを削除する。

レスポンス:

```json
{
  "message": "ログアウトしました"
}
```

### 6.4 ログイン中ユーザー取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/auth/me` |
| 認証 | 必要 |

レスポンス:

```json
{
  "id": 1,
  "name": "Alex Kitchen",
  "email": "alex@example.com"
}
```

<a id="7-master"></a>
## 7. マスタAPI

MVPではカテゴリ、保存場所は読み取り専用とする。

### 7.1 カテゴリ一覧

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/categories` |
| 認証 | 必要 |

レスポンス:

```json
[
  { "id": 1, "name": "野菜" },
  { "id": 2, "name": "乳製品・卵" }
]
```

### 7.2 保存場所一覧

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/storage-locations` |
| 認証 | 必要 |

レスポンス:

```json
[
  { "id": 1, "name": "冷蔵庫" },
  { "id": 2, "name": "冷凍庫" },
  { "id": 3, "name": "常温" }
]
```

<a id="8-ingredients"></a>
## 8. 食材API

### 8.1 食材一覧取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/ingredients` |
| 認証 | 必要 |

クエリ:

| パラメータ | 必須 | 内容 |
|---|---|---|
| keyword | 任意 | 食材名検索 |
| categoryId | 任意 | カテゴリ絞り込み |
| storageLocationId | 任意 | 保存場所絞り込み |
| sort | 任意 | `expirationDate`, `createdAt`, `name` |
| order | 任意 | `asc`, `desc` |

未指定時は `sort=expirationDate`、`order=asc` とする。`keyword` は前後空白を除去し、食材名の部分一致で検索する。

レスポンス:

```json
[
  {
    "id": 1,
    "name": "牛乳",
    "categoryId": 2,
    "categoryName": "乳製品・卵",
    "storageLocationId": 1,
    "storageLocationName": "冷蔵庫",
    "quantity": 1,
    "unit": "本",
    "expirationDate": "2026-06-04",
    "expirationStatus": "warning",
    "daysUntilExpiration": 3,
    "imageUrl": "/sample/milk.jpg",
    "memo": "開封済み",
    "createdAt": "2026-06-01T10:00:00",
    "updatedAt": "2026-06-01T10:00:00"
  }
]
```

論理削除済み食材は返さない。

### 8.2 食材詳細取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/ingredients/{id}` |
| 認証 | 必要 |

レスポンスは食材一覧の要素と同じ形式。

### 8.3 食材登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/ingredients` |
| 認証 | 必要 |

リクエスト:

```json
{
  "name": "牛乳",
  "categoryId": 2,
  "storageLocationId": 1,
  "quantity": 1,
  "unit": "本",
  "expirationDate": "2026-06-04",
  "imageUrl": "/sample/milk.jpg",
  "memo": "開封済み"
}
```

レスポンスは登録後の食材。

### 8.4 食材更新

| 項目 | 内容 |
|---|---|
| メソッド | PUT |
| URL | `/api/ingredients/{id}` |
| 認証 | 必要 |

リクエストは食材登録と同じ。

### 8.5 食材削除

| 項目 | 内容 |
|---|---|
| メソッド | DELETE |
| URL | `/api/ingredients/{id}` |
| 認証 | 必要 |

物理削除ではなく論理削除する。消費・廃棄履歴は保持する。

レスポンス:

```json
{
  "message": "食材を削除しました"
}
```

<a id="9-logs"></a>
## 9. 消費・廃棄API

### 9.1 消費登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/ingredients/{id}/consume` |
| 認証 | 必要 |

リクエスト:

```json
{
  "quantity": 1,
  "date": "2026-06-01",
  "memo": "朝食で使用"
}
```

レスポンス:

```json
{
  "id": 10,
  "ingredientId": 1,
  "ingredientName": "牛乳",
  "unit": "本",
  "quantity": 1,
  "date": "2026-06-01",
  "remainingQuantity": 0,
  "memo": "朝食で使用"
}
```

`ingredientName` と `unit` は、ログ登録時点の食材名・単位を返す。

### 9.2 廃棄登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/ingredients/{id}/dispose` |
| 認証 | 必要 |

リクエスト:

```json
{
  "quantity": 1,
  "date": "2026-06-01",
  "reason": "期限切れ",
  "memo": "においが気になった"
}
```

レスポンス:

```json
{
  "id": 20,
  "ingredientId": 1,
  "ingredientName": "牛乳",
  "unit": "本",
  "quantity": 1,
  "date": "2026-06-01",
  "reason": "期限切れ",
  "remainingQuantity": 0,
  "memo": "においが気になった"
}
```

`ingredientName` と `unit` は、ログ登録時点の食材名・単位を返す。

<a id="10-shopping"></a>
## 10. 買い物リストAPI

### 10.1 一覧取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/shopping-list-items` |
| 認証 | 必要 |

レスポンス:

```json
[
  {
    "id": 1,
    "name": "牛乳",
    "quantity": 1,
    "unit": "本",
    "isPurchased": false,
    "sourceType": "manual",
    "createdAt": "2026-06-01T10:00:00",
    "updatedAt": "2026-06-01T10:00:00"
  }
]
```

### 10.2 追加

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/shopping-list-items` |
| 認証 | 必要 |

リクエスト:

```json
{
  "name": "牛乳",
  "quantity": 1,
  "unit": "本"
}
```

レスポンス:

```json
{
  "id": 1,
  "name": "牛乳",
  "quantity": 1,
  "unit": "本",
  "isPurchased": false,
  "sourceType": "manual",
  "createdAt": "2026-06-01T10:00:00",
  "updatedAt": "2026-06-01T10:00:00"
}
```

### 10.3 購入済み更新

| 項目 | 内容 |
|---|---|
| メソッド | PATCH |
| URL | `/api/shopping-list-items/{id}/purchased` |
| 認証 | 必要 |

リクエスト:

```json
{
  "isPurchased": true
}
```

レスポンス:

```json
{
  "id": 1,
  "name": "牛乳",
  "quantity": 1,
  "unit": "本",
  "isPurchased": true,
  "sourceType": "manual",
  "createdAt": "2026-06-01T10:00:00",
  "updatedAt": "2026-06-01T10:05:00"
}
```

### 10.4 削除

| 項目 | 内容 |
|---|---|
| メソッド | DELETE |
| URL | `/api/shopping-list-items/{id}` |
| 認証 | 必要 |

レスポンス:

```json
{
  "message": "買い物リスト項目を削除しました"
}
```

### 10.5 購入済み一括削除

| 項目 | 内容 |
|---|---|
| メソッド | DELETE |
| URL | `/api/shopping-list-items/purchased` |
| 認証 | 必要 |

レスポンス:

```json
{
  "message": "購入済み項目を削除しました"
}
```

<a id="11-recipes-read"></a>
## 11. レシピ閲覧API

MVPではレシピは閲覧のみ実装する。
MVPの閲覧対象はDB上で `is_public = TRUE` のレシピとする。Phase 3でユーザー作成レシピを追加する際は、本人だけが下書き・非公開レシピを見られるように拡張する。
DBの `description` がNULLの場合、APIは空文字 `""` を返す。`image_url` がNULLの場合、`imageUrl` はレスポンスに含めない。

### 11.1 レシピ一覧

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/recipes` |
| 認証 | 必要 |

レスポンス:

```json
[
  {
    "id": 1,
    "title": "彩り温野菜のハーブロースト",
    "description": "冷蔵庫の整理にも使いやすい一品です。",
    "cookingTimeMinutes": 30,
    "imageUrl": "/sample/roast-vegetables.jpg"
  }
]
```

### 11.2 レシピ詳細

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/recipes/{id}` |
| 認証 | 必要 |

レスポンス:

```json
{
  "id": 1,
  "title": "彩り温野菜のハーブロースト",
  "description": "冷蔵庫の整理にも使いやすい一品です。",
  "cookingTimeMinutes": 30,
  "imageUrl": "/sample/roast-vegetables.jpg",
  "ingredients": [
    {
      "name": "じゃがいも",
      "quantity": 2,
      "unit": "個",
      "displayOrder": 1
    }
  ],
  "steps": [
    {
      "stepNumber": 1,
      "instruction": "野菜を一口大に切ります。"
    }
  ]
}
```

<a id="12-dashboard"></a>
## 12. ダッシュボードAPI

### 12.1 ダッシュボード取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/dashboard` |
| 認証 | 必要 |

`recentDisposals` の `ingredientName` と `unit` は、廃棄ログ登録時点のスナップショットを返す。

`consumptionRate` と `disposalRate` は今月の消費ログ件数、廃棄ログ件数から計算する。`total = monthlyConsumedCount + monthlyDisposedCount` とし、`total = 0` の場合はどちらも0を返す。`total > 0` の場合、`consumptionRate = floor(monthlyConsumedCount * 100 / total)`、`disposalRate = 100 - consumptionRate` とする。

レスポンス:

```json
{
  "weeklySavedCount": 5,
  "monthlyConsumedCount": 12,
  "monthlyDisposedCount": 2,
  "consumptionRate": 85,
  "disposalRate": 15,
  "expiredCount": 1,
  "warningCount": 3,
  "recentDisposals": [
    {
      "id": 1,
      "ingredientName": "牛乳",
      "quantity": 1,
      "unit": "本",
      "date": "2026-06-01",
      "reason": "期限切れ"
    }
  ]
}
```

<a id="13-extension-list"></a>
## 13. 拡張API一覧

| フェーズ | API | 用途 |
|---|---|---|
| Phase 2 | `POST /api/files/images` | 画像アップロード |
| Phase 2 | `GET /api/ingredient-templates` | 食材テンプレート一覧 |
| Phase 2 | `POST /api/ingredient-templates` | 食材テンプレート登録 |
| Phase 2 | `POST /api/ingredient-templates/{id}/create-ingredient` | テンプレートから食材追加 |
| Phase 3 | `POST /api/recipes` | レシピ登録 |
| Phase 3 | `PUT /api/recipes/{id}` | レシピ更新 |
| Phase 3 | `DELETE /api/recipes/{id}` | レシピ削除 |
| Phase 3 | `POST /api/recipes/{id}/add-to-shopping-list` | レシピ材料を買い物リストへ追加 |
| Phase 4 | `GET /api/users/me/settings` | 設定取得 |
| Phase 4 | `PUT /api/users/me/settings` | 設定更新 |
| Phase 5 | `GET /api/dashboard/monthly-stats` | 月別統計 |
| Phase 5 | `GET /api/dashboard/disposal-ranking` | 廃棄ランキング |
| Phase 5 | `GET /api/recipes/suggestions` | レシピ提案 |

<a id="14-extension-steps"></a>
## 14. 拡張手順

### Phase 2: 画像・食材テンプレート

1. DBに `uploaded_files` と `ingredient_templates` を追加する。
2. バックエンドに File API と Template API を追加する。
3. フロントエンドの食材フォームに画像選択とテンプレート領域を追加する。
4. 入力チェックに画像形式・サイズチェックを追加する。
5. APIテスト、画面テスト、回帰テストを行う。

### Phase 3: レシピ管理

1. `recipes` 系テーブルに登録・編集に必要な項目を追加する。
2. レシピ登録・更新・削除APIを追加する。
3. レシピ登録・編集画面を追加する。
4. レシピ材料から買い物リストへ追加するAPIを追加する。
5. レシピ閲覧、食材、買い物リストへの影響を回帰確認する。

### Phase 4: ユーザー設定

1. `user_settings` テーブルを追加する。
2. 設定取得・更新APIを追加する。
3. 設定画面を追加する。
4. 期限警告日数、在庫少判定値を既存APIの計算に反映する。
5. ダッシュボードと食材一覧の表示を回帰確認する。

### Phase 5: 分析・提案

1. 月別統計、廃棄ランキング用のSQLを追加する。
2. ダッシュボード拡張APIを追加する。
3. レシピ提案APIを追加する。
4. フロントエンドにグラフ、ランキング、提案表示を追加する。
5. 集計値のテストデータを用意して検証する。

<a id="15-typescript"></a>
## 15. TypeScript型方針

APIレスポンス、リクエスト、クエリはTypeScript型を定義する。MVPで使用する型は以下の単位で分ける。

| ファイル | 型 |
|---|---|
| `types/auth.ts` | `User`, `LoginRequest`, `RegisterRequest`, `AuthResponse` |
| `types/master.ts` | `Category`, `StorageLocation` |
| `types/ingredient.ts` | `Ingredient`, `IngredientRequest`, `IngredientSearchParams`, `ConsumeRequest`, `ConsumeResponse`, `DisposeRequest`, `DisposeResponse` |
| `types/shoppingList.ts` | `ShoppingListItem`, `ShoppingListItemRequest`, `ShoppingListPurchasedRequest` |
| `types/recipe.ts` | `Recipe`, `RecipeDetail` |
| `types/dashboard.ts` | `DashboardSummary`, `RecentDisposal` |
| `types/common.ts` | `MessageResponse`, `ApiErrorResponse`, `FieldError` |
