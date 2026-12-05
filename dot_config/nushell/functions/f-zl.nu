export def --wrapped zrx [
  commands: string, # zellij run で実行するコマンド
  ...args # zellij run へのフラグ
] {
  ^zellij run --name $commands ...$args -- nu -c $commands --config $nu.config-path --env-config $nu.env-path
}

export def --wrapped zr [...args] {
  let cmd = ($args | str join " ")
  ^zellij run --name $cmd -- nu -c $cmd --config $nu.config-path --env-config $nu.env-path
}
export def --wrapped zrf [...args] {
  let cmd = ($args | str join " ")
  ^zellij run --name $cmd --floating -- nu -c $cmd --config $nu.config-path --env-config $nu.env-path
}
export def --wrapped zri [...args] {
  let cmd = ($args | str join " ")
  ^zellij run --name $cmd --in-place -- nu -c $cmd --config $nu.config-path --env-config $nu.env-path}
export def --wrapped ze [...args] {
  ^zellij edit ...$args 
}
export def --wrapped zef [...args] {
  ^zellij edit --floating ...$args
}
export def --wrapped zei [...args] {
  ^zellij edit --in-place ...$args
}
export def --wrapped zpipe [...args] { 
  if ($args | is-not-empty) {
    ^zellij pipe -p ...$args
  } else {
    ^zellij pipe
  }
}
