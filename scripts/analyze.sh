#!/usr/bin/env bash
# 静的解析 (標準の lint と local_package/my_lints の設計規約)。
#
# flutter analyze と、ディレクトリを渡す dart analyze は、my_lints の結果を待たずに
# 終わって違反を見逃す (dart-lang/sdk#64208, #64023)。ファイルを 1 つずつ渡すこと。
#
# 使い方:
#   scripts/analyze.sh [パッケージのパス...]   省略時は全パッケージ
#   scripts/analyze.sh --self-test             my_lints が違反を検出できるかを確かめる
set -euo pipefail

cd "$(dirname "$0")/.."

all_packages=(
  .
  local_package/my_manga_editor_data
  local_package/my_manga_editor_common
  local_package/my_lints
)

analyze() (
  cd "$1"
  files=()
  while IFS= read -r file; do
    [ -f "$file" ] && files+=("$file")
  done < <(git ls-files --cached --others --exclude-standard -- 'lib/*.dart' 'test/*.dart' | sort -u)
  dart analyze --fatal-infos "${files[@]}"
)

self_test() {
  local app_probe=lib/feature/auth/view/my_lints_probe.dart
  local data_probe=local_package/my_manga_editor_data/lib/model/my_lints_probe.dart
  trap "rm -f '$app_probe' '$data_probe'" EXIT
  echo "import 'package:my_manga_editor_data/repository/auth_repository.dart';" >"$app_probe"
  echo "import 'package:my_manga_editor_data/repository/auth_repository.dart';" >"$data_probe"

  local package output
  for package in . local_package/my_manga_editor_data; do
    output=$(analyze "$package" 2>&1) || true
    if ! grep -q 'my_lints_probe.dart.*layer_dependency' <<<"$output"; then
      echo "my_lints が違反を検出できませんでした ($package):" >&2
      echo "$output" >&2
      return 1
    fi
    echo "ok: $package"
  done
}

if [ "${1:-}" = "--self-test" ]; then
  self_test
  exit
fi

packages=("$@")
[ $# -gt 0 ] || packages=("${all_packages[@]}")

failed=0
for package in "${packages[@]}"; do
  echo "== $package"
  analyze "$package" || failed=1
done
exit "$failed"
