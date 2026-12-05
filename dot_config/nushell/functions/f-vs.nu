# vscodeのラッパー
export def --wrapped vs [
  p: path = '.', # パス
  --insider (-i), # insider版を使うか
  ...options: string, # その他の引数
] {
  if $insider {
    ^code-insiders ...$options $p
  } else {
    ^code ...$options $p
  }
}
