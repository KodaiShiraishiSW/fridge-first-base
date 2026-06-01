## DB変更ルール

- DB定義を変えるときは、必ず schema.sql を修正する
- 初期データを変えるときは、必ず data.sql を修正する
- DBを作り直すときは reset.sql → schema.sql → data.sql の順で実行する
- pgAdmin4で直接テーブル変更しただけで終わらせない
- SQLファイルを変更したらGitHubにpushする
- 他メンバーはpull後にDBを作り直す