set shell := ["bash", "-eu", "-o", "pipefail", "-c"]
export PATH := env("PATH") + ":" + env("HOME") + "/.local/share/mise/shims"

# 利用できるコマンドを表示する。
@default:
    just --list

# Hugo の有無とバージョンを確認する。
bootstrap:
    ./tools/check-dependencies.sh

# 手元の開発環境を確認する。
setup: bootstrap
    @echo "サイトの表示に追加のパッケージは不要です。"

# 手元でウェブサイトを表示する。
server:
    ./tools/local.sh server

# サイトと管理画面を起動する。
admin:
    ./tools/local.sh admin

# 手元のホームをブラウザーで開く。
open-site:
    ./tools/open-site.sh

# 手元の管理画面をブラウザーで開く。
open-admin:
    ./tools/open-admin.sh

# 公開用ファイルを site/public に生成する。
build:
    hugo -s site

# 開発用スクリプトの構文と主要ページの生成を確認する。
test:
    bash tests/site.sh
