# 制限付きの PC（machine = restricted）で作業するとき

`chezmoi data | grep machine` が `restricted` のときに守る。

- 公開できない情報（個人のもの以外のメールアドレス、非公開のドメイン、非公開のツール名、その PC のユーザー名・ホスト名、その PC だけの環境変数）は、chezmoi が管理するファイル・コミットメッセージ・`docs/` に書かない。`*.local` に書く
- `*.local` はどのリポジトリにも入れない。`~/.config` にローカル git を作るなら、`.gitignore` の末尾で `*.local` と `*.local.*` を除外する
- 制限付きの PC は非公開ノートを取り込まない。`docs/local/` があれば手で渡されたコピーなので、公開リポジトリ・中継リポジトリに入れない
- [docs.md](docs.md) で `docs/local/` に書くもの（計画、作業記録、調査メモ、棚卸しの結果）は、制限付きの PC では `~/dotfiles-integration/` に書く。どのリポジトリにも入れない
- 共通にできる知見は、公開できない情報を除いてから `docs/` に書き、中継リポジトリ経由で送る
- `chezmoi update` は署名を検証して取り込むだけ（apply しない）。`chezmoi diff` で確認してから apply する。署名の検証で止まったら取り込まず、ユーザーに知らせる
- 変更を送るときは `chezmoi re-add <ファイル>` と `chezmoi git -- add -p` を使う。引数なしの `re-add` と `commit -a` は使わない（ツールが管理対象のファイルに書き込んだ公開できない値まで取り込むため）
- 中継リポジトリに送ったものは、ブランチを消しても GitHub に残る。pre-push で止まったら、検出された箇所を除いてから送り直す。`--no-verify` と `DOTFILES_ALLOW_BINARY=1` を使うのは、ユーザーが中身を確認したときだけ
- dotfiles のリポジトリでコミットする前に、次が揃っていることを確認する。揃っていなければコミットしない
  - `chezmoi git -- config user.email` が個人の noreply アドレス
  - `chezmoi git -- config core.hooksPath` が `<chezmoi source-path の結果>/.git/hooks`（絶対パス）。`.git/hooks`（相対パス）なら `chezmoi apply ~/git-setup.sh` で直す
  - `~/.config/gitleaks/local.toml` がある
- 統合作業中（`~/dotfiles-integration/` がある間）:
  - `chezmoi apply` は、ユーザーが確認したツールだけをパスを指定して行う。パスなしの `chezmoi apply`・`chezmoi update`・`chezmoi init --apply` はしない
  - `run_*` のスクリプトは target 名も指定しないと実行されない（例: `chezmoi apply ~/.config/git ~/git-setup.sh`）
  - 既存の設定ファイルは消さない。移したものは `.bak` を付けて残す

詳細: [制限付きの PC からの変更の反映](../../docs/local/restricted-pc.md#制限付きの-pc-のセットアップ)
