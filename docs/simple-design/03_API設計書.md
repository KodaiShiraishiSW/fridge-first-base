# 冷蔵庫食材レスキューアプリ API設計書 簡易版

## 目次

- [1. API方針](#1-policy)
- [2. 共通仕様](#2-common)
- [3. 認証API](#3-auth)
- [4. マスタAPI](#4-master)
- [5. 食材API](#5-ingredients)
- [6. 消費・廃棄API](#6-logs)
- [7. 買い物リストAPI](#7-shopping)
- [8. レシピAPI](#8-recipes)
- [9. ダッシュボードAPI](#9-dashboard)
- [10. MVP API一覧](#10-list)
- [11. 後続API](#11-later)

<a id="1-policy"></a>
## 1. API方針

APIはREST形式で設計し、JSONで通信する。

| 項目 | 内容 |
|---|---|
| ベースURL | `/api` |
| 認証方式 | JWT Bearer Token |
| 日付形式 | `yyyy-MM-dd` |
| 日時形式 | ISO 8601文字列 |
| ID型 | number |
| 命名 | JSONはcamelCase、DBはsnake_case |

<a id="2-common"></a>
## 2. 共通仕様

### 認証ヘッダー

```text
Authorization: Bearer {accessToken}
```

### 共通成功レスポンス

削除やログアウトなど、返すデータがない処理は以下を返す。

```json
{
  "message": "処理が完了しました"
}
```

### 共通エラーレスポンス

詳細は [08_エラー設計書.md](./08_エラー設計書.md) に定義する。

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

<a id="3-auth"></a>
## 3. 認証API

### 3.1 ユーザー登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/auth/register` |
| 認証 | 不要 |
| 優先度 | A |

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

### 3.2 ログイン

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/auth/login` |
| 認証 | 不要 |
| 優先度 | A |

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

### 3.3 ログアウト

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/auth/logout` |
| 認証 | 必要 |
| 優先度 | A |

MVPではサーバー側でトークンをブラックリスト管理しない。フロントエンドでJWTを削除する。

レスポンス:

```json
{
  "message": "ログアウトしました"
}
```

### 3.4 ログイン中ユーザー取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/auth/me` |
| 認証 | 必要 |
| 優先度 | A |

レスポンス:

```json
{
  "id": 1,
  "name": "Alex Kitchen",
  "email": "alex@example.com"
}
```

<a id="4-master"></a>
## 4. マスタAPI

カテゴリと保存場所はMVPでは読み取り専用とする。

### 4.1 カテゴリ一覧

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/categories` |
| 認証 | 必要 |
| 優先度 | A |

レスポンス:

```json
[
  { "id": 1, "name": "野菜" },
  { "id": 2, "name": "乳製品・卵" }
]
```

### 4.2 保存場所一覧

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/storage-locations` |
| 認証 | 必要 |
| 優先度 | A |

レスポンス:

```json
[
  { "id": 1, "name": "冷蔵庫" },
  { "id": 2, "name": "冷凍庫" },
  { "id": 3, "name": "常温" }
]
```

<a id="5-ingredients"></a>
## 5. 食材API

### 5.1 食材型

```ts
export type Ingredient = {
  id: number;
  name: string;
  categoryId: number;
  categoryName: string;
  storageLocationId: number;
  storageLocationName: string;
  quantity: number;
  unit: string;
  expirationDate: string;
  expirationStatus: "expired" | "warning" | "normal";
  daysUntilExpiration: number;
  imageUrl?: string;
  memo?: string;
  createdAt: string;
  updatedAt: string;
};
```

期限状態は以下の条件で返す。

| 値 | 条件 |
|---|---|
| expired | 賞味期限が今日より前 |
| warning | 賞味期限が今日以降3日以内 |
| normal | 賞味期限が4日以上先 |

### 5.2 食材一覧取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/ingredients` |
| 認証 | 必要 |
| 優先度 | A |

クエリ:

| パラメータ | 必須 | 内容 |
|---|---|---|
| keyword | 任意 | 食材名検索 |
| categoryId | 任意 | カテゴリ絞り込み |
| storageLocationId | 任意 | 保存場所絞り込み |
| sort | 任意 | `expirationDate`, `createdAt`, `name` |
| order | 任意 | `asc`, `desc` |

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
    "memo": "開封済み",
    "createdAt": "2026-06-01T10:00:00",
    "updatedAt": "2026-06-01T10:00:00"
  }
]
```

### 5.3 食材詳細取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/ingredients/{id}` |
| 認証 | 必要 |
| 優先度 | A |

レスポンスは `Ingredient`。

### 5.4 食材登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/ingredients` |
| 認証 | 必要 |
| 優先度 | A |

リクエスト:

```json
{
  "name": "牛乳",
  "categoryId": 2,
  "storageLocationId": 1,
  "quantity": 1,
  "unit": "本",
  "expirationDate": "2026-06-05",
  "imageUrl": "/sample/milk.jpg",
  "memo": "開封済み"
}
```

レスポンスは `Ingredient`。

### 5.5 食材更新

| 項目 | 内容 |
|---|---|
| メソッド | PUT |
| URL | `/api/ingredients/{id}` |
| 認証 | 必要 |
| 優先度 | A |

リクエストは食材登録と同じ。レスポンスは `Ingredient`。

### 5.6 食材削除

| 項目 | 内容 |
|---|---|
| メソッド | DELETE |
| URL | `/api/ingredients/{id}` |
| 認証 | 必要 |
| 優先度 | A |

このAPIは物理削除ではなく論理削除を行う。対象食材は一覧・詳細取得の対象外になるが、消費・廃棄履歴は保持する。

レスポンス:

```json
{
  "message": "食材を削除しました"
}
```

### 5.7 食材アラート取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/ingredients/alerts` |
| 認証 | 必要 |
| 優先度 | B |

レスポンス:

```json
{
  "expiredCount": 1,
  "warningCount": 3,
  "outOfStockCount": 2,
  "runningLowCount": 4
}
```

<a id="6-logs"></a>
## 6. 消費・廃棄API

### 6.1 消費登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/ingredients/{id}/consume` |
| 認証 | 必要 |
| 優先度 | A |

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
  "quantity": 1,
  "date": "2026-06-01",
  "remainingQuantity": 0,
  "memo": "朝食で使用"
}
```

### 6.2 廃棄登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/ingredients/{id}/dispose` |
| 認証 | 必要 |
| 優先度 | A |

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
  "quantity": 1,
  "date": "2026-06-01",
  "reason": "期限切れ",
  "remainingQuantity": 0,
  "memo": "においが気になった"
}
```

<a id="7-shopping"></a>
## 7. 買い物リストAPI

### 7.1 買い物リスト一覧

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/shopping-list-items` |
| 認証 | 必要 |
| 優先度 | A |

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

### 7.2 買い物リスト追加

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/shopping-list-items` |
| 認証 | 必要 |
| 優先度 | A |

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

### 7.3 購入済み状態更新

| 項目 | 内容 |
|---|---|
| メソッド | PATCH |
| URL | `/api/shopping-list-items/{id}/purchased` |
| 認証 | 必要 |
| 優先度 | A |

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

### 7.4 買い物リスト削除

| 項目 | 内容 |
|---|---|
| メソッド | DELETE |
| URL | `/api/shopping-list-items/{id}` |
| 認証 | 必要 |
| 優先度 | A |

レスポンス:

```json
{
  "message": "買い物リスト項目を削除しました"
}
```

### 7.5 購入済み一括削除

| 項目 | 内容 |
|---|---|
| メソッド | DELETE |
| URL | `/api/shopping-list-items/purchased` |
| 認証 | 必要 |
| 優先度 | A |

レスポンス:

```json
{
  "message": "購入済み項目を削除しました"
}
```

<a id="8-recipes"></a>
## 8. レシピAPI

MVPではレシピは閲覧のみとし、一覧・詳細は優先度Aで実装する。

### 8.1 レシピ一覧

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/recipes` |
| 認証 | 必要 |
| 優先度 | A |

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

### 8.2 レシピ詳細

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/recipes/{id}` |
| 認証 | 必要 |
| 優先度 | A |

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

<a id="9-dashboard"></a>
## 9. ダッシュボードAPI

### 9.1 ダッシュボード取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/dashboard` |
| 認証 | 必要 |
| 優先度 | A |

レスポンス:

レスポンス項目:

| 項目 | 内容 |
|---|---|
| weeklySavedCount | 今週の消費ログ件数 |
| monthlyConsumedQuantity | 今月の消費数量合計 |
| monthlyDisposedQuantity | 今月の廃棄数量合計 |
| consumptionRate | monthlyConsumedQuantity / (monthlyConsumedQuantity + monthlyDisposedQuantity) をパーセント化した整数 |
| disposalRate | monthlyDisposedQuantity / (monthlyConsumedQuantity + monthlyDisposedQuantity) をパーセント化した整数 |
| expiredCount | 賞味期限が今日より前の食材件数 |
| warningCount | 賞味期限が今日以降3日以内の食材件数 |
| recentDisposals | 直近5件の廃棄ログ |

消費数量と廃棄数量がどちらも0の場合、`consumptionRate` と `disposalRate` は0を返す。

```json
{
  "weeklySavedCount": 5,
  "monthlyConsumedQuantity": 12,
  "monthlyDisposedQuantity": 2,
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

<a id="10-list"></a>
## 10. MVP API一覧

| No | API | 優先度 |
|---:|---|---|
| 1 | `POST /api/auth/register` | A |
| 2 | `POST /api/auth/login` | A |
| 3 | `POST /api/auth/logout` | A |
| 4 | `GET /api/auth/me` | A |
| 5 | `GET /api/categories` | A |
| 6 | `GET /api/storage-locations` | A |
| 7 | `GET /api/ingredients` | A |
| 8 | `GET /api/ingredients/{id}` | A |
| 9 | `POST /api/ingredients` | A |
| 10 | `PUT /api/ingredients/{id}` | A |
| 11 | `DELETE /api/ingredients/{id}` | A |
| 12 | `POST /api/ingredients/{id}/consume` | A |
| 13 | `POST /api/ingredients/{id}/dispose` | A |
| 14 | `GET /api/shopping-list-items` | A |
| 15 | `POST /api/shopping-list-items` | A |
| 16 | `PATCH /api/shopping-list-items/{id}/purchased` | A |
| 17 | `DELETE /api/shopping-list-items/{id}` | A |
| 18 | `DELETE /api/shopping-list-items/purchased` | A |
| 19 | `GET /api/dashboard` | A |
| 20 | `GET /api/recipes` | A |
| 21 | `GET /api/recipes/{id}` | A |

<a id="11-later"></a>
## 11. 後続API

| API | 用途 |
|---|---|
| `POST /api/files/images` | 画像アップロード |
| `GET /api/ingredient-templates` | 食材テンプレート |
| `POST /api/recipes` | レシピ登録 |
| `PUT /api/recipes/{id}` | レシピ更新 |
| `DELETE /api/recipes/{id}` | レシピ削除 |
| `GET /api/users/me/settings` | 設定取得 |
| `PUT /api/users/me/settings` | 設定更新 |
| `GET /api/dashboard/monthly-stats` | 月別統計 |
| `GET /api/dashboard/disposal-ranking` | 廃棄ランキング |
