#!/usr/bin/env bash
# Stop hook: 未コミットの .dart の変更があるパッケージを flutter analyze し、
# 問題が残っていれば exit 2 で Claude を作業に戻す (stderr が Claude に渡る)。
set -u

input=$(cat)

# 差し戻しは 1 回まで。直せない問題やユーザーへの質問で止まれなくなるのを防ぐ
[ "$(jq -r '.stop_hook_active // false' <<<"$input")" = "true" ] && exit 0

cd "$(jq -r '.cwd // "."' <<<"$input")" 2>/dev/null || exit 0
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root" || exit 0
command -v flutter >/dev/null 2>&1 || exit 0

changed=$(
  {
    git -c core.quotepath=false diff --name-only --no-renames HEAD
    git -c core.quotepath=false ls-files --others --exclude-standard
  } 2>/dev/null | grep '\.dart$'
)
[ -n "$changed" ] || exit 0

packages=()
for package in my_manga_editor_data my_manga_editor_common; do
  if grep -q "^local_package/$package/" <<<"$changed"; then
    packages+=("local_package/$package")
  fi
done
# ルートは local_package に依存しているので、どこを変えても確認する
packages+=(".")

failed=0
for package in "${packages[@]}"; do
  # pub get していない worktree では全ての import がエラーになるため飛ばす
  [ -f "$package/.dart_tool/package_config.json" ] || continue
  if ! output=$(cd "$package" && flutter analyze --no-pub 2>&1); then
    failed=1
    {
      echo "flutter analyze に失敗しました ($package):"
      tail -n 40 <<<"$output"
    } >&2
  fi
done

if [ "$failed" -eq 1 ]; then
  echo "このセッションで変えたファイルが原因なら直してください。変えていないファイルのエラーは直さず、ユーザーに報告するだけにします。生成ファイルが古い場合は build_runner を実行します (.claude/rules/code-generation.md)。" >&2
  exit 2
fi
exit 0
