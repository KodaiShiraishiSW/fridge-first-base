# 冷蔵庫食材レスキューアプリ API設計書 TypeScript版

## 目次

- [1. API設計概要](#1-api設計概要)
  - [1.1 前提](#11-前提)
  - [1.2 TypeScript対応方針](#12-typescript対応方針)
  - [1.3 API設計方針](#13-api設計方針)
  - [1.4 認証方針](#14-認証方針)
  - [1.5 共通URL設計](#15-共通url設計)
  - [1.6 共通レスポンス方針](#16-共通レスポンス方針)
- [2. TypeScript型定義方針](#2-typescript型定義方針)
  - [2.1 型定義ファイル構成](#21-型定義ファイル構成)
  - [2.2 共通型](#22-共通型)
  - [2.3 API関数の戻り値方針](#23-api関数の戻り値方針)
- [3. API一覧](#3-api一覧)
  - [3.1 認証API](#31-認証api)
  - [3.2 ユーザーAPI](#32-ユーザーapi)
  - [3.3 画像アップロードAPI](#33-画像アップロードapi)
  - [3.4 食材API](#34-食材api)
  - [3.5 カテゴリAPI](#35-カテゴリapi)
  - [3.6 保存場所API](#36-保存場所api)
  - [3.7 消費API](#37-消費api)
  - [3.8 廃棄API](#38-廃棄api)
  - [3.9 食材テンプレートAPI](#39-食材テンプレートapi)
  - [3.10 レシピAPI](#310-レシピapi)
  - [3.11 買い物リストAPI](#311-買い物リストapi)
  - [3.12 ダッシュボードAPI](#312-ダッシュボードapi)
- [4. 優先度Aで最初に作成するAPI](#4-優先度aで最初に作成するapi)
- [5. API詳細設計：認証API](#5-api詳細設計認証api)
- [6. API詳細設計：ユーザーAPI](#6-api詳細設計ユーザーapi)
- [7. API詳細設計：画像アップロードAPI](#7-api詳細設計画像アップロードapi)
- [8. API詳細設計：食材API](#8-api詳細設計食材api)
- [9. API詳細設計：カテゴリAPI](#9-api詳細設計カテゴリapi)
- [10. API詳細設計：保存場所API](#10-api詳細設計保存場所api)
- [11. API詳細設計：消費API](#11-api詳細設計消費api)
- [12. API詳細設計：廃棄API](#12-api詳細設計廃棄api)
- [13. API詳細設計：食材テンプレートAPI](#13-api詳細設計食材テンプレートapi)
- [14. API詳細設計：レシピAPI](#14-api詳細設計レシピapi)
- [15. API詳細設計：買い物リストAPI](#15-api詳細設計買い物リストapi)
- [16. API詳細設計：ダッシュボードAPI](#16-api詳細設計ダッシュボードapi)
- [17. エラーレスポンス方針](#17-エラーレスポンス方針)
- [18. APIクライアント設計](#18-apiクライアント設計)
- [19. TypeScript実装時の注意](#19-typescript実装時の注意)
- [20. Controller構成案](#20-controller構成案)
- [21. 実装順序](#21-実装順序)
- [22. 設計上の補足](#22-設計上の補足)

---

# 1. API設計概要

## 1.1 前提

本書は、冷蔵庫食材レスキューアプリのAPI設計を定義するものである。

本アプリは、冷蔵庫内の食材を登録し、賞味期限・在庫数・カテゴリ・保存場所を管理する。  
また、食材の消費・廃棄をログとして記録し、食品ロス削減状況をダッシュボードで可視化する。

現在の画面設計に存在する機能は、原則としてすべてAPIで実現する。

フロントエンドはReact + TypeScriptで実装するため、APIごとに以下を明確にする。

- リクエスト型
- レスポンス型
- クエリパラメータ型
- API関数名
- 認証要否
- HTTPメソッド
- URL
- 優先度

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
| フロントエンド | React + TypeScript |
| バックエンド | Spring Boot |
| バックエンド言語 | Java |
| DB | PostgreSQL |
| DBアクセス | JdbcTemplate |
| API形式 | REST API |
| データ形式 | JSON |
| 認証方式 | JWT認証 |
| 画像アップロード方式 | multipart/form-data |
| ユーザー管理 | 実装対象 |

---

## 1.2 TypeScript対応方針

TypeScript版では、API設計書の各リクエスト・レスポンスをTypeScriptの型として定義する。

これにより、フロントエンド実装時に以下を防ぐ。

- APIレスポンス項目名の打ち間違い
- 必須項目の送信漏れ
- 数値と文字列の型不一致
- 任意項目の扱いミス
- エラーレスポンス形式の不一致
- 画面側stateとAPIリクエストの変換ミス

## 1.3 API設計方針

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

TypeScript側では、API呼び出しを `api/` 配下の `.ts` ファイルに分割して管理する。

---

## 1.4 認証方針

本アプリでは、ログイン後にJWTを発行し、以降のAPIアクセスではリクエストヘッダーにJWTを付与する。

### 認証ヘッダー

    Authorization: Bearer {accessToken}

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

TypeScript側では、`apiClient.ts` でlocalStorageから `accessToken` を取得し、共通でAuthorizationヘッダーに設定する。

---

## 1.5 共通URL設計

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

## 1.6 共通レスポンス方針

### 1.6.1 一覧取得レスポンス

一覧取得APIは、原則として配列で返す。

レスポンス例：

    [
      {
        "id": 1,
        "name": "牛乳"
      }
    ]

TypeScript型例：

    export type SimpleItem = {
      id: number;
      name: string;
    };

API関数戻り値例：

    Promise<SimpleItem[]>

---

### 1.6.2 詳細取得レスポンス

詳細取得APIは、1件のオブジェクトで返す。

レスポンス例：

    {
      "id": 1,
      "name": "牛乳"
    }

API関数戻り値例：

    Promise<Ingredient>

---

### 1.6.3 登録・更新レスポンス

登録・更新APIは、登録・更新後のデータを返す。

レスポンス例：

    {
      "id": 1,
      "name": "牛乳"
    }

API関数戻り値例：

    Promise<Ingredient>

---

### 1.6.4 削除レスポンス

削除APIは、メッセージを返す。

レスポンス例：

    {
      "message": "削除しました。"
    }

TypeScript型：

    export type MessageResponse = {
      message: string;
    };

API関数戻り値例：

    Promise<MessageResponse>

---

### 1.6.5 認証レスポンス

ログイン成功時は、アクセストークンとログインユーザー情報を返す。

レスポンス例：

    {
      "accessToken": "xxxxx.yyyyy.zzzzz",
      "tokenType": "Bearer",
      "user": {
        "id": 1,
        "name": "田中太郎",
        "email": "taro@example.com"
      }
    }

TypeScript型：

    export type AuthResponse = {
      accessToken: string;
      tokenType: "Bearer";
      user: User;
    };

---

# 2. TypeScript型定義方針

## 2.1 型定義ファイル構成

TypeScript型定義は `src/types/` 配下に機能別で配置する。

    src/
    ├── types/
    │   ├── common.ts
    │   ├── auth.ts
    │   ├── user.ts
    │   ├── file.ts
    │   ├── ingredient.ts
    │   ├── category.ts
    │   ├── storageLocation.ts
    │   ├── consumption.ts
    │   ├── disposal.ts
    │   ├── ingredientTemplate.ts
    │   ├── recipe.ts
    │   ├── shoppingList.ts
    │   └── dashboard.ts

---

## 2.2 共通型

    export type ID = number;

    export type MessageResponse = {
      message: string;
    };

    export type ApiErrorResponse = {
      status: number;
      error: string;
      message: string;
      path: string;
    };

    export type FieldError = {
      field: string;
      message: string;
    };

    export type ValidationErrorResponse = ApiErrorResponse & {
      errors: FieldError[];
    };

    export type SelectOption = {
      label: string;
      value: string | number;
    };

    export type SortOrder = "asc" | "desc";

---

## 2.3 API関数の戻り値方針

API関数は、原則としてレスポンスbodyの型を `Promise<T>` として返す。

例：

    export const getIngredients = async (
      params?: IngredientSearchParams
    ): Promise<Ingredient[]> => {
      const response = await apiClient.get<Ingredient[]>("/ingredients", { params });
      return response.data;
    };

    export const createIngredient = async (
      request: IngredientRequest
    ): Promise<Ingredient> => {
      const response = await apiClient.post<Ingredient>("/ingredients", request);
      return response.data;
    };

---

# 3. API一覧

## 3.1 認証API

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | ユーザー登録 | POST | `/api/auth/register` | 不要 | A | `register` | `RegisterRequest` | `RegisterResponse` |
| 2 | ログイン | POST | `/api/auth/login` | 不要 | A | `login` | `LoginRequest` | `AuthResponse` |
| 3 | ログアウト | POST | `/api/auth/logout` | 必要 | A | `logout` | - | `MessageResponse` |
| 4 | ログイン中ユーザー取得 | GET | `/api/auth/me` | 必要 | A | `getCurrentUser` | - | `User` |

---

## 3.2 ユーザーAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | ユーザー情報取得 | GET | `/api/users/me` | 必要 | A | `getMyUser` | - | `User` |
| 2 | ユーザー情報更新 | PUT | `/api/users/me` | 必要 | B | `updateMyUser` | `UserUpdateRequest` | `User` |
| 3 | パスワード変更 | PUT | `/api/users/me/password` | 必要 | B | `changePassword` | `PasswordChangeRequest` | `MessageResponse` |
| 4 | ユーザー設定取得 | GET | `/api/users/me/settings` | 必要 | A | `getMySettings` | - | `UserSetting` |
| 5 | ユーザー設定更新 | PUT | `/api/users/me/settings` | 必要 | B | `updateMySettings` | `UserSettingRequest` | `UserSetting` |

---

## 3.3 画像アップロードAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | 画像アップロード | POST | `/api/files/images` | 必要 | A | `uploadImage` | `FormData` | `FileResponse` |
| 2 | 画像取得 | GET | `/api/files/images/{fileName}` | 必要 | B | `getImageUrl` | `string` | `string` |
| 3 | 画像削除 | DELETE | `/api/files/images/{fileName}` | 必要 | C | `deleteImage` | - | `MessageResponse` |

---

## 3.4 食材API

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | 食材一覧取得 | GET | `/api/ingredients` | 必要 | A | `getIngredients` | `IngredientSearchParams` | `Ingredient[]` |
| 2 | 食材詳細取得 | GET | `/api/ingredients/{id}` | 必要 | A | `getIngredient` | `number` | `Ingredient` |
| 3 | 食材登録 | POST | `/api/ingredients` | 必要 | A | `createIngredient` | `IngredientRequest` | `Ingredient` |
| 4 | 食材更新 | PUT | `/api/ingredients/{id}` | 必要 | A | `updateIngredient` | `IngredientRequest` | `Ingredient` |
| 5 | 食材削除 | DELETE | `/api/ingredients/{id}` | 必要 | A | `deleteIngredient` | - | `MessageResponse` |
| 6 | 最近登録した食材取得 | GET | `/api/ingredients/recent` | 必要 | A | `getRecentIngredients` | `RecentIngredientParams` | `Ingredient[]` |
| 7 | 期限間近食材取得 | GET | `/api/ingredients/expiring-soon` | 必要 | A | `getExpiringSoonIngredients` | - | `Ingredient[]` |
| 8 | 在庫切れ食材取得 | GET | `/api/ingredients/out-of-stock` | 必要 | A | `getOutOfStockIngredients` | - | `Ingredient[]` |
| 9 | 残り少ない食材取得 | GET | `/api/ingredients/running-low` | 必要 | B | `getRunningLowIngredients` | - | `Ingredient[]` |

---

## 3.5 カテゴリAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | カテゴリ一覧取得 | GET | `/api/categories` | 必要 | A | `getCategories` | - | `Category[]` |
| 2 | カテゴリ登録 | POST | `/api/categories` | 必要 | B | `createCategory` | `CategoryRequest` | `Category` |
| 3 | カテゴリ更新 | PUT | `/api/categories/{id}` | 必要 | B | `updateCategory` | `CategoryRequest` | `Category` |
| 4 | カテゴリ削除 | DELETE | `/api/categories/{id}` | 必要 | B | `deleteCategory` | - | `MessageResponse` |

---

## 3.6 保存場所API

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | 保存場所一覧取得 | GET | `/api/storage-locations` | 必要 | A | `getStorageLocations` | - | `StorageLocation[]` |
| 2 | 保存場所登録 | POST | `/api/storage-locations` | 必要 | B | `createStorageLocation` | `StorageLocationRequest` | `StorageLocation` |
| 3 | 保存場所更新 | PUT | `/api/storage-locations/{id}` | 必要 | B | `updateStorageLocation` | `StorageLocationRequest` | `StorageLocation` |
| 4 | 保存場所削除 | DELETE | `/api/storage-locations/{id}` | 必要 | B | `deleteStorageLocation` | - | `MessageResponse` |

---

## 3.7 消費API

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | 消費登録 | POST | `/api/ingredients/{id}/consume` | 必要 | A | `consumeIngredient` | `ConsumeIngredientRequest` | `ConsumptionLog` |
| 2 | 消費履歴一覧取得 | GET | `/api/consumption-logs` | 必要 | B | `getConsumptionLogs` | `LogSearchParams` | `ConsumptionLog[]` |
| 3 | 食材別消費履歴取得 | GET | `/api/ingredients/{id}/consumption-logs` | 必要 | B | `getIngredientConsumptionLogs` | `number` | `ConsumptionLog[]` |

---

## 3.8 廃棄API

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | 廃棄登録 | POST | `/api/ingredients/{id}/dispose` | 必要 | A | `disposeIngredient` | `DisposeIngredientRequest` | `DisposalLog` |
| 2 | 廃棄履歴一覧取得 | GET | `/api/disposal-logs` | 必要 | A | `getDisposalLogs` | `LogSearchParams` | `DisposalLog[]` |
| 3 | 食材別廃棄履歴取得 | GET | `/api/ingredients/{id}/disposal-logs` | 必要 | B | `getIngredientDisposalLogs` | `number` | `DisposalLog[]` |

---

## 3.9 食材テンプレートAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | テンプレート一覧取得 | GET | `/api/ingredient-templates` | 必要 | A | `getIngredientTemplates` | - | `IngredientTemplate[]` |
| 2 | テンプレート詳細取得 | GET | `/api/ingredient-templates/{id}` | 必要 | B | `getIngredientTemplate` | `number` | `IngredientTemplate` |
| 3 | テンプレート登録 | POST | `/api/ingredient-templates` | 必要 | A | `createIngredientTemplate` | `IngredientTemplateRequest` | `IngredientTemplate` |
| 4 | テンプレート更新 | PUT | `/api/ingredient-templates/{id}` | 必要 | B | `updateIngredientTemplate` | `IngredientTemplateRequest` | `IngredientTemplate` |
| 5 | テンプレート削除 | DELETE | `/api/ingredient-templates/{id}` | 必要 | B | `deleteIngredientTemplate` | - | `MessageResponse` |
| 6 | テンプレートから食材追加 | POST | `/api/ingredient-templates/{id}/create-ingredient` | 必要 | A | `createIngredientFromTemplate` | `CreateIngredientFromTemplateRequest` | `Ingredient` |

---

## 3.10 レシピAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | レシピ一覧取得 | GET | `/api/recipes` | 必要 | A | `getRecipes` | `RecipeSearchParams` | `Recipe[]` |
| 2 | レシピ詳細取得 | GET | `/api/recipes/{id}` | 必要 | A | `getRecipe` | `number` | `RecipeDetail` |
| 3 | レシピ登録 | POST | `/api/recipes` | 必要 | A | `createRecipe` | `RecipeRequest` | `RecipeDetail` |
| 4 | レシピ更新 | PUT | `/api/recipes/{id}` | 必要 | B | `updateRecipe` | `RecipeRequest` | `RecipeDetail` |
| 5 | レシピ削除 | DELETE | `/api/recipes/{id}` | 必要 | B | `deleteRecipe` | - | `MessageResponse` |
| 6 | 下書きレシピ一覧取得 | GET | `/api/recipes/drafts` | 必要 | B | `getDraftRecipes` | - | `Recipe[]` |
| 7 | レシピから買い物リスト追加 | POST | `/api/recipes/{id}/add-to-shopping-list` | 必要 | A | `addRecipeIngredientsToShoppingList` | `AddRecipeToShoppingListRequest` | `AddRecipeToShoppingListResponse` |
| 8 | 登録食材からレシピ提案 | GET | `/api/recipes/suggestions` | 必要 | C | `getRecipeSuggestions` | - | `Recipe[]` |
| 9 | 期限間近食材優先レシピ提案 | GET | `/api/recipes/suggestions/expiring-soon` | 必要 | C | `getExpiringSoonRecipeSuggestions` | - | `Recipe[]` |

---

## 3.11 買い物リストAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | 買い物リスト一覧取得 | GET | `/api/shopping-list-items` | 必要 | A | `getShoppingListItems` | `ShoppingListSearchParams` | `ShoppingListItem[]` |
| 2 | 買い物リスト追加 | POST | `/api/shopping-list-items` | 必要 | A | `createShoppingListItem` | `ShoppingListItemRequest` | `ShoppingListItem` |
| 3 | 買い物リスト更新 | PUT | `/api/shopping-list-items/{id}` | 必要 | B | `updateShoppingListItem` | `ShoppingListItemRequest` | `ShoppingListItem` |
| 4 | 買い物リスト削除 | DELETE | `/api/shopping-list-items/{id}` | 必要 | A | `deleteShoppingListItem` | - | `MessageResponse` |
| 5 | 購入済み状態更新 | PATCH | `/api/shopping-list-items/{id}/purchased` | 必要 | A | `updateShoppingListItemPurchased` | `PurchasedUpdateRequest` | `ShoppingListItem` |
| 6 | 購入済み項目を削除 | DELETE | `/api/shopping-list-items/purchased` | 必要 | B | `deletePurchasedShoppingListItems` | - | `MessageResponse` |

---

## 3.12 ダッシュボードAPI

| No | 機能 | メソッド | URL | 認証 | 優先度 | API関数 | リクエスト型 | レスポンス型 |
|---:|---|---|---|---|---|---|---|---|
| 1 | 集計情報取得 | GET | `/api/dashboard/summary` | 必要 | A | `getDashboardSummary` | - | `DashboardSummary` |
| 2 | 最近の廃棄履歴取得 | GET | `/api/dashboard/recent-disposals` | 必要 | A | `getRecentDisposals` | - | `RecentDisposal[]` |
| 3 | 月別消費・廃棄グラフ用データ取得 | GET | `/api/dashboard/monthly-stats` | 必要 | B | `getMonthlyStats` | - | `MonthlyStats[]` |
| 4 | よく廃棄される食材ランキング取得 | GET | `/api/dashboard/disposal-ranking` | 必要 | C | `getDisposalRanking` | - | `DisposalRankingItem[]` |

---

# 4. 優先度Aで最初に作成するAPI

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

---

# 5. API詳細設計：認証API

## 5.1 認証関連TypeScript型

    export type User = {
      id: number;
      name: string;
      email: string;
      profileImageUrl?: string;
      createdAt?: string;
      updatedAt?: string;
    };

    export type RegisterRequest = {
      name: string;
      email: string;
      password: string;
    };

    export type RegisterResponse = {
      id: number;
      name: string;
      email: string;
      message: string;
    };

    export type LoginRequest = {
      email: string;
      password: string;
    };

    export type AuthResponse = {
      accessToken: string;
      tokenType: "Bearer";
      user: User;
    };

---

## 5.2 ユーザー登録

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ユーザー登録 |
| メソッド | POST |
| URL | `/api/auth/register` |
| 認証 | 不要 |
| 優先度 | A |
| 使用テーブル | users, user_settings |
| API関数 | `register` |
| リクエスト型 | `RegisterRequest` |
| レスポンス型 | `RegisterResponse` |

### リクエスト例

    {
      "name": "田中太郎",
      "email": "taro@example.com",
      "password": "password123"
    }

### レスポンス例

    {
      "id": 1,
      "name": "田中太郎",
      "email": "taro@example.com",
      "message": "ユーザー登録が完了しました。"
    }

### API関数例

    export const register = async (
      request: RegisterRequest
    ): Promise<RegisterResponse> => {
      const response = await apiClient.post<RegisterResponse>("/auth/register", request);
      return response.data;
    };

### 処理概要

1. メールアドレスの重複を確認する。
2. パスワードをハッシュ化する。
3. `users` に登録する。
4. `user_settings` に初期設定を登録する。
5. 登録結果を返却する。

---

## 5.3 ログイン

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ログイン |
| メソッド | POST |
| URL | `/api/auth/login` |
| 認証 | 不要 |
| 優先度 | A |
| 使用テーブル | users |
| API関数 | `login` |
| リクエスト型 | `LoginRequest` |
| レスポンス型 | `AuthResponse` |

### リクエスト例

    {
      "email": "taro@example.com",
      "password": "password123"
    }

### レスポンス例

    {
      "accessToken": "xxxxx.yyyyy.zzzzz",
      "tokenType": "Bearer",
      "user": {
        "id": 1,
        "name": "田中太郎",
        "email": "taro@example.com"
      }
    }

### API関数例

    export const login = async (
      request: LoginRequest
    ): Promise<AuthResponse> => {
      const response = await apiClient.post<AuthResponse>("/auth/login", request);
      return response.data;
    };

### 処理概要

1. メールアドレスからユーザーを検索する。
2. パスワードを照合する。
3. 認証成功時にJWTを発行する。
4. JWTとユーザー情報を返却する。

---

## 5.4 ログアウト

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ログアウト |
| メソッド | POST |
| URL | `/api/auth/logout` |
| 認証 | 必要 |
| 優先度 | A |
| 使用テーブル | なし、または token_blacklist |
| API関数 | `logout` |
| リクエスト型 | なし |
| レスポンス型 | `MessageResponse` |

### レスポンス例

    {
      "message": "ログアウトしました。"
    }

### API関数例

    export const logout = async (): Promise<MessageResponse> => {
      const response = await apiClient.post<MessageResponse>("/auth/logout");
      return response.data;
    };

### 処理概要

1. AuthorizationヘッダーからJWTを取得する。
2. 必要に応じて `token_blacklist` に登録する。
3. ログアウト完了メッセージを返却する。
4. React側ではlocalStorageからJWTを削除する。

---

## 5.5 ログイン中ユーザー取得

### 基本情報

| 項目 | 内容 |
|---|---|
| 機能 | ログイン中ユーザー取得 |
| メソッド | GET |
| URL | `/api/auth/me` |
| 認証 | 必要 |
| 優先度 | A |
| 使用テーブル | users |
| API関数 | `getCurrentUser` |
| リクエスト型 | なし |
| レスポンス型 | `User` |

### レスポンス例

    {
      "id": 1,
      "name": "田中太郎",
      "email": "taro@example.com",
      "profileImageUrl": "/images/users/user-1.png"
    }

### API関数例

    export const getCurrentUser = async (): Promise<User> => {
      const response = await apiClient.get<User>("/auth/me");
      return response.data;
    };

---

# 6. API詳細設計：ユーザーAPI

## 6.1 ユーザー関連TypeScript型

    export type Theme = "light" | "dark";

    export type UserUpdateRequest = {
      name: string;
      profileImageUrl?: string;
    };

    export type PasswordChangeRequest = {
      currentPassword: string;
      newPassword: string;
    };

    export type UserSetting = {
      theme: Theme;
      expirationWarningDays: number;
      lowStockThreshold: number;
      notificationEnabled: boolean;
    };

    export type UserSettingRequest = {
      theme: Theme;
      expirationWarningDays: number;
      lowStockThreshold: number;
      notificationEnabled: boolean;
    };

---

## 6.2 ユーザー情報取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/users/me` |
| 認証 | 必要 |
| API関数 | `getMyUser` |
| レスポンス型 | `User` |

### API関数例

    export const getMyUser = async (): Promise<User> => {
      const response = await apiClient.get<User>("/users/me");
      return response.data;
    };

---

## 6.3 ユーザー情報更新

| 項目 | 内容 |
|---|---|
| メソッド | PUT |
| URL | `/api/users/me` |
| 認証 | 必要 |
| API関数 | `updateMyUser` |
| リクエスト型 | `UserUpdateRequest` |
| レスポンス型 | `User` |

### リクエスト例

    {
      "name": "田中太郎",
      "profileImageUrl": "/images/users/user-1.png"
    }

### API関数例

    export const updateMyUser = async (
      request: UserUpdateRequest
    ): Promise<User> => {
      const response = await apiClient.put<User>("/users/me", request);
      return response.data;
    };

---

## 6.4 パスワード変更

| 項目 | 内容 |
|---|---|
| メソッド | PUT |
| URL | `/api/users/me/password` |
| 認証 | 必要 |
| API関数 | `changePassword` |
| リクエスト型 | `PasswordChangeRequest` |
| レスポンス型 | `MessageResponse` |

### API関数例

    export const changePassword = async (
      request: PasswordChangeRequest
    ): Promise<MessageResponse> => {
      const response = await apiClient.put<MessageResponse>("/users/me/password", request);
      return response.data;
    };

---

## 6.5 ユーザー設定取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/users/me/settings` |
| 認証 | 必要 |
| API関数 | `getMySettings` |
| レスポンス型 | `UserSetting` |

### API関数例

    export const getMySettings = async (): Promise<UserSetting> => {
      const response = await apiClient.get<UserSetting>("/users/me/settings");
      return response.data;
    };

---

## 6.6 ユーザー設定更新

| 項目 | 内容 |
|---|---|
| メソッド | PUT |
| URL | `/api/users/me/settings` |
| 認証 | 必要 |
| API関数 | `updateMySettings` |
| リクエスト型 | `UserSettingRequest` |
| レスポンス型 | `UserSetting` |

### API関数例

    export const updateMySettings = async (
      request: UserSettingRequest
    ): Promise<UserSetting> => {
      const response = await apiClient.put<UserSetting>("/users/me/settings", request);
      return response.data;
    };

---

# 7. API詳細設計：画像アップロードAPI

## 7.1 画像関連TypeScript型

    export type UploadType = "ingredient" | "recipe" | "user";

    export type FileResponse = {
      id: number;
      fileName: string;
      originalFileName: string;
      fileUrl: string;
      uploadType: UploadType;
      contentType: string;
      fileSize: number;
    };

---

## 7.2 画像アップロード

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/files/images` |
| 認証 | 必要 |
| Content-Type | multipart/form-data |
| 使用テーブル | uploaded_files |
| API関数 | `uploadImage` |
| リクエスト型 | `FormData` |
| レスポンス型 | `FileResponse` |

### リクエスト項目

| 項目 | 型 | 必須 | 内容 |
|---|---|---|---|
| file | File | ○ | アップロードする画像 |
| uploadType | UploadType | ○ | `ingredient`, `recipe`, `user` のいずれか |

### 制限

| 項目 | 内容 |
|---|---|
| 許可形式 | jpg / jpeg / png / webp |
| 最大サイズ | 5MB |

### レスポンス例

    {
      "id": 1,
      "fileName": "20260601100000_sample.jpg",
      "originalFileName": "sample.jpg",
      "fileUrl": "/images/recipes/20260601100000_sample.jpg",
      "uploadType": "recipe",
      "contentType": "image/jpeg",
      "fileSize": 204800
    }

### API関数例

    export const uploadImage = async (
      file: File,
      uploadType: UploadType
    ): Promise<FileResponse> => {
      const formData = new FormData();
      formData.append("file", file);
      formData.append("uploadType", uploadType);

      const response = await apiClient.post<FileResponse>("/files/images", formData, {
        headers: {
          "Content-Type": "multipart/form-data"
        }
      });

      return response.data;
    };

---

## 7.3 画像取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/files/images/{fileName}` |
| 認証 | 必要 |
| API関数 | `getImageUrl` |
| レスポンス | 画像ファイル |

TypeScript側では、画像表示用URLを組み立てて使用する。

    export const getImageUrl = (fileName: string): string => {
      return `/api/files/images/${fileName}`;
    };

---

## 7.4 画像削除

| 項目 | 内容 |
|---|---|
| メソッド | DELETE |
| URL | `/api/files/images/{fileName}` |
| 認証 | 必要 |
| API関数 | `deleteImage` |
| レスポンス型 | `MessageResponse` |

### API関数例

    export const deleteImage = async (
      fileName: string
    ): Promise<MessageResponse> => {
      const response = await apiClient.delete<MessageResponse>(`/files/images/${fileName}`);
      return response.data;
    };

---

# 8. API詳細設計：食材API

## 8.1 食材関連TypeScript型

    export type ExpirationStatus = "expired" | "warning" | "normal";

    export type Ingredient = {
      id: number;
      name: string;
      categoryId: number;
      categoryName?: string;
      storageLocationId: number;
      storageLocationName?: string;
      quantity: number;
      unit: string;
      expirationDate: string;
      expirationStatus?: string;
      daysUntilExpiration?: number;
      imageUrl?: string;
      memo?: string;
      createdAt?: string;
      updatedAt?: string;
    };

    export type IngredientRequest = {
      name: string;
      categoryId: number;
      storageLocationId: number;
      quantity: number;
      unit: string;
      expirationDate: string;
      imageUrl?: string;
      memo?: string;
    };

    export type IngredientSearchParams = {
      keyword?: string;
      categoryId?: number;
      storageLocationId?: number;
      expirationStatus?: ExpirationStatus;
      sort?: "expirationDate" | "createdAt" | "name";
      order?: SortOrder;
    };

    export type RecentIngredientParams = {
      limit?: number;
    };

---

## 8.2 食材一覧取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/ingredients` |
| 認証 | 必要 |
| 使用テーブル | ingredients, categories, storage_locations |
| API関数 | `getIngredients` |
| クエリ型 | `IngredientSearchParams` |
| レスポンス型 | `Ingredient[]` |

### クエリパラメータ

| パラメータ | 型 | 必須 | 説明 |
|---|---|---|---|
| keyword | string | 任意 | 食材名で検索する |
| categoryId | number | 任意 | カテゴリIDで絞り込む |
| storageLocationId | number | 任意 | 保存場所IDで絞り込む |
| expirationStatus | ExpirationStatus | 任意 | `expired`, `warning`, `normal` |
| sort | string | 任意 | 並び替え項目 |
| order | SortOrder | 任意 | `asc` または `desc` |

### API関数例

    export const getIngredients = async (
      params?: IngredientSearchParams
    ): Promise<Ingredient[]> => {
      const response = await apiClient.get<Ingredient[]>("/ingredients", { params });
      return response.data;
    };

---

## 8.3 食材詳細取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/ingredients/{id}` |
| 認証 | 必要 |
| API関数 | `getIngredient` |
| レスポンス型 | `Ingredient` |

### API関数例

    export const getIngredient = async (
      id: number
    ): Promise<Ingredient> => {
      const response = await apiClient.get<Ingredient>(`/ingredients/${id}`);
      return response.data;
    };

---

## 8.4 食材登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/ingredients` |
| 認証 | 必要 |
| API関数 | `createIngredient` |
| リクエスト型 | `IngredientRequest` |
| レスポンス型 | `Ingredient` |

### API関数例

    export const createIngredient = async (
      request: IngredientRequest
    ): Promise<Ingredient> => {
      const response = await apiClient.post<Ingredient>("/ingredients", request);
      return response.data;
    };

---

## 8.5 食材更新

| 項目 | 内容 |
|---|---|
| メソッド | PUT |
| URL | `/api/ingredients/{id}` |
| 認証 | 必要 |
| API関数 | `updateIngredient` |
| リクエスト型 | `IngredientRequest` |
| レスポンス型 | `Ingredient` |

### API関数例

    export const updateIngredient = async (
      id: number,
      request: IngredientRequest
    ): Promise<Ingredient> => {
      const response = await apiClient.put<Ingredient>(`/ingredients/${id}`, request);
      return response.data;
    };

---

## 8.6 食材削除

| 項目 | 内容 |
|---|---|
| メソッド | DELETE |
| URL | `/api/ingredients/{id}` |
| 認証 | 必要 |
| API関数 | `deleteIngredient` |
| レスポンス型 | `MessageResponse` |

### API関数例

    export const deleteIngredient = async (
      id: number
    ): Promise<MessageResponse> => {
      const response = await apiClient.delete<MessageResponse>(`/ingredients/${id}`);
      return response.data;
    };

---

## 8.7 最近登録した食材取得

| 項目 | 内容 |
|---|---|
| メソッド | GET |
| URL | `/api/ingredients/recent` |
| 認証 | 必要 |
| API関数 | `getRecentIngredients` |
| クエリ型 | `RecentIngredientParams` |
| レスポンス型 | `Ingredient[]` |

### API関数例

    export const getRecentIngredients = async (
      params?: RecentIngredientParams
    ): Promise<Ingredient[]> => {
      const response = await apiClient.get<Ingredient[]>("/ingredients/recent", { params });
      return response.data;
    };

---

## 8.8 期限間近食材取得

    export const getExpiringSoonIngredients = async (): Promise<Ingredient[]> => {
      const response = await apiClient.get<Ingredient[]>("/ingredients/expiring-soon");
      return response.data;
    };

---

## 8.9 在庫切れ食材取得

    export const getOutOfStockIngredients = async (): Promise<Ingredient[]> => {
      const response = await apiClient.get<Ingredient[]>("/ingredients/out-of-stock");
      return response.data;
    };

---

## 8.10 残り少ない食材取得

    export const getRunningLowIngredients = async (): Promise<Ingredient[]> => {
      const response = await apiClient.get<Ingredient[]>("/ingredients/running-low");
      return response.data;
    };

---

# 9. API詳細設計：カテゴリAPI

## 9.1 カテゴリ関連TypeScript型

    export type Category = {
      id: number;
      name: string;
    };

    export type CategoryRequest = {
      name: string;
    };

---

## 9.2 カテゴリ一覧取得

    export const getCategories = async (): Promise<Category[]> => {
      const response = await apiClient.get<Category[]>("/categories");
      return response.data;
    };

---

## 9.3 カテゴリ登録

    export const createCategory = async (
      request: CategoryRequest
    ): Promise<Category> => {
      const response = await apiClient.post<Category>("/categories", request);
      return response.data;
    };

---

## 9.4 カテゴリ更新

    export const updateCategory = async (
      id: number,
      request: CategoryRequest
    ): Promise<Category> => {
      const response = await apiClient.put<Category>(`/categories/${id}`, request);
      return response.data;
    };

---

## 9.5 カテゴリ削除

    export const deleteCategory = async (
      id: number
    ): Promise<MessageResponse> => {
      const response = await apiClient.delete<MessageResponse>(`/categories/${id}`);
      return response.data;
    };

---

# 10. API詳細設計：保存場所API

## 10.1 保存場所関連TypeScript型

    export type StorageLocation = {
      id: number;
      name: string;
    };

    export type StorageLocationRequest = {
      name: string;
    };

---

## 10.2 保存場所一覧取得

    export const getStorageLocations = async (): Promise<StorageLocation[]> => {
      const response = await apiClient.get<StorageLocation[]>("/storage-locations");
      return response.data;
    };

---

## 10.3 保存場所登録

    export const createStorageLocation = async (
      request: StorageLocationRequest
    ): Promise<StorageLocation> => {
      const response = await apiClient.post<StorageLocation>("/storage-locations", request);
      return response.data;
    };

---

## 10.4 保存場所更新

    export const updateStorageLocation = async (
      id: number,
      request: StorageLocationRequest
    ): Promise<StorageLocation> => {
      const response = await apiClient.put<StorageLocation>(`/storage-locations/${id}`, request);
      return response.data;
    };

---

## 10.5 保存場所削除

    export const deleteStorageLocation = async (
      id: number
    ): Promise<MessageResponse> => {
      const response = await apiClient.delete<MessageResponse>(`/storage-locations/${id}`);
      return response.data;
    };

---

# 11. API詳細設計：消費API

## 11.1 消費関連TypeScript型

    export type ConsumeIngredientRequest = {
      consumedQuantity: number;
      consumedDate: string;
      memo?: string;
    };

    export type ConsumptionLog = {
      id: number;
      ingredientId: number;
      ingredientName?: string;
      consumedQuantity: number;
      consumedDate: string;
      remainingQuantity?: number;
      memo?: string;
      createdAt?: string;
    };

    export type LogSearchParams = {
      fromDate?: string;
      toDate?: string;
      ingredientId?: number;
    };

---

## 11.2 消費登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/ingredients/{id}/consume` |
| 認証 | 必要 |
| API関数 | `consumeIngredient` |
| リクエスト型 | `ConsumeIngredientRequest` |
| レスポンス型 | `ConsumptionLog` |

### リクエスト例

    {
      "consumedQuantity": 1,
      "consumedDate": "2026-06-01",
      "memo": "朝食で使用"
    }

### API関数例

    export const consumeIngredient = async (
      id: number,
      request: ConsumeIngredientRequest
    ): Promise<ConsumptionLog> => {
      const response = await apiClient.post<ConsumptionLog>(
        `/ingredients/${id}/consume`,
        request
      );
      return response.data;
    };

---

## 11.3 消費履歴一覧取得

    export const getConsumptionLogs = async (
      params?: LogSearchParams
    ): Promise<ConsumptionLog[]> => {
      const response = await apiClient.get<ConsumptionLog[]>("/consumption-logs", { params });
      return response.data;
    };

---

## 11.4 食材別消費履歴取得

    export const getIngredientConsumptionLogs = async (
      id: number
    ): Promise<ConsumptionLog[]> => {
      const response = await apiClient.get<ConsumptionLog[]>(
        `/ingredients/${id}/consumption-logs`
      );
      return response.data;
    };

---

# 12. API詳細設計：廃棄API

## 12.1 廃棄関連TypeScript型

    export type DisposeIngredientRequest = {
      disposedQuantity: number;
      disposedDate: string;
      reason: string;
      memo?: string;
    };

    export type DisposalLog = {
      id: number;
      ingredientId: number;
      ingredientName?: string;
      disposedQuantity: number;
      disposedDate: string;
      reason: string;
      remainingQuantity?: number;
      memo?: string;
      createdAt?: string;
    };

---

## 12.2 廃棄登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/ingredients/{id}/dispose` |
| 認証 | 必要 |
| API関数 | `disposeIngredient` |
| リクエスト型 | `DisposeIngredientRequest` |
| レスポンス型 | `DisposalLog` |

### API関数例

    export const disposeIngredient = async (
      id: number,
      request: DisposeIngredientRequest
    ): Promise<DisposalLog> => {
      const response = await apiClient.post<DisposalLog>(
        `/ingredients/${id}/dispose`,
        request
      );
      return response.data;
    };

---

## 12.3 廃棄履歴一覧取得

    export const getDisposalLogs = async (
      params?: LogSearchParams
    ): Promise<DisposalLog[]> => {
      const response = await apiClient.get<DisposalLog[]>("/disposal-logs", { params });
      return response.data;
    };

---

## 12.4 食材別廃棄履歴取得

    export const getIngredientDisposalLogs = async (
      id: number
    ): Promise<DisposalLog[]> => {
      const response = await apiClient.get<DisposalLog[]>(
        `/ingredients/${id}/disposal-logs`
      );
      return response.data;
    };

---

# 13. API詳細設計：食材テンプレートAPI

## 13.1 食材テンプレート関連TypeScript型

    export type IngredientTemplate = {
      id: number;
      name: string;
      categoryId?: number;
      categoryName?: string;
      storageLocationId?: number;
      storageLocationName?: string;
      quantity?: number;
      unit?: string;
      memo?: string;
      createdAt?: string;
      updatedAt?: string;
    };

    export type IngredientTemplateRequest = {
      name: string;
      categoryId?: number;
      storageLocationId?: number;
      quantity?: number;
      unit?: string;
      memo?: string;
    };

    export type CreateIngredientFromTemplateRequest = {
      expirationDate: string;
      quantity?: number;
      memo?: string;
    };

---

## 13.2 テンプレート一覧取得

    export const getIngredientTemplates = async (): Promise<IngredientTemplate[]> => {
      const response = await apiClient.get<IngredientTemplate[]>("/ingredient-templates");
      return response.data;
    };

---

## 13.3 テンプレート詳細取得

    export const getIngredientTemplate = async (
      id: number
    ): Promise<IngredientTemplate> => {
      const response = await apiClient.get<IngredientTemplate>(`/ingredient-templates/${id}`);
      return response.data;
    };

---

## 13.4 テンプレート登録

    export const createIngredientTemplate = async (
      request: IngredientTemplateRequest
    ): Promise<IngredientTemplate> => {
      const response = await apiClient.post<IngredientTemplate>(
        "/ingredient-templates",
        request
      );
      return response.data;
    };

---

## 13.5 テンプレート更新

    export const updateIngredientTemplate = async (
      id: number,
      request: IngredientTemplateRequest
    ): Promise<IngredientTemplate> => {
      const response = await apiClient.put<IngredientTemplate>(
        `/ingredient-templates/${id}`,
        request
      );
      return response.data;
    };

---

## 13.6 テンプレート削除

    export const deleteIngredientTemplate = async (
      id: number
    ): Promise<MessageResponse> => {
      const response = await apiClient.delete<MessageResponse>(
        `/ingredient-templates/${id}`
      );
      return response.data;
    };

---

## 13.7 テンプレートから食材追加

    export const createIngredientFromTemplate = async (
      id: number,
      request: CreateIngredientFromTemplateRequest
    ): Promise<Ingredient> => {
      const response = await apiClient.post<Ingredient>(
        `/ingredient-templates/${id}/create-ingredient`,
        request
      );
      return response.data;
    };

---

# 14. API詳細設計：レシピAPI

## 14.1 レシピ関連TypeScript型

    export type RecipeIngredient = {
      ingredientName: string;
      requiredQuantity: number;
      unit: string;
      displayOrder: number;
    };

    export type RecipeStep = {
      stepNumber: number;
      title?: string;
      instruction: string;
    };

    export type Recipe = {
      id: number;
      title: string;
      subtitle?: string;
      description?: string;
      category?: string;
      cookingTimeMinutes: number;
      imageUrl?: string;
      memo?: string;
      isDraft: boolean;
      tags: string[];
      ingredients?: string[];
      createdAt?: string;
      updatedAt?: string;
    };

    export type RecipeDetail = Recipe & {
      recipeIngredients: RecipeIngredient[];
      steps: RecipeStep[];
    };

    export type RecipeRequest = {
      title: string;
      subtitle?: string;
      description?: string;
      category?: string;
      cookingTimeMinutes: number;
      imageUrl?: string;
      memo?: string;
      isDraft: boolean;
      ingredients: RecipeIngredient[];
      steps: RecipeStep[];
      tags: string[];
    };

    export type RecipeSearchParams = {
      keyword?: string;
      category?: string;
      tag?: string;
      isDraft?: boolean;
    };

    export type AddRecipeToShoppingListRequest = {
      ingredientIds: number[];
    };

    export type AddRecipeToShoppingListResponse = {
      message: string;
      addedCount: number;
    };

---

## 14.2 レシピ一覧取得

    export const getRecipes = async (
      params?: RecipeSearchParams
    ): Promise<Recipe[]> => {
      const response = await apiClient.get<Recipe[]>("/recipes", { params });
      return response.data;
    };

---

## 14.3 レシピ詳細取得

    export const getRecipe = async (
      id: number
    ): Promise<RecipeDetail> => {
      const response = await apiClient.get<RecipeDetail>(`/recipes/${id}`);
      return response.data;
    };

---

## 14.4 レシピ登録

| 項目 | 内容 |
|---|---|
| メソッド | POST |
| URL | `/api/recipes` |
| 認証 | 必要 |
| API関数 | `createRecipe` |
| リクエスト型 | `RecipeRequest` |
| レスポンス型 | `RecipeDetail` |

### リクエスト例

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

### API関数例

    export const createRecipe = async (
      request: RecipeRequest
    ): Promise<RecipeDetail> => {
      const response = await apiClient.post<RecipeDetail>("/recipes", request);
      return response.data;
    };

---

## 14.5 レシピ更新

    export const updateRecipe = async (
      id: number,
      request: RecipeRequest
    ): Promise<RecipeDetail> => {
      const response = await apiClient.put<RecipeDetail>(`/recipes/${id}`, request);
      return response.data;
    };

---

## 14.6 レシピ削除

    export const deleteRecipe = async (
      id: number
    ): Promise<MessageResponse> => {
      const response = await apiClient.delete<MessageResponse>(`/recipes/${id}`);
      return response.data;
    };

---

## 14.7 下書きレシピ一覧取得

    export const getDraftRecipes = async (): Promise<Recipe[]> => {
      const response = await apiClient.get<Recipe[]>("/recipes/drafts");
      return response.data;
    };

---

## 14.8 レシピから買い物リスト追加

    export const addRecipeIngredientsToShoppingList = async (
      id: number,
      request: AddRecipeToShoppingListRequest
    ): Promise<AddRecipeToShoppingListResponse> => {
      const response = await apiClient.post<AddRecipeToShoppingListResponse>(
        `/recipes/${id}/add-to-shopping-list`,
        request
      );
      return response.data;
    };

---

## 14.9 登録食材からレシピ提案

    export const getRecipeSuggestions = async (): Promise<Recipe[]> => {
      const response = await apiClient.get<Recipe[]>("/recipes/suggestions");
      return response.data;
    };

---

## 14.10 期限間近食材優先レシピ提案

    export const getExpiringSoonRecipeSuggestions = async (): Promise<Recipe[]> => {
      const response = await apiClient.get<Recipe[]>("/recipes/suggestions/expiring-soon");
      return response.data;
    };

---

# 15. API詳細設計：買い物リストAPI

## 15.1 買い物リスト関連TypeScript型

    export type ShoppingSourceType = "manual" | "ingredient" | "recipe";

    export type ShoppingListItem = {
      id: number;
      itemName: string;
      requiredQuantity: number;
      unit: string;
      isPurchased: boolean;
      sourceType?: ShoppingSourceType;
      sourceIngredientId?: number;
      sourceRecipeId?: number;
      createdAt?: string;
      updatedAt?: string;
    };

    export type ShoppingListItemRequest = {
      itemName: string;
      requiredQuantity: number;
      unit: string;
      sourceType?: ShoppingSourceType;
      sourceIngredientId?: number;
      sourceRecipeId?: number;
    };

    export type PurchasedUpdateRequest = {
      isPurchased: boolean;
    };

    export type ShoppingListSearchParams = {
      keyword?: string;
      isPurchased?: boolean;
    };

---

## 15.2 買い物リスト一覧取得

    export const getShoppingListItems = async (
      params?: ShoppingListSearchParams
    ): Promise<ShoppingListItem[]> => {
      const response = await apiClient.get<ShoppingListItem[]>(
        "/shopping-list-items",
        { params }
      );
      return response.data;
    };

---

## 15.3 買い物リスト追加

    export const createShoppingListItem = async (
      request: ShoppingListItemRequest
    ): Promise<ShoppingListItem> => {
      const response = await apiClient.post<ShoppingListItem>(
        "/shopping-list-items",
        request
      );
      return response.data;
    };

---

## 15.4 買い物リスト更新

    export const updateShoppingListItem = async (
      id: number,
      request: ShoppingListItemRequest
    ): Promise<ShoppingListItem> => {
      const response = await apiClient.put<ShoppingListItem>(
        `/shopping-list-items/${id}`,
        request
      );
      return response.data;
    };

---

## 15.5 買い物リスト削除

    export const deleteShoppingListItem = async (
      id: number
    ): Promise<MessageResponse> => {
      const response = await apiClient.delete<MessageResponse>(
        `/shopping-list-items/${id}`
      );
      return response.data;
    };

---

## 15.6 購入済み状態更新

    export const updateShoppingListItemPurchased = async (
      id: number,
      request: PurchasedUpdateRequest
    ): Promise<ShoppingListItem> => {
      const response = await apiClient.patch<ShoppingListItem>(
        `/shopping-list-items/${id}/purchased`,
        request
      );
      return response.data;
    };

---

## 15.7 購入済み項目を削除

    export const deletePurchasedShoppingListItems = async (): Promise<MessageResponse> => {
      const response = await apiClient.delete<MessageResponse>(
        "/shopping-list-items/purchased"
      );
      return response.data;
    };

---

# 16. API詳細設計：ダッシュボードAPI

## 16.1 ダッシュボード関連TypeScript型

    export type DashboardSummary = {
      weeklySavedCount: number;
      lastWeekSavedCount: number;
      weeklySavedRate: number;
      monthlyConsumedCount: number;
      monthlyDisposedCount: number;
      consumptionRate: number;
      disposalRate: number;
    };

    export type RecentDisposal = {
      id: number;
      disposalDate: string;
      ingredientName: string;
      quantity?: number;
      unit?: string;
      reason: string;
    };

    export type MonthlyStats = {
      month: string;
      consumedCount: number;
      disposedCount: number;
      consumptionRate?: number;
      disposalRate?: number;
    };

    export type DisposalRankingItem = {
      ingredientName: string;
      disposalCount: number;
    };

---

## 16.2 集計情報取得

    export const getDashboardSummary = async (): Promise<DashboardSummary> => {
      const response = await apiClient.get<DashboardSummary>("/dashboard/summary");
      return response.data;
    };

---

## 16.3 最近の廃棄履歴取得

    export const getRecentDisposals = async (): Promise<RecentDisposal[]> => {
      const response = await apiClient.get<RecentDisposal[]>(
        "/dashboard/recent-disposals"
      );
      return response.data;
    };

---

## 16.4 月別消費・廃棄グラフ用データ取得

    export const getMonthlyStats = async (): Promise<MonthlyStats[]> => {
      const response = await apiClient.get<MonthlyStats[]>("/dashboard/monthly-stats");
      return response.data;
    };

---

## 16.5 よく廃棄される食材ランキング取得

    export const getDisposalRanking = async (): Promise<DisposalRankingItem[]> => {
      const response = await apiClient.get<DisposalRankingItem[]>(
        "/dashboard/disposal-ranking"
      );
      return response.data;
    };

---

# 17. エラーレスポンス方針

## 17.1 単一エラー

レスポンス例：

    {
      "status": 404,
      "error": "Not Found",
      "message": "指定された食材が存在しません",
      "path": "/api/ingredients/999"
    }

TypeScript型：

    export type ApiErrorResponse = {
      status: number;
      error: string;
      message: string;
      path: string;
    };

---

## 17.2 複数エラー

レスポンス例：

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

TypeScript型：

    export type FieldError = {
      field: string;
      message: string;
    };

    export type ValidationErrorResponse = ApiErrorResponse & {
      errors: FieldError[];
    };

---

## 17.3 HTTPステータス

| ステータス | 使用場面 | TypeScript側の扱い |
|---:|---|---|
| 200 | 正常に取得・更新・削除できた | 正常レスポンス型で処理する |
| 201 | 正常に登録できた | 登録後データを受け取る |
| 400 | 入力チェックエラー | `ValidationErrorResponse` として扱う |
| 401 | 未認証 | JWT削除、ログイン画面へ遷移 |
| 403 | 権限なし | 画面上部に権限エラー表示 |
| 404 | 指定されたデータが存在しない | 画面上部にエラー表示 |
| 409 | 重複、在庫超過などの競合 | 業務エラーとして表示 |
| 413 | ファイルサイズ超過 | 画像アップロード欄に表示 |
| 415 | 対応していないファイル形式 | 画像アップロード欄に表示 |
| 500 | サーバー内部エラー | 共通エラー表示 |

---

# 18. APIクライアント設計

## 18.1 apiClient.ts

API通信の共通処理は `src/api/apiClient.ts` にまとめる。

### 方針

- baseURLは `/api` または `http://localhost:8080/api` とする。
- localStorageから `accessToken` を取得する。
- トークンがある場合はAuthorizationヘッダーに付与する。
- 401発生時はlocalStorageからトークンを削除する。
- エラーレスポンスは画面側で扱える形にする。

### 実装例

    import axios from "axios";

    export const apiClient = axios.create({
      baseURL: "http://localhost:8080/api",
      headers: {
        "Content-Type": "application/json"
      }
    });

    apiClient.interceptors.request.use((config) => {
      const token = localStorage.getItem("accessToken");

      if (token) {
        config.headers.Authorization = `Bearer ${token}`;
      }

      return config;
    });

    apiClient.interceptors.response.use(
      (response) => response,
      (error) => {
        if (error.response?.status === 401) {
          localStorage.removeItem("accessToken");
        }

        return Promise.reject(error);
      }
    );

---

# 19. TypeScript実装時の注意

## 19.1 数値項目の扱い

HTMLのinputから取得される値は文字列である。

そのため、フォームstateでは文字列として保持し、API送信前にnumberへ変換する。

例：

    const request: IngredientRequest = {
      name: form.name,
      categoryId: Number(form.categoryId),
      storageLocationId: Number(form.storageLocationId),
      quantity: Number(form.quantity),
      unit: form.unit,
      expirationDate: form.expirationDate,
      imageUrl: form.imageUrl || undefined,
      memo: form.memo || undefined
    };

---

## 19.2 URLパラメータの扱い

React Routerの `useParams` で取得できる値は `string | undefined` である。

APIに渡す前に数値変換と存在チェックを行う。

    const { id } = useParams();

    if (!id) {
      throw new Error("IDが指定されていません");
    }

    const ingredientId = Number(id);

---

## 19.3 任意項目の扱い

任意項目は `?` を付けて定義する。

空文字をそのまま送るか、`undefined` に変換するかはAPI仕様に合わせて統一する。

本設計では、任意項目が未入力の場合は `undefined` に変換して送信する。

---

## 19.4 日付項目の扱い

日付は `YYYY-MM-DD` 形式の文字列として扱う。

例：

    expirationDate: "2026-06-05"
    consumedDate: "2026-06-01"
    disposedDate: "2026-06-01"

---

## 19.5 画像アップロードの扱い

画像アップロードでは `FormData` を使用する。

通常のJSON APIとは異なるため、`Content-Type` は `multipart/form-data` とする。

ファイルサイズ上限は5MBとする。

---

# 20. Controller構成案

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

# 21. 実装順序

## 21.1 第1段階：認証・共通基盤

| 順番 | 実装内容 |
|---:|---|
| 1 | TypeScript型定義の共通型作成 |
| 2 | apiClient.ts作成 |
| 3 | ユーザー登録 |
| 4 | ログイン |
| 5 | JWT認証処理 |
| 6 | ログイン中ユーザー取得 |
| 7 | ログアウト |
| 8 | 画像アップロード |

---

## 21.2 第2段階：マスタ・食材管理

| 順番 | 実装内容 |
|---:|---|
| 1 | カテゴリ一覧取得 |
| 2 | 保存場所一覧取得 |
| 3 | 食材型定義作成 |
| 4 | 食材登録 |
| 5 | 食材一覧取得 |
| 6 | 食材詳細取得 |
| 7 | 食材更新 |
| 8 | 食材削除 |
| 9 | 最近登録した食材取得 |

---

## 21.3 第3段階：消費・廃棄・買い物リスト

| 順番 | 実装内容 |
|---:|---|
| 1 | 消費登録 |
| 2 | 廃棄登録 |
| 3 | 期限間近食材取得 |
| 4 | 在庫切れ食材取得 |
| 5 | 買い物リスト型定義作成 |
| 6 | 買い物リスト一覧取得 |
| 7 | 買い物リスト追加 |
| 8 | 購入済み状態更新 |
| 9 | 買い物リスト削除 |

---

## 21.4 第4段階：テンプレート・レシピ

| 順番 | 実装内容 |
|---:|---|
| 1 | テンプレート一覧取得 |
| 2 | テンプレート登録 |
| 3 | テンプレートから食材追加 |
| 4 | レシピ型定義作成 |
| 5 | レシピ一覧取得 |
| 6 | レシピ詳細取得 |
| 7 | レシピ登録 |
| 8 | レシピから買い物リスト追加 |

---

## 21.5 第5段階：ダッシュボード・設定

| 順番 | 実装内容 |
|---:|---|
| 1 | ダッシュボード型定義作成 |
| 2 | 集計情報取得 |
| 3 | 最近の廃棄履歴取得 |
| 4 | ユーザー設定取得 |
| 5 | ユーザー設定更新 |
| 6 | 月別消費・廃棄グラフ用データ取得 |

---

# 22. 設計上の補足

## 22.1 ユーザーごとにデータを分ける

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

## 22.2 画像はDBに直接保存しない

画像ファイルそのものはDBに保存しない。

DBには画像のパスまたはURLを保存する。

例：

    /images/recipes/roast-vegetables.jpg
    /images/ingredients/milk.jpg
    /images/users/user-1.png

---

## 22.3 JWTはフロント側で保持する

ログイン成功時に返却されたJWTは、React + TypeScript側で保持する。

保存場所は以下のどちらかとする。

| 保存場所 | 内容 |
|---|---|
| localStorage | 実装が簡単。ただしXSSに注意 |
| httpOnly Cookie | 安全性が高い。ただし実装は少し複雑 |

研修開発では、実装難易度を考慮して `localStorage` 管理でも可とする。

---

## 22.4 ログアウト処理

ログアウト時は、以下を行う。

1. `/api/auth/logout` を呼び出す。
2. React側でJWTを削除する。
3. ログイン画面へ遷移する。

---

## 22.5 画像アップロードの流れ

画像を使う画面では、以下の流れで処理する。

1. 画像アップロードAPIを呼び出す。
2. 画像URLを受け取る。
3. 食材登録、レシピ登録、プロフィール更新のリクエストに `imageUrl` として含める。

---

## 22.6 レシピ登録・更新はトランザクションで行う

レシピ登録・更新では、以下の複数テーブルを同時に更新する。

- recipes
- recipe_ingredients
- recipe_steps
- recipe_tags

途中で失敗した場合は、すべてロールバックする。

---

## 22.7 TypeScript版API設計の注意

- API設計書のJSON項目名とTypeScript型のプロパティ名を一致させる。
- レスポンスに存在しない項目を画面側で参照しない。
- 任意項目は `?` を付ける。
- IDはすべて `number` として扱う。
- 日付は `string` として扱う。
- ファイルアップロードは `FormData` として扱う。
- API通信関数の戻り値は必ず `Promise<T>` で定義する。
- `any` は原則使用しない。
- 画面実装前に `types/` 配下の型定義を先に作成する。
- API仕様を変更した場合は、必ずTypeScript型も更新する。

---

# 23. 備考

本API設計書は、現在の画面設計に存在する機能をすべて実現することを前提としている。

そのため、以下の機能も実装対象とする。

- ログイン
- ログアウト
- ユーザー登録
- ユーザー設定
- 画像アップロード
- ユーザー別データ管理
- React + TypeScriptでの型安全なAPI通信

以上。