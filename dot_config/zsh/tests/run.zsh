# zsh の設定のテストを実行する
#
#   zsh ~/.config/zsh/tests/run.zsh                 すべて
#   zsh ~/.config/zsh/tests/run.zsh zshrc           zshrc.test.zsh だけ
#   TEST_FILTER=補完 zsh ~/.config/zsh/tests/run.zsh  名前に「補完」を含むものだけ
#
# *.test.zsh の中の test::* という関数を、1つずつサブシェルと専用の一時ディレクトリで実行する
# 実際の HOME の設定は読み取るだけで、書き換えない

emulate zsh
zmodload zsh/zpty zsh/zselect || exit 1

# git のフックなどから実行すると GIT_DIR などが設定されていて、一時的なリポジトリへの操作が
# 実際のリポジトリに対して行われてしまうので、すべて消す
unset -m 'GIT_*'

typeset -g TESTS_DIR=${${(%):-%x}:A:h}
typeset -g TESTS_TMP=$(mktemp -d "${TMPDIR:-/tmp}/zsh-tests.XXXXXX")
[[ -d $TESTS_TMP ]] || exit 1
TESTS_TMP=${TESTS_TMP:A}

# 自分が作った一時ディレクトリだけを消す
function cleanup {
  [[ ${TESTS_TMP:t} == zsh-tests.* && -d $TESTS_TMP ]] && rm -rf -- "$TESTS_TMP"
}
trap cleanup EXIT
trap 'exit 130' INT TERM

source $TESTS_DIR/helper.zsh

typeset -ga files
if (( $# )); then
  files=($TESTS_DIR/${^@}.test.zsh)
else
  files=($TESTS_DIR/*.test.zsh(N))
fi

typeset -g INDENT=$'\n        '
typeset -gi passed=0 failed=0 skipped=0 result=0
for file in $files; do
  print -r -- "${file:t}"
  unfunction -m 'test::*'
  if ! source $file; then
    print -r -- "  NG    読み込めない: $file"
    (( ++failed ))
    continue
  fi

  for test_name in ${(ok)functions[(I)test::*${TEST_FILTER}*]}; do
    TEST_HOME=$TESTS_TMP/home.$(( passed + failed + skipped ))
    message=$( { setup_home && $test_name } 2>&1 )
    result=$?
    case $result in
      0) (( ++passed ));  print -r -- "  ok    ${test_name#test::}" ;;
      $SKIPPED) (( ++skipped )); print -r -- "  skip  ${test_name#test::}（$message）" ;;
      *) (( ++failed ));  print -r -- "  NG    ${test_name#test::}"
         print -r -- "        ${message//$'\n'/$INDENT}" ;;
    esac
  done
done

print
print -r -- "成功 $passed、失敗 $failed、スキップ $skipped"
# 1件も実行しなかったとき（名前の間違いなど）も失敗にする
(( failed == 0 && passed + skipped > 0 ))
