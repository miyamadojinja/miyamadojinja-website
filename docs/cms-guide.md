# 管理画面の仕組みと設定

[全体図](architecture.md) ｜ [投稿の操作](editor-guide.md) ｜ [公開後の調査](maintenance.md)

管理画面（CMS）は、ブラウザーの中で動く原稿編集アプリです。不具合が起きたら、画面の読み込み、ログイン、原稿の読み書きのどこで止まったかを確認します。

[管理画面の入口](../site/static/admin/index.html) は、外部の配信サービス unpkg から Decap CMS を読み込みます。ログインは Netlify Identity が受け持ち、ログインした人が GitHub の原稿を読み書きできるように Git Gateway が仲介します。

```mermaid
sequenceDiagram
  participant U as ブラウザー
  participant N as 公開サイト
  participant D as unpkg
  participant I as Netlify Identity
  participant G as Git Gateway
  participant R as GitHub
  U->>N: /admin/ を開く
  U->>D: Decap CMS を取得
  U->>N: /admin/config.yml で入力欄を確認
  U->>I: ログイン
  I-->>U: 本人確認の結果
  U->>G: 原稿の読み込み・保存を依頼
  G->>R: main のファイルを読み書き
```

## 症状から調べる

ブラウザーの開発者ツールを開き、「ネットワーク」を選んでから再読み込みします。失敗した通信の名前と、応答の結果を示す番号（HTTP ステータスコード）を確認します。「コンソール」にはプログラムのエラーが出ます。ログイン情報や招待リンクを含む画面はそのまま共有しないでください。

| 止まる場所 | 最初に見るもの | 次の一手 |
| --- | --- | --- |
| 管理画面だけ真っ白 | [入口](../site/static/admin/index.html) が読み込む unpkg の decap-cms.js と Identity のスクリプト | 配信元の障害やブラウザーによる通信の遮断を確認。直前にバージョンを変更した場合は以前の指定と比較 |
| 入力欄が出ない | [本番の設定](https://miyamadojinja.com/admin/config.yml) が取得できるか | 404（ファイルが見つからない）の場合は配置場所を確認。取得できたら [設定原本](../site/static/admin/config.yml) の字下げや項目名を確認 |
| 招待後にホームが開いたまま | ホームの Identity 読み込みとログイン後の転送 | [共通枠](../site/layouts/_default/baseof.html) の IsHome と [ホーム](../site/layouts/home.html) 末尾の /admin/ への処理を確認 |
| ログインできない | 本人確認の通信と対象アカウント | 管理権限のある人が Netlify の対象サイトで招待先・登録状態・Identity の設定を確認 |
| ログイン後に一覧や保存が失敗 | Git Gateway の応答。401 ならログイン状態、403 ならアクセス権限を確認 | 入力内容を控え、再ログイン。複数人で同じなら Gateway の連携先と main への書き込み権限を確認 |
| 保存できたが表示が古い | GitHub の main に該当の変更があるか | 変更があれば[公開の切り分け](maintenance.md)へ。何度も保存し直す必要はありません |

アカウント一覧や実際の権限はこのリポジトリにはありません。担当交代時には新担当者が原稿一覧まで開けることを確認し、不要になった権限を整理します。公開される設定ファイルにはパスワードや秘密の鍵を書きません。

## 入力欄とファイルの対応

[config.yml](../site/static/admin/config.yml) の `label` は画面に出る日本語、`name` は保存に使う名前、`widget` は入力方法です。たとえば「お知らせ」の `name` は `news` です。表示名の変更だけなら `label` を直します。`name` を替えると既存原稿と表示側も変更が必要です。

- 固定ページは `files` に列挙した既存ファイルを編集します。新しい固定ページを作る場合は原稿、管理画面の登録、必要ならメニューの追加を別々に行います。
- 記事は `folder` に新しいファイルを作ります。新規の名前は年月日と時分から作ります。古いファイルの名前と記事の日付が一致するとは限りません。
- 写真の保存先 `media_folder` はリポジトリ先頭からの `site/content/img`、本文に書く `public_folder` は `/img` です。アップロードと削除のコミットには `[skip ci]` が付きます。

## 手元で管理画面を試す

[開発の手引き](developer-guide.md)に従ってサイトを起動し、別の端末でリポジトリの先頭から次を実行します。ここだけ Node.js と npm が必要です。

```bash
git status --short
./scripts/serve-admin.sh
```

スクリプトはリポジトリの先頭で `npx decap-server` を起動します。初回は必要なプログラムをダウンロードするかどうかを尋ねられることがあります。`local_backend: true` なので、起動後に [手元の管理画面](http://localhost:1313/admin/) を開き、ローカル接続を確認します。本番ログインを求められたら保存を止め、端末のエラーと URL を確認します。

保存すると手元の原稿や写真が直接書き替わります。`git status --short` で新しい写真も含めて確認し、`git diff` で既存ファイルの変更を読みます。テスト用の原稿を本番に送らないようにします。URL を直接入力する代わりに、別の端末で `./scripts/open-admin.sh` を実行しても管理画面を開けます。終了時は両方の端末で Ctrl+C を押します。手元での成功だけでは本番の本人確認や Git Gateway の動作までは分かりません。
