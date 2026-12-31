<div align="center">
  <h1>海山道神社ウェブサイト</h1>
  <img src="https://user-images.githubusercontent.com/7563926/188032576-39503dd9-234c-422f-a5fe-62faaf92df62.jpg" alt="海山道神社" height="300">

[![Netlify の公開状況](https://api.netlify.com/api/v1/badges/a0b88b09-9974-44d2-a536-38524789c3b6/deploy-status)](https://app.netlify.com/sites/miyamadojinja-2022/deploys)

</div>

三重県四日市市にある海山道神社のウェブサイトです。文章や写真は管理画面（Decap CMS）で編集できます。保存した原稿をもとに Hugo がページを作り、Netlify が公開します。

[公開サイト](https://miyamadojinja.com/) ｜ [管理画面](https://miyamadojinja.com/admin/) ｜ [公開履歴](https://app.netlify.com/sites/miyamadojinja-2022/deploys)

## 目的別の手引き

| やりたいこと                                   | 手引き                                                      |
| ---------------------------------------------- | ----------------------------------------------------------- |
| サイトの全体像をつかむ                         | [画面例と図で見るサイトの仕組み](docs/architecture.md)      |
| お知らせや写真を載せる、厄年表を更新する       | [文章と写真の編集](docs/editor-guide.md)                    |
| ログインや保存ができない原因を調べる           | [管理画面の仕組みと設定](docs/cms-guide.md)                 |
| ページの見た目や動きを変える                   | [画面とコードの対応、手元での確認](docs/developer-guide.md) |
| 更新が反映されない原因を調べる、前の状態に戻す | [障害の切り分けと復旧](docs/maintenance.md)                 |

## 手元でサイトを見る

[Hugo Extended](https://gohugo.io/getting-started/installing/) を用意し、この README があるフォルダーで次のコマンドを実行します。

```bash
./tools/dev.sh
```

[手元のサイト](http://localhost:1313/) を開きます。終了するときは、起動した端末で Ctrl+C を押します。

[管理画面も手元で試す](docs/cms-guide.md#手元で管理画面を試す)場合は、別途 [Node.js](https://nodejs.org/) と npm が必要です。

## just でよく使う操作をまとめて呼び出す

[just](https://github.com/casey/just) を使うと、上の起動コマンドを `just server` と書けます。引数なしで `just` を実行すると、[justfile](justfile) に登録したコマンドの一覧が表示されます。

| コマンド                             | 用途                                                                           |
| ------------------------------------ | ------------------------------------------------------------------------------ |
| `just setup`                         | Hugo のバージョンと追加パッケージの要否を確認する                              |
| `just server`                        | 手元のサイトを起動する                                                         |
| `just admin`                         | サイトと管理画面の両方を起動する                                               |
| `just open-site` / `just open-admin` | 必要なサーバーを起動してホームや管理画面を開く                                 |
| `just test`                          | スクリプトの構文を調べ、一時フォルダーで主要ページと管理画面の生成を確認する   |
| `just build`                         | 公開用ファイルを手元の `site/public/` に生成する。公開サイトには反映されません |

管理画面を使うときは、`just open-admin` だけで始められます。起動の確認に curl を使います。初回は npx が Decap のローカルサーバーを取得します。

「この端末を開いたままにしてください」と表示されたら、作業が終わるまでその端末を閉じないでください。Ctrl+C で今回起動したサーバーが停止します。別の端末ですでに起動していたサーバーはそのまま使えます。

文書やコードのコメントを書くときは、[文章の書き方](AGENTS.md)を参照してください。
