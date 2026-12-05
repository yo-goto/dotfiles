# *.local を公開しない仕組み、ローカル git の除外ルール、chezmoi の設定のテスト
# 実際のリポジトリは読み取るだけで、push の確認は一時的なリポジトリで行う

function require_chezmoi {
  chezmoi_bin=$(mise which chezmoi 2>/dev/null) || chezmoi_bin=$commands[chezmoi]
  [[ -x $chezmoi_bin ]] || skip 'chezmoi がない'
  source_dir=$($chezmoi_bin source-path) || fail 'chezmoi のソースの場所がわからない'
}

# この PC の git の設定（フックや署名など）に左右されない git
function isolated_git {
  GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 git -c user.name=test -c user.email=test@example.com "$@"
}

function 'test::push: block-push が push を止め、何も送らない' {
  require_chezmoi
  local repo=$TEST_HOME/repo remote=$TEST_HOME/remote.git
  isolated_git init -q $repo
  isolated_git init -q --bare $remote
  isolated_git -C $repo commit -q --allow-empty -m test

  # フックがなければ push できる（確認方法が正しいことの確認）
  isolated_git -C $repo push -q $remote HEAD:refs/heads/before || fail 'フックなしで push できない'

  cp $source_dir/.githooks/block-push $repo/.git/hooks/pre-push
  chmod +x $repo/.git/hooks/pre-push
  output=$(isolated_git -C $repo push $remote HEAD:refs/heads/after 2>&1) && fail 'push が止まらない'
  assert_contains "$output" 'push しません'
  assert_equal "$(isolated_git -C $remote for-each-ref --format='%(refname)')" refs/heads/before
}

function 'test::push: ~/.config に block-push があり、リモートがない' {
  require_chezmoi
  [[ -d ~/.config/.git ]] || skip '~/.config にローカル git がない'
  cmp -s $source_dir/.githooks/block-push ~/.config/.git/hooks/pre-push || fail 'pre-push が block-push と違う（chezmoi apply ~/git-setup.sh で配置する）'
  [[ -x ~/.config/.git/hooks/pre-push ]] || fail 'pre-push に実行権限がない'
  assert_equal "$(git -C ~/.config remote)" '' 'リモートが登録されている'
}

# グローバルな core.hooksPath があっても、リポジトリ自身のフックが使われることを確かめる
# 相対パスだと、追加の worktree でフックが見つからない
function assert_uses_own_hooks {
  local repo=$1 hook
  print -r -- $'[core]\n  hooksPath = /nonexistent' > $TEST_HOME/gitconfig
  hook=$(GIT_CONFIG_GLOBAL=$TEST_HOME/gitconfig git -C $repo rev-parse --path-format=absolute --git-path hooks/pre-push)
  assert_equal "$hook" $repo/.git/hooks/pre-push 'ほかの場所のフックが使われる（chezmoi apply ~/git-setup.sh で設定する）'
  assert_equal "$(git -C $repo config --local core.hooksPath)" $repo/.git/hooks 'core.hooksPath が絶対パスではない（chezmoi apply ~/git-setup.sh で設定する）'
}

function 'test::push: グローバルな core.hooksPath があっても、~/.config のフックが使われる' {
  [[ -d ~/.config/.git ]] || skip '~/.config にローカル git がない'
  assert_uses_own_hooks ~/.config
}

function 'test::push: グローバルな core.hooksPath があっても、chezmoi のソースのフックが使われる' {
  require_chezmoi
  assert_uses_own_hooks $source_dir
  cmp -s $source_dir/.githooks/pre-push $source_dir/.git/hooks/pre-push || fail 'pre-push が .githooks/pre-push と違う（chezmoi apply ~/git-setup.sh で配置する）'
}

function 'test::gitignore: 認証情報と履歴のファイルは記録しない' {
  [[ -d ~/.config/.git ]] || skip '~/.config にローカル git がない'
  local file
  for file in \
    git/credentials gh/hosts.yml codex/auth.json opencode/auth.json mise/age.txt duckdb/stored_secrets/x \
    zsh/.env nushell/.env.local nvim/server.key nvim/server.pem \
    .claude/settings.local.json helix/.claude/settings.local.json \
    nushell/history.txt nushell/history.sqlite3 nushell/history.sqlite3-wal \
    zsh/.zsh_history zsh/.zsh_history.new zsh/.zsh_history.LOCK zsh/..zshenv.local.zsh.swp; do
    # グローバルな gitignore は使わず、~/.config/.gitignore だけで除外されることを確かめる
    git -C ~/.config -c core.excludesFile=/dev/null check-ignore -q --no-index $file || fail "記録対象になる: $file"
  done
}

function 'test::テスト: GIT_DIR が設定されていても、そのリポジトリを書き換えない' {
  require_chezmoi
  # git のフックから実行した場合を再現する。書き換えられても影響がないよう、一時的なリポジトリを指定する
  local repo=$TEST_HOME/other before
  isolated_git init -q $repo
  isolated_git -C $repo commit -q --allow-empty -m original
  before=$(isolated_git -C $repo rev-parse HEAD)

  output=$(GIT_DIR=$repo/.git GIT_WORK_TREE=$repo GIT_INDEX_FILE=$repo/.git/index \
    TEST_FILTER='block-push が push を止め' $ZSH_BIN $TESTS_DIR/run.zsh repository 2>&1)
  exit_code=$?
  assert_equal "$(isolated_git -C $repo rev-parse HEAD)" "$before" "GIT_DIR のリポジトリにコミットされた"
  assert_equal $exit_code 0 "$output"
}

function 'test::chezmoi: *.local と gitleaks のローカル設定がソースに入っていない' {
  require_chezmoi
  local tracked
  tracked=$(git -C $source_dir ls-files) || fail 'ソースのファイルを一覧にできない'
  local -a leaked=(${(M)${(f)tracked}:#(*.local|*.local.*|dot_config/gitleaks/*)})
  assert_equal "$leaked" '' '公開してはいけないファイルが入っている'
}

function 'test::chezmoi: *.local は .chezmoiignore で除外される' {
  require_chezmoi
  local ignore
  ignore=$($chezmoi_bin execute-template < $source_dir/.chezmoiignore) || fail '.chezmoiignore を展開できない'
  local -a lines=(${(f)ignore})
  local pattern
  for pattern in '**/*.local' '**/*.local.*' '.config/gitleaks/**'; do
    (( ${lines[(Ie)$pattern]} )) || fail ".chezmoiignore に $pattern がない"
  done
}

function 'test::chezmoi: chezmoi cd の設定は、nu がある PC でだけ出力される' {
  require_chezmoi
  local template=$source_dir/.chezmoi.toml.tmpl without_nu with_nu
  without_nu=$(PATH=/usr/bin:/bin $chezmoi_bin execute-template --init < $template) || fail 'テンプレートを展開できない'
  assert_not_contains "$without_nu" '[cd]'

  fake_nu
  with_nu=$(PATH=$TEST_HOME/.local/bin:/usr/bin:/bin $chezmoi_bin execute-template --init < $template) || fail 'テンプレートを展開できない'
  assert_contains "$with_nu" $'[cd]\ncommand = "nu"'
}
