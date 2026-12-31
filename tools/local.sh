#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mode=${1:?server, admin, open-site, open-admin}
url=http://localhost:1313/
command -v curl >/dev/null || { echo "起動確認には curl が必要です。" >&2; exit 1; }

# 自分で起動したプロセスだけを、npx などの子プロセスも含めて終了する。
set -m
children=()
cleanup() {
  for pid in "${children[@]}"; do
    kill -TERM -- "-$pid" 2>/dev/null || true
  done
}
trap cleanup EXIT
trap 'exit 130' INT TERM

site_ready() {
  curl -fsS --max-time 2 "${url}admin/config.yml" 2>/dev/null | cmp -s - site/static/admin/config.yml
}
admin_ready() {
  curl -fsS --max-time 2 -H 'Content-Type: application/json' -d '{"action":"info"}' \
    http://localhost:8081/api/v1 2>/dev/null | grep -Fq '"repo":"'"${PWD##*/}"'"'
}

start_if_needed() {
  local check=$1 command=$2 port=$3 pid
  if "$check"; then
    echo "ポート $port のサーバーを再利用します。"
    return
  fi
  if curl -s --max-time 2 -o /dev/null "http://localhost:$port/"; then
    echo "ポート $port は使用中です。起動中のサイトと設定を確認してください。" >&2
    exit 1
  fi
  "$command" &
  pid=$!
  children+=("$pid")
  for ((i=0; i<240; i++)); do
    if "$check"; then return; fi
    kill -0 "$pid" 2>/dev/null || break
    sleep 0.25
  done
  echo "ポート $port で起動できませんでした。上のエラーを確認してください。" >&2
  exit 1
}

start_if_needed site_ready ./tools/dev.sh 1313
if [[ $mode == *admin ]]; then
  start_if_needed admin_ready ./tools/serve-admin.sh 8081
  url+=admin/
fi
echo "$url"
if [[ $mode == open-* ]]; then
  if command -v xdg-open >/dev/null; then xdg-open "$url"; else open "$url"; fi
fi
if (( ${#children[@]} )); then
  echo "この端末を開いたままにしてください。終了するには Ctrl+C を押します。"
  wait -n
fi
