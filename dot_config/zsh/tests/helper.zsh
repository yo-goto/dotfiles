# テスト用の関数（run.zsh が読み込む）

typeset -g ZSH_BIN=/bin/zsh             # ログインシェルと同じ zsh
typeset -g CONFIG_DIR=${TESTS_DIR:h}    # テストする設定（~/.config/zsh）
typeset -gi SKIPPED=77
typeset -gi TIMEOUT=10                  # 対話シェルが終わるのを待つ秒数

# ---- 結果 ----

function fail {
  print -ru2 -- "$1"
  exit 1
}

function skip {
  print -r -- "$1"
  exit $SKIPPED
}

function assert_equal {
  [[ $1 == "$2" ]] || fail "${3:-値が違う}"$'\n'"期待: $2"$'\n'"実際: $1"
}

function assert_contains {
  [[ $1 == *"$2"* ]] || fail "「$2」が含まれていない"$'\n'"実際: $1"
}

function assert_not_contains {
  [[ $1 != *"$2"* ]] || fail "「$2」が含まれている"$'\n'"実際: $1"
}

# ---- 一時的な HOME ----

# 設定をコピーした HOME を作る。この PC の *.local.zsh はコピーしない
function setup_home {
  mkdir -p $TEST_HOME/.config/zsh $TEST_HOME/.local/bin || return 1
  cp ~/.zshenv $TEST_HOME/.zshenv || return 1
  cp $CONFIG_DIR/.zshenv $CONFIG_DIR/.zprofile $CONFIG_DIR/.zshrc $TEST_HOME/.config/zsh/ || return 1
  # Homebrew の代わりに一時的なディレクトリを使い、PC に入っているツール（nu など）を PATH から外す
  write_zshenv_local 'export HOMEBREW_PATH=$HOME/homebrew
_user_path=(${(M)_user_path:#$HOME/*})'
}

# 内容は上書きせずに追記する
function write_zshenv_local {
  print -r -- "$1" >> $TEST_HOME/.config/zsh/.zshenv.local.zsh
}

function write_zshrc_local {
  print -r -- "$1" >> $TEST_HOME/.config/zsh/.zshrc.local.zsh
}

# 偽のコマンドを置く: fake_command <名前> <sh のコード>
function fake_command {
  print -r -- $'#!/bin/sh\n'"$2" > $TEST_HOME/.local/bin/$1
  chmod +x $TEST_HOME/.local/bin/$1
}

# 起動されたことを result に記録する、偽の nu を置く
function fake_nu {
  fake_command nu 'echo nu > "$HOME/result"'
}

# ---- zsh の起動 ----

# 対話ではない zsh を起動する: run_zsh [変数=値 ...] <zsh の引数 ...>
# 結果は output（標準出力とエラー出力）と exit_code に入る
function run_zsh {
  local -a env_args
  while [[ $1 == [A-Z]*=* ]]; do env_args+=("$1"); shift; done
  output=$(env -i HOME=$TEST_HOME PATH=/usr/bin:/bin LANG=en_US.UTF-8 $env_args $ZSH_BIN "$@" 2>&1 </dev/null)
  exit_code=$?
}

# 擬似端末で zsh を起動し、終わるまで待つ: run_in_pty [変数=値 ...] <zsh の引数 ...>
# 結果は output（$HOME/result の内容）と errors（エラー出力）に入る
function run_in_pty {
  local -a env_args
  local chunk
  local -F deadline
  while [[ $1 == [A-Z]*=* ]]; do env_args+=("$1"); shift; done
  local -a command=(env -i HOME=$TEST_HOME PATH=/usr/bin:/bin LANG=en_US.UTF-8 TERM=dumb $env_args $ZSH_BIN "$@")

  local -F SECONDS=0
  # -b: 改行のない出力（入力を待つ確認など）でも、読み取りで止まらないようにする
  zpty -b test_pty "${(j: :)${(@q)command}} 2>${(q)TEST_HOME}/errors"
  while true; do
    # 画面への出力を読み捨てる（溜まると zsh が止まる）
    while zpty -r -t test_pty chunk; do :; done
    zpty -t test_pty || break
    if (( SECONDS > TIMEOUT )); then
      zpty -d test_pty
      fail "$TIMEOUT 秒以内に終わらない（入力待ちになっている可能性がある）"$'\n'"$(<$TEST_HOME/errors)"
    fi
    zselect -t 2
  done
  zpty -d test_pty 2>/dev/null

  output= errors=
  [[ -r $TEST_HOME/result ]] && output=$(<$TEST_HOME/result)
  [[ -r $TEST_HOME/errors ]] && errors=$(<$TEST_HOME/errors)
  return 0
}

# 対話シェルを起動し、プロンプトが出る直前にコードを実行して終わる
# run_interactive [変数=値 ...] <実行するコード>（出力は output に入る）
# nu に切り替わったときは、コードは実行されず、output は fake_nu が記録した nu になる
function run_interactive {
  write_zshrc_local "function run_probe {
  { ${@[-1]} } > \$HOME/result
  exit
}
precmd_functions+=(run_probe)"
  run_in_pty "${@[1,-2]}" -i
}
