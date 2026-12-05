# ezaのツリー表示
export def --wrapped lt [
  path: path = '.',
  --level (-l): int = 2, # ツリー表示のレベル
  ...options: string # ezaのオプション
] {
  ^eza --tree --level $level --classify --sort=type --icons=always --ignore-glob="node_modules*" ...$options $path
}
