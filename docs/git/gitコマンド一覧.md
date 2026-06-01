# Gitコマンド一覧

## 目次

- [1. 基本用語](#1-基本用語)
- [2. 最初にやる設定](#2-最初にやる設定)
- [3. リポジトリを取得する](#3-リポジトリを取得する)
- [4. 状態確認](#4-状態確認)
- [5. ブランチ操作](#5-ブランチ操作)
- [6. 変更を保存する](#6-変更を保存する)
- [7. GitHubにプッシュする](#7-githubにプッシュする)
- [8. GitHubの変更を取り込む](#8-githubの変更を取り込む)
- [9. マージする](#9-マージする)
- [10. コンフリクト対応](#10-コンフリクト対応)
- [11. 作業を一時退避する](#11-作業を一時退避する)
- [12. 履歴を見る](#12-履歴を見る)
- [13. よく使う作業の流れ](#13-よく使う作業の流れ)
- [14. よく使うコマンドまとめ](#14-よく使うコマンドまとめ)
- [15. 注意ルール](#15-注意ルール)
- [16. チーム開発でおすすめのブランチ名](#16-チーム開発でおすすめのブランチ名)
- [17. 4人開発での基本ルール案](#17-4人開発での基本ルール案)
- [18. 最低限覚えるべきコマンド](#18-最低限覚えるべきコマンド)

---

## 1. 基本用語

### リポジトリ

プロジェクトのファイルと変更履歴を管理する場所。

### ローカルリポジトリ

自分のPC上にあるリポジトリ。

### リモートリポジトリ

GitHub上にあるリポジトリ。

### ブランチ

作業場所を分けるためのもの。  
機能追加や修正ごとにブランチを作る。

例：

```bash
feature/login
fix/item-delete
docs/readme-update
```

### コミット

変更内容をGitに保存すること。

### プッシュ

ローカルの変更をGitHubに送ること。

### プル

GitHubの変更をローカルに取り込むこと。

### フェッチ

GitHubの最新情報だけ取得すること。  
自分の作業ファイルにはまだ反映しない。

---

## 2. 最初にやる設定

### ユーザー名を設定する

```bash
git config --global user.name "自分の名前"
```

例：

```bash
git config --global user.name "Taro Yamada"
```

### メールアドレスを設定する

```bash
git config --global user.email "GitHubに登録しているメールアドレス"
```

例：

```bash
git config --global user.email "taro@example.com"
```

### 設定を確認する

```bash
git config --list
```

---

## 3. リポジトリを取得する

### GitHubのリポジトリを自分のPCにコピーする

```bash
git clone リポジトリURL
```

例：

```bash
git clone https://github.com/example/fridge-rescue.git
```

### プロジェクトフォルダに移動する

```bash
cd プロジェクト名
```

例：

```bash
cd fridge-rescue
```

---

## 4. 状態確認

### 現在の変更状態を確認する

```bash
git status
```

変更したファイル、追加されたファイル、現在のブランチなどを確認できる。

### 現在のブランチを確認する

```bash
git branch
```

現在いるブランチには `*` が付く。

例：

```bash
* feature/login
  develop
  main
```

---

## 5. ブランチ操作

### ブランチ一覧を確認する

```bash
git branch
```

ローカルにあるブランチ一覧を表示する。

### リモートブランチも含めて確認する

```bash
git branch -a
```

GitHub上のブランチも含めて確認できる。

### 新しいブランチを作る

```bash
git branch ブランチ名
```

例：

```bash
git branch feature/login
```

ただし、このコマンドだけではブランチを作るだけで、移動はしない。

### ブランチを移動する

```bash
git switch ブランチ名
```

例：

```bash
git switch feature/login
```

### 新しいブランチを作って、そのまま移動する

```bash
git switch -c ブランチ名
```

例：

```bash
git switch -c feature/login
```

基本的にはこのコマンドを使う。

### 古い書き方

```bash
git checkout -b ブランチ名
```

例：

```bash
git checkout -b feature/login
```

`git switch -c` と同じ意味。  
最近は `git switch -c` の方がわかりやすい。

### ブランチを削除する

```bash
git branch -d ブランチ名
```

例：

```bash
git branch -d feature/login
```

マージ済みのブランチを削除する。

### 強制的にブランチを削除する

```bash
git branch -D ブランチ名
```

例：

```bash
git branch -D feature/login
```

未マージでも削除できる。  
必要な変更まで消す可能性があるので注意。

---

## 6. 変更を保存する

### 変更したファイルを確認する

```bash
git status
```

### 変更内容をステージングする

```bash
git add ファイル名
```

例：

```bash
git add src/App.jsx
```

### すべての変更をステージングする

```bash
git add .
```

作業中の変更をまとめて追加する。

### コミットする

```bash
git commit -m "コミットメッセージ"
```

例：

```bash
git commit -m "ログイン画面を追加"
```

### コミットメッセージの例

```bash
git commit -m "食材登録機能を追加"
git commit -m "賞味期限一覧画面の表示を修正"
git commit -m "不要なコメントを削除"
git commit -m "ログインAPIのエラー処理を追加"
```

---

## 7. GitHubにプッシュする

### 現在のブランチをGitHubにプッシュする

```bash
git push
```

すでにGitHubと紐づいているブランチならこれでOK。

### 新しく作ったブランチを初めてGitHubにプッシュする

```bash
git push -u origin ブランチ名
```

例：

```bash
git push -u origin feature/login
```

`-u` を付けると、次回からは以下だけでプッシュできる。

```bash
git push
```

### 現在のブランチ名を確認してからプッシュする

```bash
git branch
```

例：

```bash
* feature/login
  develop
  main
```

この場合は、以下でプッシュする。

```bash
git push -u origin feature/login
```

---

## 8. GitHubの変更を取り込む

### fetch

```bash
git fetch
```

GitHubの最新情報を取得する。  
ただし、自分の作業ファイルにはまだ反映されない。

安全に「GitHub側に何か変更があるか」を確認したいときに使う。

### pull

```bash
git pull
```

GitHubの最新変更を取得して、自分のブランチに反映する。

### fetchとpullの違い

| コマンド | 内容 |
|---|---|
| `git fetch` | GitHubの情報だけ取ってくる。ファイルには反映しない |
| `git pull` | GitHubの変更を取ってきて、今のブランチに反映する |

### developの最新状態を取り込む

```bash
git switch develop
git pull origin develop
```

### 自分の作業ブランチにdevelopの最新状態を取り込む

```bash
git switch feature/login
git pull origin develop
```

または、以下のようにする。

```bash
git switch develop
git pull origin develop
git switch feature/login
git merge develop
```

---

## 9. マージする

### マージとは

別のブランチの変更を、今いるブランチに取り込むこと。

### developを自分のブランチにマージする

```bash
git switch feature/login
git merge develop
```

`feature/login` に `develop` の変更を取り込む。

### 自分のブランチをdevelopにマージする

通常はGitHub上でPull Requestを作ってマージする。  
直接コマンドでマージするのは避ける。

どうしてもローカルでやる場合：

```bash
git switch develop
git pull origin develop
git merge feature/login
git push origin develop
```

ただし、チーム開発では基本的にPull Requestを使う。

---

## 10. コンフリクト対応

### コンフリクトとは

複数人が同じファイルの同じ場所を変更したときに、Gitが自動で判断できなくなること。

### コンフリクトが起きる例

```bash
git merge develop
```

または

```bash
git pull origin develop
```

をしたときに発生することがある。

### コンフリクト発生時の流れ

まず状態を確認する。

```bash
git status
```

コンフリクトしているファイルを開くと、以下のような表示がある。

```text
<<<<<<< HEAD
自分の変更
=======
相手の変更
>>>>>>> develop
```

必要な内容だけ残して、不要な記号を削除する。

修正後、ステージングする。

```bash
git add .
```

コミットする。

```bash
git commit -m "コンフリクトを解消"
```

---

## 11. 作業を一時退避する

### まだコミットしたくない変更を一時的に避ける

```bash
git stash
```

作業途中の変更を一時退避できる。

### 退避した作業を戻す

```bash
git stash pop
```

### 退避した一覧を見る

```bash
git stash list
```

### 退避した内容を削除する

```bash
git stash drop
```

---

## 12. 履歴を見る

### コミット履歴を見る

```bash
git log
```

### 1行で履歴を見る

```bash
git log --oneline
```

例：

```text
a1b2c3d ログイン画面を追加
e4f5g6h 食材登録APIを追加
```

### ブランチの流れも含めて見る

```bash
git log --oneline --graph --all
```

---

## 13. よく使う作業の流れ

### 1. 最初にリポジトリを取得する

```bash
git clone https://github.com/example/fridge-rescue.git
cd fridge-rescue
```

### 2. developを最新にする

```bash
git switch develop
git pull origin develop
```

### 3. 作業用ブランチを作る

```bash
git switch -c feature/item-register
```

### 4. ファイルを編集する

VSCodeなどでコードを変更する。

### 5. 変更状態を確認する

```bash
git status
```

### 6. 変更をステージングする

```bash
git add .
```

### 7. コミットする

```bash
git commit -m "食材登録画面を追加"
```

### 8. GitHubにブランチをプッシュする

新しいブランチを初めてプッシュする場合：

```bash
git push -u origin feature/item-register
```

2回目以降：

```bash
git push
```

### 9. GitHubでPull Requestを作る

GitHub上で、自分のブランチから `develop` に向けてPull Requestを作る。

例：

```text
feature/item-register → develop
```

### 10. レビュー後にマージする

レビュー担当者が内容を確認して、問題なければマージする。

---

## 14. よく使うコマンドまとめ

| コマンド | 説明 |
|---|---|
| `git clone URL` | GitHubのリポジトリを自分のPCにコピーする |
| `git status` | 現在の変更状態を確認する |
| `git branch` | ブランチ一覧を確認する |
| `git branch -a` | リモートブランチも含めて確認する |
| `git switch ブランチ名` | ブランチを移動する |
| `git switch -c ブランチ名` | ブランチを作って移動する |
| `git add ファイル名` | 指定したファイルをステージングする |
| `git add .` | すべての変更をステージングする |
| `git commit -m "メッセージ"` | 変更をコミットする |
| `git push` | GitHubに変更を送る |
| `git push -u origin ブランチ名` | 新しいブランチをGitHubに送る |
| `git fetch` | GitHubの最新情報だけ取得する |
| `git pull` | GitHubの変更を取り込む |
| `git merge ブランチ名` | 指定したブランチを今のブランチに取り込む |
| `git log --oneline` | コミット履歴を1行で見る |
| `git stash` | 作業途中の変更を一時退避する |
| `git stash pop` | 退避した変更を戻す |

---

## 15. 注意ルール

### mainには直接pushしない

```bash
git push origin main
```

これは基本的に禁止。

`main` は完成版を置くブランチとして扱う。

### developにも直接pushしない

`develop` に直接pushすると、レビューなしで変更が入ってしまう。  
基本はPull Requestを使う。

### 作業は必ずブランチを切って行う

悪い例：

```bash
git switch main
# main上でそのまま作業する
```

良い例：

```bash
git switch develop
git pull origin develop
git switch -c feature/item-register
```

### 作業前に必ずdevelopを最新にする

```bash
git switch develop
git pull origin develop
```

古い状態からブランチを作ると、あとでコンフリクトしやすくなる。

### コミットメッセージは内容がわかるように書く

悪い例：

```bash
git commit -m "修正"
git commit -m "いろいろ変更"
git commit -m "test"
```

良い例：

```bash
git commit -m "食材登録フォームのバリデーションを追加"
git commit -m "期限切れ食材の表示色を変更"
git commit -m "買い物リスト削除機能を追加"
```

### pullする前に作業中の変更を確認する

```bash
git status
```

作業途中の変更がある場合は、コミットするかstashしてからpullする。

```bash
git stash
git pull origin develop
git stash pop
```

### わからなくなったらまずstatusを見る

```bash
git status
```

Gitで困ったら、最初にこのコマンドを使う。

---

## 16. チーム開発でおすすめのブランチ名

### 機能追加

```bash
feature/機能名
```

例：

```bash
feature/item-register
feature/login
feature/shopping-list
```

### バグ修正

```bash
fix/修正内容
```

例：

```bash
fix/login-error
fix/item-delete-bug
```

### 画面デザイン修正

```bash
style/画面名
```

例：

```bash
style/home-page
style/item-list
```

### ドキュメント修正

```bash
docs/内容
```

例：

```bash
docs/api-design
docs/readme-update
```

---

## 17. 4人開発での基本ルール案

### ブランチ構成

```text
main
  ↑
staging
  ↑
develop
  ↑
feature/xxx
fix/xxx
docs/xxx
```

### 各ブランチの役割

| ブランチ | 役割 |
|---|---|
| `main` | 完成版。基本的に直接触らない |
| `staging` | 最終確認用。mainに入れる前の確認場所 |
| `develop` | 開発中の内容をまとめる場所 |
| `feature/xxx` | 各自の機能開発用ブランチ |
| `fix/xxx` | バグ修正用ブランチ |
| `docs/xxx` | ドキュメント修正用ブランチ |

### 基本の流れ

```text
feature/xxx
  ↓ Pull Request
develop
  ↓ Pull Request
staging
  ↓ Pull Request
main
```

### 個人作業の流れ

```bash
git switch develop
git pull origin develop
git switch -c feature/item-register
```

作業後：

```bash
git add .
git commit -m "食材登録機能を追加"
git push -u origin feature/item-register
```

その後、GitHubでPull Requestを作成する。

```text
feature/item-register → develop
```

---

## 18. 最低限覚えるべきコマンド

最初はこれだけ覚えればよい。

```bash
git status
git switch ブランチ名
git switch -c ブランチ名
git add .
git commit -m "メッセージ"
git push -u origin ブランチ名
git push
git pull origin develop
```

特に大事なのは以下。

```bash
git status
```

困ったらまず `git status` を見る。