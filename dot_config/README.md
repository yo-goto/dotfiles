# dotfiles

リポジトリ: <https://github.com/yo-goto/dotfiles>

[chezmoi](https://www.chezmoi.io/) で管理している macOS 用の設定ファイル。
複数の PC で共有しつつ、PC ごとの違いと、公開しない設定を分けて管理している。

## 管理しているもの

### Core

毎日使うもの。

| 分類 | ツール | 役割 |
| --- | --- | --- |
| シェル | [nushell](https://github.com/nushell/nushell) | 対話用のシェル |
| シェル | [zsh](https://sourceforge.net/p/zsh/code/) | ログインシェル。PATH・環境変数を一元管理し、nushell に引き継ぐ |
| シェル | [starship](https://github.com/starship/starship) | プロンプト |
| エディタ | [helix](https://github.com/helix-editor/helix) | メインのエディタ |
| ターミナル | [ghostty](https://github.com/ghostty-org/ghostty) | メインのターミナル |
| マルチプレクサ | [zellij](https://github.com/zellij-org/zellij) | ペイン・タブ・セッションの管理 |
| AI エージェント | [orca](https://github.com/stablyai/orca) | コーディングエージェントを並列で動かす（worktree・ターミナルの管理） |
| CLI | [lazygit](https://github.com/jesseduffield/lazygit) | git の操作（helix からも呼び出す） |
| CLI | [yazi](https://github.com/sxyazi/yazi) | ファイルマネージャ（helix のファイル選択にも使う） |
| CLI | [eza](https://github.com/eza-community/eza) | ls の代わり |
| バージョン管理 | [git](https://github.com/git/git) | `git/config`、グローバル gitignore |
| パッケージ | [mise](https://github.com/jdx/mise) | 言語ランタイムと CLI（chezmoi、gitleaks を含む） |

### Extras

ときどき使うもの、Core の補助。

| 分類 | ツール | 備考 |
| --- | --- | --- |
| ターミナル | [alacritty](https://github.com/alacritty/alacritty) | サブのターミナル |
| シェル | [fish](https://github.com/fish-shell/fish-shell) | サブのシェル |
| CLI | [bottom](https://github.com/ClementTsang/bottom) | システムモニタ |
| Claude Code | [ccstatusline](https://github.com/sirmalloc/ccstatusline) | ステータスライン |
| パッケージ | [home-manager](https://github.com/nix-community/home-manager) | Nix。一部の PC のみ |

### Experimental

使い勝手を試しているもの。設定は変わりやすく、外すこともある。

| ツール |
| --- |
| [hunk](https://github.com/modem-dev/hunk) |
| [herdr](https://github.com/herdrdev/herdr) |

## セットアップ

chezmoi を含むツールは [mise](https://mise.jdx.dev/) で管理している。

```sh
# 1. mise を入れる
brew install mise

# 2. mise で一時的に chezmoi を実行して、設定を取り込む
mise exec chezmoi@2.74.2 -- chezmoi init --apply yo-goto

# 3. 取り込まれた mise の設定から、chezmoi・gitleaks などを入れる
mise install
```

初回に PC の種別を聞かれる。通常は `open` を選ぶ。非公開ノートを使うかの質問は、初期値の `false` のままにする。
手順 2 で `mise use -g chezmoi` を使わないのは、先に `~/.config/mise/config.toml` が作られ、取り込み時に上書きの確認が出るため。

## 構成の考え方

- 設定は `dot_config/` に置き、`~/.config` に配置する
- PC ごとの違いは `.chezmoidata/modules.toml` とテンプレート（`*.tmpl`）で表す
- その PC だけの設定や公開しない値は `*.local` のファイルに書き、リポジトリに入れない（例: `~/.config/git/config.local`）
- コミット時に [gitleaks](https://github.com/gitleaks/gitleaks) で秘密情報を検査する

シェルまわりの構成は [docs](https://github.com/yo-goto/dotfiles/blob/main/dot_config/docs/shell.md) にまとめている。

## このリポジトリを参考にする場合

`run_onchange_after_git-setup.sh` は、このリポジトリの git 設定（`user.name` / `user.email` など）を `.chezmoidata/identity.toml` の値で上書きする。
fork して使う場合は、先に `identity.toml` と `.allowed_signers` を自分の値に書き換えること。

## ライセンス

[MIT](LICENSE)
