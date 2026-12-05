# PATH・環境変数、シェルの設定

ログインシェルは zsh、対話はふだん nushell（`INTERACTIVE_SHELL=zsh` なら zsh）。PATH と共通の環境変数は zsh 側で一元管理し、nushell は zsh から引き継ぐ。Claude Code などのツールが実行する `zsh -c` にも同じ環境を渡すため。

## 書く場所

| 追加・変更したいもの | 書く場所 |
| --- | --- |
| 全 PC 共通の PATH のディレクトリ | `~/.config/zsh/.zshenv` の `_user_path` 配列（優先するものほど上に） |
| 全 PC 共通の環境変数 | `~/.config/zsh/.zshenv` |
| 公開できない情報などを含む・その PC だけの環境変数と PATH | `~/.config/zsh/.zshenv.local.zsh`（PATH は `_user_path+=(...)`）。chezmoi では管理しない |
| nushell だけの設定（プロンプト、キーバインド、エイリアス、関数、補完） | `~/.config/nushell/` |
| 公開できない情報などを含む・その PC だけの nushell の alias・関数 | `~/.config/nushell/autoload/<名前>.local.nu`。chezmoi では管理しない |
| zsh を対話で使うときの設定（エイリアス・関数は除く） | `~/.config/zsh/.zshrc` の `exec nu` より後 |
| 公開できない情報などを含む・その PC だけの zsh の alias・関数 | `~/.config/zsh/.zshrc.local.zsh`。chezmoi では管理しない |

## してはいけないこと

- `~/.config/nushell/env.nu` に PATH や共通の環境変数を書かない。zsh を経由するツールに届かない
- `~/.config/zsh/.zshrc` に PATH や環境変数を書かない。`.zshrc` は対話シェルでしか読まれず、すぐ nu に切り替わる
- 対話で使うエイリアス・関数を `.zshrc` に書かない。nushell 側だけで管理する（起動処理用の `zshrc::*` は可。`function 名前 { ... }` の形で書き、最後に消す）
- zsh の設定で `readonly` を使わない（読み直すとエラーになる）。ツールの初期化と `*.local` を関数の中で読まない（`typeset` した変数が消える）
- `~/.zshenv`（`~` 直下）には `ZDOTDIR` の設定以外を書かない
- `~/.zprofile`・`~/.zshrc` を作らない。`ZDOTDIR` があるため zsh は読まない
- bash の設定は `~/.bash_profile`（PATH を zsh から借りるだけ）以外に作らない
- `$HOME` 以下のパスを `/Users/<ユーザー名>` のように直接書かない（公開される・PC ごとに違う）

## インストーラが設定を書き足したとき

rustup、deno などのインストーラは `~/.zshenv`・`~/.zshrc`・`~/.bashrc`・`~/.profile` などに PATH の設定を書き足すことがある。見つけたら、PATH は `_user_path` に移し、書き足された行・ファイルは消す。新しいターミナルで「〜は読まれない」と警告が出たら、これが起きている。

## 変更した後

- `chezmoi re-add <file>` でソースに取り込む
- 確認: `zsh -c 'command -v <コマンド>'` で見つかること
- zsh の設定・`~/.config/.gitignore`・`.githooks/block-push`・`run_onchange_after_git-setup.sh.tmpl`・`.chezmoiignore`・`.chezmoi.toml.tmpl` を変えたら、`zsh ~/.config/zsh/tests/run.zsh` が通ることを確認する。動作を変えたら、テストも直す
- 反映には新しいターミナルを開く。Claude Code は新しいセッションを始める（SessionStart フックが `~/.zshenv` を読み込む）

詳細: [シェルの構成](../../docs/shell.md)
