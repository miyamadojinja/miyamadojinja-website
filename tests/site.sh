#!/usr/bin/env bash
set -euo pipefail

for script in tools/*.sh; do
  bash -n "$script"
done

# 前回の生成物が残っていても欠落を検出できるようにする。
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
hugo -s site -d "$out"

for file in index.html events/index.html juyohin/index.html blog/index.html admin/index.html admin/config.yml; do
  if [[ ! -s "$out/$file" ]]; then
    echo "生成されたファイルが空か、見つかりません: $file" >&2
    exit 1
  fi
done
