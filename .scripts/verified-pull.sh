#!/bin/sh
# 公開リポジトリの main を取り込む。取り込むコミットがすべて信頼できる鍵（.allowed_signers）で署名されていなければ中止する
# chezmoi update から呼ばれる（.chezmoi.toml.tmpl の [update]）。chezmoi のソースのディレクトリで実行される
set -eu
branch=$(git symbolic-ref --short HEAD)
if [ "$branch" != "main" ]; then
  echo "verified-pull: main で実行してください（今のブランチ: ${branch}）" >&2
  exit 1
fi
git fetch origin main
new=$(git rev-list HEAD..FETCH_HEAD)
if [ -z "$new" ]; then
  echo "verified-pull: 新しいコミットはありません"
  exit 0
fi
for c in $new; do
  if ! git -c gpg.ssh.allowedSignersFile="$(pwd)/.allowed_signers" verify-commit "$c" >/dev/null 2>&1; then
    echo "verified-pull: 署名を検証できないコミットがあるため、取り込みを中止しました: $(git log -1 --format='%h %an %s' "$c")" >&2
    exit 1
  fi
done
git merge --ff-only FETCH_HEAD
