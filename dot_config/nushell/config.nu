# config.nu: env.nu の後に読み込まれる。設定の上書き・コマンド定義・起動時の処理
# https://www.nushell.sh/book/configuration.html

source conf.d/index.nu
source completions/index.nu

$env.config.show_banner = false
$env.config.rm = { always_trash: true }
$env.config.buffer_editor = "hx"
$env.config.edit_mode = 'vi'
$env.config.cursor_shape = {
  emacs: underscore
  vi_insert: blink_line
  vi_normal: blink_block
}

$env.config.keybindings = [
  {
    # fzf で履歴を検索する
    # https://github.com/nushell/nushell/issues/1616#issuecomment-2124777413
    name: fzf_history
    modifier: CONTROL
    keycode: Char_r
    mode: [emacs, vi_normal, vi_insert]
    event: [
      {
        send: ExecuteHostCommand
        cmd: "commandline edit --insert (
            history
            | get command
            | reverse
            | uniq
            | str join (char -i 0)
            | fzf --scheme=history
                --read0
                --layout=reverse
                --height=40%
                --bind 'ctrl-/:change-preview-window(right,70%|right)'
                --preview='echo -n {} | nu --stdin -c \'nu-highlight\''
            | decode utf-8
            | str trim
          )"
      }
    ]
  }
]

# 関数の読み込み
use functions/ *
