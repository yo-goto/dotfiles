# .zshenv・.zprofile のテスト

function 'test::共通の環境変数が設定される' {
  run_zsh -c 'print -r -- "$ZDOTDIR|$XDG_CONFIG_HOME|$EDITOR"'
  assert_equal "$output" "$TEST_HOME/.config/zsh|$TEST_HOME/.config|hx"
}

function 'test::.zshenv.local.zsh がなくてもエラーにならない' {
  mv $TEST_HOME/.config/zsh/.zshenv.local.zsh $TEST_HOME/unused
  run_zsh -c 'print ok'
  assert_equal "$output" ok
  assert_equal $exit_code 0
}

function 'test::.zshenv.local.zsh で環境変数を上書きできる' {
  write_zshenv_local 'export EDITOR=local-editor'
  run_zsh -c 'print -r -- $EDITOR'
  assert_equal "$output" local-editor
}

function 'test::.zshenv.local.zsh の typeset した変数が残る' {
  write_zshenv_local 'typeset -A local_map=(key value)'
  run_zsh -c 'print -r -- $local_map[key]'
  assert_equal "$output" value
}

function 'test::PATH は _user_path の順に並び、ないディレクトリは入らない' {
  mkdir -p $TEST_HOME/go/bin $TEST_HOME/.local/share/mise/shims
  run_zsh -c 'print -r -- ${(j.:.)path}'
  assert_equal "$output" "$TEST_HOME/.local/share/mise/shims:$TEST_HOME/go/bin:$TEST_HOME/.local/bin:/usr/bin:/bin"
}

function 'test::PATH の先頭と末尾に .zshenv.local.zsh から足せる' {
  mkdir -p $TEST_HOME/{first,last}
  write_zshenv_local '_user_path=($HOME/first $_user_path)
_user_path+=($HOME/last)'
  run_zsh -c 'print -r -- ${(j.:.)path}'
  assert_equal "$output" "$TEST_HOME/first:$TEST_HOME/.local/bin:$TEST_HOME/last:/usr/bin:/bin"
}

function 'test::読み直してもエラーにならず、PATH が変わらない' {
  run_zsh -c 'before=$PATH; source ~/.zshenv; source ~/.zshenv; [[ $PATH == $before ]] && print same'
  assert_equal "$output" same
}

function 'test::ログインシェルでも _user_path がシステムのパスより優先される' {
  [[ -x /usr/libexec/path_helper ]] || skip 'path_helper がない'
  run_zsh -lc 'print -r -- $path[1]'
  assert_equal "$output" "$TEST_HOME/.local/bin"
}
