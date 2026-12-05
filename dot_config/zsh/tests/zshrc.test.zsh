# .zshrc のテスト

# ---- nushell への切り替え ----

function 'test::切り替え: 既定では nu になる' {
  fake_nu
  run_interactive 'print zsh'
  assert_equal "$output" nu
}

function 'test::切り替え: INTERACTIVE_SHELL=nu なら nu になる' {
  fake_nu
  run_interactive INTERACTIVE_SHELL=nu 'print zsh'
  assert_equal "$output" nu
}

function 'test::切り替え: INTERACTIVE_SHELL=zsh なら zsh のまま' {
  fake_nu
  run_interactive INTERACTIVE_SHELL=zsh 'print zsh'
  assert_equal "$output" zsh
}

function 'test::切り替え: .zshenv.local.zsh の INTERACTIVE_SHELL=zsh でも zsh のまま' {
  fake_nu
  write_zshenv_local 'export INTERACTIVE_SHELL=zsh'
  run_interactive 'print zsh'
  assert_equal "$output" zsh
}

function 'test::切り替え: nu の中から起動したら zsh のまま' {
  fake_nu
  run_interactive NU_VERSION=0.0.0 'print zsh'
  assert_equal "$output" zsh
}

function 'test::切り替え: nu がなければ zsh のまま' {
  run_interactive 'print zsh'
  assert_equal "$output" zsh
}

function 'test::切り替え: zsh -i -c ではコマンドを実行し、対話用の設定を読まない' {
  fake_nu
  touch $TEST_HOME/.bashrc
  write_zshrc_local 'local_loaded=1'
  run_in_pty -i -c 'print -r -- "ran loaded=${+local_loaded}" > $HOME/result'
  assert_equal "$output" 'ran loaded=0'
  assert_not_contains "$errors" warning
}

# ---- 読まれないファイルの警告 ----

function 'test::警告: 読まれないファイルがあれば、nu に切り替える前に警告する' {
  fake_nu
  touch $TEST_HOME/{.bashrc,.zprofile}
  run_interactive 'print zsh'
  assert_equal "$output" nu
  assert_contains "$errors" "warning: $TEST_HOME/.bashrc"
  assert_contains "$errors" "warning: $TEST_HOME/.zprofile"
  assert_not_contains "$errors" "warning: $TEST_HOME/.profile"
}

function 'test::警告: 読まれないファイルがなければ警告しない' {
  run_interactive 'print zsh'
  assert_equal "$output" zsh
  assert_not_contains "$errors" warning
}

# ---- 対話用の設定 ----

function 'test::対話: 履歴と vi モードが設定される' {
  run_interactive 'print -r -- "$HISTSIZE $SAVEHIST $options[sharehistory] $(bindkey -lL main)"'
  assert_equal "$output" '100000 100000 on bindkey -A viins main'
}

function 'test::対話: 起動用の関数と定数が残らない' {
  run_interactive 'print -r -- "[${(k)functions[(I)zshrc::*]}${(k)parameters[(I)ZSHRC_*]}]"'
  assert_equal "$output" '[]'
}

function 'test::対話: .zshrc.local.zsh の typeset した変数が残る' {
  write_zshrc_local 'typeset -A local_map=(key value)'
  run_interactive 'print -r -- $local_map[key]'
  assert_equal "$output" value
}

function 'test::対話: .zshrc を読み直してもエラーにならない' {
  # 2回目は .zshrc.local.zsh を読まない（読み直しが繰り返されるため）
  write_zshrc_local 'if (( ! ${+reloaded} )); then reloaded=1; source $ZDOTDIR/.zshrc; reload_status=$?; fi'
  run_interactive 'print -r -- "reload=$reload_status"'
  assert_equal "$output" 'reload=0'
  assert_not_contains "$errors" read-only
  assert_not_contains "$errors" 'not found'
}

# ---- ツールの初期化 ----

function 'test::ツール: 入っているものだけ、決まった順に初期化する' {
  local tool
  for tool in starship zoxide fzf; do
    fake_command $tool "echo 'tool_log+=(\"$tool '\"\$*\"'\")'"
  done
  run_interactive 'print -r -- ${(j:, :)tool_log}'
  assert_equal "$output" 'fzf --zsh, zoxide init zsh, starship init zsh'
  assert_not_contains "$errors" 'not found'
}

function 'test::ツール: 初期化で typeset した変数が残る' {
  fake_command zoxide "echo 'typeset -A tool_map=(key value)'"
  run_interactive 'print -r -- $tool_map[key]'
  assert_equal "$output" value
}

# ---- 補完 ----

# 偽の Homebrew に補完の定義を置く
function setup_completion_dir {
  completion_dir=$TEST_HOME/homebrew/share/zsh/site-functions
  mkdir -p $completion_dir
  chmod 755 $TEST_HOME/homebrew/share/zsh $completion_dir
  print -r -- '#compdef brewed-tool' > $completion_dir/_brewed_tool
}

function 'test::補完: Homebrew の補完も読み、キャッシュを作る' {
  setup_completion_dir
  run_interactive 'print -r -- "${_comps[brewed-tool]} git=${+_comps[git]}"'
  assert_equal "$output" '_brewed_tool git=1'
  [[ -s $TEST_HOME/.cache/zsh/zcompdump ]] || fail '補完のキャッシュがない'
}

function 'test::補完: 安全でないディレクトリは、確認を出さずに読み飛ばす' {
  setup_completion_dir
  chmod 777 $completion_dir
  run_interactive 'print -r -- "brewed=${+_comps[brewed-tool]} git=${+_comps[git]}"'
  assert_equal "$output" 'brewed=0 git=1'
}
