# 開発の手引き

[全体図](architecture.md) ｜ [管理画面](cms-guide.md) ｜ [失敗したとき](maintenance.md)

## 変更前に手元と GitHub の状態を確認する

以下のコマンドは README.md があるフォルダーで実行します。最初に手元の未記録の変更と、管理画面からの更新の有無を確認します。

```bash
git status -sb
git fetch origin
git log -5 --oneline origin/main
hugo version
```

`git fetch` は GitHub の履歴を取得します。手元のファイルはそのままです。作業中の変更があれば先に内容を確認します。新しい修正なら、手元に未記録の変更がないことを確認してから、最新の `main` を起点に作業用のブランチを作ります。ブランチとは、ほかの作業と分けて変更を記録するための履歴の分岐です。

```bash
git switch -c fix/home-notice origin/main
./scripts/dev.sh
```

例の `fix/home-notice` は、作業内容に合うブランチ名に置き換えます。[手元のホーム](http://localhost:1313/) を開きます。`./scripts/open-site.sh` でも開けます。ファイルを保存するたびに Hugo がページを作り直します。止めるには Ctrl+C です。

- [.tool-versions](../.tool-versions) と [本番設定](../netlify.toml) は Hugo Extended 0.165.0 を指定しています。`hugo version` に `extended` があるか確認します。mise で管理している場合、導入済みなら `mise exec -- ./scripts/dev.sh` でも起動できます。
- [dev.sh](../scripts/dev.sh) は Hugo の有無を確認し、バージョンを表示してから [serve-site.sh](../scripts/serve-site.sh) を呼びます。指定のバージョンと一致するかは、表示を見て確認します。通常の表示に npm は不要です。
- 下書きも確認する場合は一度停止し、`hugo server -s site -D` を実行します。未来日も含めるなら `-F` を追加します。最後は両方の指定を外して確認します。

## ページの URL から原稿とひな形を探す

原稿は [site/content/](../site/content/) に、ひな形は [site/layouts/](../site/layouts/) にあります。`_index.md` はホームや一覧そのものの原稿です。

| ブラウザーで見る場所 | 原稿 | ひな形 |
| --- | --- | --- |
| / | [_index.md](../site/content/_index.md) | [home.html](../site/layouts/home.html) |
| /events/、/gokito/、/kyoshiki/、/tenjinzo/、/yomeiri/ | 同じ名前の .md | [_default/single.html](../site/layouts/_default/single.html) |
| /juyohin/ | [juyohin.md](../site/content/juyohin.md) | [juyohin/single.html](../site/layouts/juyohin/single.html) |
| /blog/ | [blog/_index.md](../site/content/blog/_index.md) と各記事 | [blog/section.html](../site/layouts/blog/section.html) |
| /blog/記事名/ | blog/記事名.md | [blog/single.html](../site/layouts/blog/single.html) |
| /tags/ と分類別の一覧 | 記事の tags | [_default/terms.html](../site/layouts/_default/terms.html) と [taxonomy.html](../site/layouts/_default/taxonomy.html) |
| 存在しない URL | 専用の表示 | [404.html](../site/layouts/404.html) |

授与品は原稿の `type: juyohin` で専用のひな形を選びます。この行を消すと本文が残っていても、おふだ・お守りの一覧が出なくなる原因になります。大天神像は固定ページですが、現在の上部メニューには登録されていません。

## ひな形の読み方

```text
_default/baseof.html（全体の枠）
├─ head       CSS、JavaScript、ページ名など
├─ header     partials/site-header.html
├─ main       URL ごとに上の表から選ぶ
│  └─ 例 /    home.html
│     ├─ partials/prose-block.html       お知らせなどの文章
│     ├─ partials/card-columns.html      御祭神・特記事項
│     ├─ partials/yakudoshi-table.html   厄年の表
│     ├─ partials/blog-table.html        新着記事
│     └─ partials/keidai-list.html       境内の番号と名称
└─ footer     partials/site-footer.html
```

`{{ define "main" }}` が中央に差し込む部分です。`partial` は別ファイルにまとめた部品を呼び出します。`if` や `with` は値があるときだけ表示し、`range` は項目の数だけ繰り返します。

### 例　お知らせの文字を大きくしたい

1. [ホーム原稿](../site/content/_index.md) で `news: |` を探します。上下の `---` に挟まれた部分はページの項目を記す YAML です。`|` の次からは複数行の文章で、行頭の空白も意味を持ちます。タブを混ぜず、次の項目まで字下げをそろえます。二つ目の `---` の後が本文です。
2. [home.html](../site/layouts/home.html) の `.Params.News` がその値を読みます。本文は `.Content`、サイト共通の値は `.Site.Params` です。管理画面の「本文」も通常は区切り線の下に保存されます。
3. [prose-block.html](../site/layouts/partials/prose-block.html) は文章を Markdown として整形し、`rich-text` と `rich-text--lead` を付けます。共通の指定を変えると序文や交通案内にも影響します。
4. お知らせだけなら、その欄を囲む要素に専用のクラスを追加して [main.css](../site/assets/css/main.css) で指定します。ブラウザーの「検証」で対象を選び、どの指定が効いているか確認します。検証画面で試した変更は再読み込みで消えるので、採用するものをファイルに書きます。

## 複数のページに共通する設定と部品

- [config.yaml](../site/config.yaml) の `menu.main` は上部のリンクです。`name` が表示名、`url` が行き先、`weight` が並び順です。ページの題名とは別です。地図は埋め込み用の `officeMapIframeUrl` と住所を押したときの `officeMapLinkUrl` の両方を確認します。
- [ヘッダー](../site/layouts/partials/site-header.html) は広い画面と狭い画面のメニューを別々に作ります。[main.js](../site/assets/js/main.js) は `menu-toggle` と `menu` の ID を探し、クリック時に `hidden` と `aria-expanded` を切り替えます。片方の ID がないと処理が止まります。
- 見た目は [main.css](../site/assets/css/main.css) で指定します。部品の名前とその役割が分かるように、BEM という規則でクラス名を付けています。`site-header__menu-toggle` はヘッダー内のボタン、`info-panel--narrow` は幅の狭い変種、という命名です。[css.html](../site/layouts/partials/css.html) は本番で CSS を圧縮し、内容に応じた名前を付けます。生成された長い名前を直接指定しないでください。
- ホームの件数設定は `params.recentPostCount` です。実際の表は [blog-table.html](../site/layouts/partials/blog-table.html) が `mainSections` を使って作ります。ホーム側の表示判定と総件数は別途 `blog` を直接数えます。対象を変えるときは両方を見ます。

## スマホのメニューを確認する

![幅390ピクセルで右上の三本線を押した状態。写真の上に五つのリンクが縦に並ぶ](images/menu.jpg)

手元のホームを開いて画面幅を狭め、右上の三本線を二度押します。上の写真は一度押した状態です。二度目でリンクが隠れ、下の写真や序文が元どおり見えるか確認します。

```mermaid
flowchart LR
  A["閉じている<br/>aria-expanded=false<br/>hidden あり"] -->|三本線を押す| B["開いている<br/>aria-expanded=true<br/>hidden なし"]
  B -->|もう一度押す| A
```

開発者ツールの「要素」でボタンの `aria-expanded` とメニューの `hidden` を見ます。値が変わらなければ JavaScript と ID を、値が変わっても見えなければ CSS を調べます。最後にメニューを開き直し、「行事」から年間行事へ移動できるか試します。

## 写真が表示されるまで

```text
原稿の /img/写真.jpg
  ├─ 本文や境内図 → 指定された URL をそのまま表示
  └─ 代表写真の部品 → content/img から元写真を探す
       ├─ 加工対象あり → 中央 1200×900 と幅 20 の小画像を生成
       │                 小画像を先に表示 → JavaScript で鮮明に
       └─ 加工対象外・見つからない → 元の URL で表示を試す
```

[img/index.md](../site/content/img/index.md) の `headless: true` は、画像をひとまとめに扱い、写真置き場自体のページを出さない指定です。このファイルは残します。[画像部品](../site/layouts/partials/progressive-image.html) はファイル名をピリオドで分けた二番目の文字列で形式を判断します。大文字の拡張子や途中にピリオドがある名前に注意します。ロゴなど [static/img/](../site/static/img/) の素材も同じ /img/ に出るので同名を避けます。

本文の複数写真を並べる場合は [imagegrid](../site/layouts/shortcodes/imagegrid.html) という専用の記法があります。開始と終了を対にして、実在する写真を指定します。

```markdown
{{< imagegrid >}}
![本殿](/img/honden-20220927224105.jpg)
![節分](/img/setsubun-091.jpg)
{{< /imagegrid >}}
```

## 公開前に新しい出力先で確認する

```bash
git status --short
git diff
git diff --check
out=$(mktemp -d)
hugo -s site -d "$out" && ls "$out"
```

前回生成した画像が残っていると、リンク切れを見落とすことがあります。確認用のファイルは空の一時フォルダーに出力します。通常の生成では `index.html`、`events/index.html`、`admin/config.yml` などができます。これは手元の確認で、本番への送信は行いません。新規ファイルは通常の `git diff` に出ないため、最初の一覧でも確認します。

[点検表](maintenance.md#更新前後の点検表)に沿って確認してから、意図したファイルだけを Git に記録します。GitHub に作業用ブランチを送り、差分を確認して main に取り込みます。管理画面から同じ原稿に変更が入っていたら、両方を照らし合わせて残します。公開履歴で対象のコミット ID を照合し、本番でも同じ操作を試します。
