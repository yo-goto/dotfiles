# シェルの構成（zsh と nushell）

ログインシェルは zsh、対話で使うのはふだんは nushell。zsh は環境（PATH・環境変数）を用意する役、nushell は操作する画面の役に分ける。対話でも zsh を使いたいときは、zsh のまま使える（[対話で zsh を使う](#対話で-zsh-を使う)）。


## 方針

- **ログインシェル（`$SHELL`）は zsh のまま**にする。Claude Code・エディタ・GUI アプリなど、`$SHELL -c '...'` で POSIX 系のシェルを前提にコマンドを実行するツールがそのまま動く
- **PATH と環境変数は zsh 側で一元管理する**。全 PC 共通のものは `~/.config/zsh/.zshenv` に、その PC だけのものは `.zshenv` が読み込む `.zshenv.local.zsh` に書く（[`.zshenv` の分け方](#zshenv-の分け方)）。`.zshenv` はログイン・対話・`zsh -c` のどの起動でも読まれるため、ツールから呼ばれる zsh にも同じ環境が渡る
- **zsh の設定は `~/.config/zsh/` に置く**（`ZDOTDIR`）。`~` に残すのは、`ZDOTDIR` を設定するだけの `~/.zshenv`
- **nushell は zsh から起動して環境を引き継ぐ**。`env.nu` には nushell 固有の設定だけを書き、PATH は重複を取り除くだけにする

## 起動の流れ

```mermaid
flowchart TD
  T["ターミナル（Ghostty / Alacritty）"] --> Z["zsh（ログインシェル）"]
  Z --> H["~/.zshenv<br/>ZDOTDIR を設定"]
  H --> E["~/.config/zsh/.zshenv<br/>PATH・環境変数"]
  E --> P[".zprofile<br/>PATH の順序を戻す"]
  P --> R{".zshrc"}
  R -->|"既定"| N["nushell<br/>env.nu → config.nu"]
  R -->|"INTERACTIVE_SHELL=zsh など"| ZI["zsh の対話設定<br/>（.zshrc の後半）"]
  N --> ZJ["zellij（default_shell は nu）"]

  C["Claude Code などのツール"] --> ZC["zsh -c '...'"]
  ZC --> H
```

## ファイルの役割

| ファイル | 読まれるとき | 中身 |
| --- | --- | --- |
| `~/.zshenv` | すべての zsh | `ZDOTDIR=~/.config/zsh` を設定し、`$ZDOTDIR/.zshenv` を読み込む |
| `~/.config/zsh/.zshenv` | すべての zsh | 全 PC 共通の環境変数（`XDG_CONFIG_HOME`、`EDITOR` など）と PATH。`.zshenv.local.zsh` も読み込む |
| `~/.config/zsh/.zshenv.local.zsh` | すべての zsh（あれば） | 公開できない情報などを含む、その PC だけの環境変数と PATH。chezmoi では管理しない |
| `~/.config/zsh/.zprofile` | ログインシェル | PATH の順序を `.zshenv` で決めたものに戻す（下記） |
| `~/.config/zsh/.zshrc` | 対話シェル | 条件を満たせば `exec nu`。満たさなければ zsh の対話用の設定（履歴、補完、vi モード、starship など） |
| `~/.config/zsh/.zshrc.local.zsh` | zsh を対話で使うとき（あれば） | 公開できない情報などを含む、その PC だけの zsh の alias・関数。chezmoi では管理しない |
| `~/.bash_profile` | bash のログインシェル | PATH を zsh から借りる（bash は普段使わない） |
| `~/.config/nushell/env.nu` | nushell の起動時 | プロンプト（starship）、`NU_LIB_DIRS` など nushell 固有の設定 |
| `~/.config/nushell/config.nu` | nushell の起動時（`env.nu` の後） | キーバインド、エイリアス、補完、関数 |
| `~/.config/nushell/autoload/*.local.nu` | nushell の対話起動時（`config.nu` の後、あれば） | 公開できない情報などを含む、その PC だけの alias・関数・環境変数。chezmoi では管理しない |

### `~/.config/zsh` に置く仕組み

zsh は最初に `~/.zshenv` を読み、そこで `ZDOTDIR` が設定されると、以降の `.zprofile`・`.zshrc` を `$ZDOTDIR` から読む。`~/.zshenv` 自体は `ZDOTDIR` を決める前に読まれるので `~` から動かせない。

- `ZDOTDIR` は export されるので、子プロセスの zsh は `~/.zshenv` を経由せず `$ZDOTDIR/.zshenv` を直接読む
- 履歴（`.zsh_history`）と Terminal.app のセッション（`.zsh_sessions/`）も `~/.config/zsh/` に作られる。どちらも chezmoi・git の管理対象から除外している
- `.bash_profile` は bash の仕様で `~` にしか置けない

### `.zshenv` の分け方

| ファイル | 書くもの | 管理 |
| --- | --- | --- |
| `.zshenv` | 全 PC 共通のもの | chezmoi（公開） |
| `.zshenv.local.zsh` | その PC だけのもの、公開できない情報 | chezmoi では管理しない。制限なしの PC では `~/.config` のローカル git に記録する |

- `.zshenv` は途中で `.zshenv.local.zsh` を読み、最後に PATH を確定する。同じ環境変数は `.zshenv.local.zsh` のほうが優先される
- トークンやパスワードは `.zshenv.local.zsh` にも直接書かない（ローカル git の履歴に残る）
- ローカル git の履歴は同じディスクにあり、バックアップにはならない。PC を移行するときは手でコピーする

### `*.local.zsh` の名前

その PC だけの設定は `.zshenv.local.zsh`・`.zshrc.local.zsh` に書く。`source` で読むので、シバンや実行権限は要らない。末尾を `.zsh` にするのは、拡張子でファイルの種類を決めるエディタでもシンタックスハイライトを効かせるため。

### PATH の書き方

`~/.config/zsh/.zshenv` の `_user_path` 配列に、全 PC 共通のものを優先する順に書く。

- 存在しないディレクトリは `(N-/)` で除外されるので、ツールを入れていない PC でもそのまま使える
- `typeset -U path` で重複は自動で取り除かれる
- その PC だけの、または公開できないディレクトリは、`.zshenv.local.zsh` に書く。`_user_path` を確定する前に読み込まれる
  - 共通のものを優先する（ふつうはこちら）: `_user_path+=(...)`
  - 共通のものより優先する: `_user_path=(... $_user_path)`

### `.zprofile` で順序を戻す理由

macOS では、ログインシェルのとき `.zshenv` の後に `/etc/zprofile` が `path_helper` を実行する。これで `/usr/bin` などのシステムのパスが先頭に並べ替えられ、Homebrew などより優先されてしまう。`.zprofile` で `_user_path` を先頭に置き直して（`.zshenv` で定義した `_prepend_user_path`）、`.zshenv` の順序に戻す。

### nushell に切り替える条件

`.zshrc` は次のすべてを満たすときだけ `exec nu` する。

| 条件 | 理由 |
| --- | --- |
| `$INTERACTIVE_SHELL` が空か `nu` | `zsh` にすると zsh のまま使う |
| `nu` がインストールされている | nu のない PC では zsh のまま使う |
| `$ZSH_EXECUTION_STRING` が空 | エディタなどが `zsh -i -c '...'` で環境を読みに来たときに、コマンドが実行されなくなるのを防ぐ。このときは `.zshrc` の冒頭で `return` し、対話用の設定も読まない |
| `$NU_VERSION` が空 | nu の中で `zsh` と打ったときは zsh のまま使う（nu は子プロセスに `NU_VERSION` を渡す） |

`.zshrc` は対話シェルでしか読まれないので、スクリプトや `zsh -c` では切り替えは起きない。

`zsh -i -c` 以外では、`~` に `.zprofile`・`.zshrc`・`.zlogin`・`.bashrc`・`.profile` があれば警告を出す。`ZDOTDIR` があるためこれらは読まれず、インストーラなどが書き足した設定が黙って無視されるのを防ぐため。

### 対話で zsh を使う

| 使い方 | 方法 |
| --- | --- |
| nu の中で一時的に | `zsh` と打つ。`exit` で nu に戻る |
| 新しいターミナルを zsh で開く | ターミナルの起動コマンドに `INTERACTIVE_SHELL=zsh` を渡す（例: Ghostty の `command = /usr/bin/env INTERACTIVE_SHELL=zsh /bin/zsh -l`） |
| その PC ではいつも zsh | `~/.config/zsh/.zshenv.local.zsh` に `export INTERACTIVE_SHELL=zsh` |

- zsh のまま使うとき、`.zshrc` の後半で対話用の設定を読む。nushell の設定に揃えている（vi モード、`Ctrl-R` の fzf 履歴検索、starship、zoxide、direnv）
- エイリアス・関数は二重に管理しないよう nushell 側だけに置き、zsh には写さない。zsh で必要なものは、その PC の `.zshrc.local.zsh` に書く
- zsh から zellij を起動しても、新しいペインは zellij の `default_shell`（nu）で開く
- Homebrew の補完（`$HOMEBREW_PATH/share/zsh/site-functions`）は、ディレクトリが group 書き込み可だと zsh が安全でないとみなして読み飛ばす（`compinit -i`）。読ませるには `chmod -R go-w "$HOMEBREW_PATH/share/zsh"`
- PATH と共通の環境変数は `.zshenv` で設定しているので、どちらのシェルでも同じになる

### `.zshrc` の構成

定数 → 関数 → 実行、の順に書く。関数は `function 名前 { ... }` の形で定義し、「実行」の部分で上から順に呼ぶ。

| 変えたいもの | 場所 |
| --- | --- |
| 初期化するツール | `ZSHRC_TOOL_INITS`（初期化用のコードを出力するコマンド。上から順に実行し、入っていないツールは飛ばす） |
| 履歴の件数、補完のディレクトリとキャッシュの場所、警告するファイル | それぞれの `ZSHRC_*` |
| nushell に切り替える条件 | `zshrc::should_use_nu` |
| 履歴、キーバインドなどの操作、補完 | `zshrc::setup_history`、`zshrc::setup_editing`、`zshrc::setup_completion` |

- `.zshrc` の中だけで使う定数は `ZSHRC_*`、関数は `zshrc::*` と名付ける。最後にまとめて消すので、対話シェルには残らない。`.zshrc.local.zsh` はその後に読むので、これらを使えない
- `_` で始まる関数名は、zsh では補完関数（`_git` など）に使う慣例なので、`.zshrc` では使わない。`.zshenv` の `_prepend_user_path` は消さずに残るため、コマンド名の補完の候補に出ないように `_` を付けている。`_user_path` の `_` は内部用という印
- `readonly` は使わない。Claude Code のフックが `.zshenv` を読み直すときのように、同じシェルで2回読むとエラーになる
- ツールの初期化と `*.local` は関数の中で読まない。その中の `typeset` がローカル変数になり、関数を抜けると消える

### nushell の設定ディレクトリ

macOS の nushell は、`XDG_CONFIG_HOME` が設定されていないと `~/Library/Application Support/nushell` を読む。

- `.zshenv` で `XDG_CONFIG_HOME=~/.config` を設定しているので、zsh から起動すれば `~/.config/nushell` が読まれる
- zsh を通らずに起動した場合に備えて、`~/Library/Application Support/nushell` を `~/.config/nushell` へのシンボリックリンクにしている。`chezmoi apply` 時に `run_onchange_after_nushell-link.sh` が作る
  - ディレクトリがない、または nushell が自動生成した設定（コメントだけの `config.nu`・`env.nu`）しかない場合は、退避（`.bak-<日時>`）してリンクに置き換える
  - 中身のある設定や他のファイルがある場合は、置き換えずに警告だけ出す。手で `~/.config/nushell` に統合して消した後、スクリプトを手で実行する: `sh "$(chezmoi source-path)/run_onchange_after_nushell-link.sh"`

zsh を通らずに起動した nushell は、PATH を親プロセスから受け取ったものしか持たない。ふだんはターミナル → zsh → nu の順に起動するので問題にならない。

## Claude Code の Bash に環境を渡す

Claude Code は起動時にシェルの状態をスナップショットとして保存し、Bash のコマンドごとに読み込む。スナップショットの PATH は Claude Code の起動元のもの（GUI アプリから起動すると、そのアプリが用意した PATH）になり、`.zshenv` で設定した PATH を上書きしてしまう。

そのため、`~/.claude/settings.json` の SessionStart フックで、`$CLAUDE_ENV_FILE`（Bash のコマンドの前に毎回読み込まれるファイル）に `.zshenv` を読み込む行を追記する。

```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "[ -n \"$CLAUDE_ENV_FILE\" ] && { grep -qs zshenv \"$CLAUDE_ENV_FILE\" || echo 'source \"$HOME/.zshenv\"' >> \"$CLAUDE_ENV_FILE\"; }; exit 0"
          }
        ]
      }
    ]
  }
}
```

- `grep -qs` は、resume や compact で SessionStart が何度動いても行が重複しないようにするため
- `~/.claude/settings.json` は chezmoi の管理外なので、PC ごとに設定する
- 確認: 新しいセッションで `command -v cargo hx` などが見つかること

## テスト

zsh には標準のテストフレームワークがないので、zsh だけで書いた小さな仕組みを `~/.config/zsh/tests/` に置いている。追加のツールは要らない。

```sh
zsh ~/.config/zsh/tests/run.zsh                    # すべて
zsh ~/.config/zsh/tests/run.zsh zshrc              # zshrc.test.zsh だけ
TEST_FILTER=補完 zsh ~/.config/zsh/tests/run.zsh   # 名前に「補完」を含むものだけ
```

nushell でも同じように実行できる。失敗したテストがあるとき、1件も実行しなかったときは、終了コードが 1 になる。

| ファイル | 内容 |
| --- | --- |
| `run.zsh` | テストを実行し、結果を表示する |
| `helper.zsh` | 結果の確認（`assert_*`）、一時的な HOME の準備、zsh の起動 |
| `zshenv.test.zsh` | 環境変数、PATH、`.zshenv.local.zsh`、読み直し |
| `zshrc.test.zsh` | nushell への切り替え、警告、対話用の設定、ツールの初期化、補完 |
| `repository.test.zsh` | `~/.config` からの push の停止と `.gitignore`、`*.local` の除外、`chezmoi cd` の設定、テスト自体の安全性 |

- テストは1つずつ、設定をコピーした一時的な HOME で実行する。その PC の `*.local.zsh` はコピーせず、nu や Homebrew のツールの代わりに偽のコマンドを使うので、PC の環境に左右されない
- 対話シェルは zsh 標準の `zsh/zpty` で作った擬似端末で起動し、プロンプトが出る直前（`precmd`）の状態を調べる。10 秒以内に終わらなければ失敗にする（入力待ちで止まる不具合を見つけるため）
- `repository.test.zsh` は実際のリポジトリを読み取るだけで、push の確認は一時的なリポジトリで行う。chezmoi やローカル git がない PC では、関係するテストをスキップする
- git のフックから実行すると `GIT_DIR` などが設定されていて、別のリポジトリを書き換えるおそれがある。そのため、`run.zsh` の最初に `GIT_*` をすべて消す

テストを足すときは、`*.test.zsh` に `test::` で始まる関数を書く。結果には `test::` より後が表示される。

```zsh
function 'test::切り替え: nu の中から起動したら zsh のまま' {
  fake_nu
  run_interactive NU_VERSION=0.0.0 'print zsh'
  assert_equal "$output" zsh
}
```

テストが通ることだけでなく、設定をわざと壊すと失敗することも確かめる。

## 設定を変えるとき

| やりたいこと | 書く場所 |
| --- | --- |
| 全 PC 共通の PATH・環境変数 | `~/.config/zsh/.zshenv`（PATH は `_user_path`） |
| その PC だけの、または公開できない情報を含む環境変数・PATH | `~/.config/zsh/.zshenv.local.zsh`（chezmoi では管理しない） |
| nushell だけの設定（プロンプト、キーバインド、エイリアス、関数） | `~/.config/nushell/` |
| 公開できない情報などを含む nushell の alias・関数 | `~/.config/nushell/autoload/<名前>.local.nu`（chezmoi では管理しない） |
| zsh を対話で使うときの設定 | `~/.config/zsh/.zshrc` の後半 |
| 公開できない情報などを含む zsh の alias・関数 | `~/.config/zsh/.zshrc.local.zsh`（chezmoi では管理しない） |

編集した後は `chezmoi re-add <file>` でソースに取り込む。反映するには新しいターミナルを開く（Claude Code は新しいセッションを始める）。

ツールのインストーラ（rustup、deno など）が `~/.zshenv`・`~/.zshrc`・`.bashrc`・`.profile` に設定を追記することがある（`ZDOTDIR` を見ずに `~` に書くものもある）。PATH の追加なら `_user_path` に移し、追記された行は消す。
