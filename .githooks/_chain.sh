# グローバルに設定された core.hooksPath のフックも実行する（各フックから読み込む）
# dotfiles のリポジトリでは core.hooksPath を自身の .git/hooks（絶対パス）にしているため、そのままでは実行されない
run_global_hook() {
  # 相手のフックがリポジトリのフックを呼び返す作りの場合に、無限に呼び合わないようにする
  [ -n "${DOTFILES_HOOK_CHAINED:-}" ] && return 0
  _dir=$(git config --global --path core.hooksPath 2>/dev/null || git config --system --path core.hooksPath 2>/dev/null || true)
  [ -n "$_dir" ] || return 0
  _hook="$_dir/$1"
  shift
  [ -x "$_hook" ] || return 0
  DOTFILES_HOOK_CHAINED=1 "$_hook" "$@"
}
