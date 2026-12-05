# ~/.config

chezmoi で管理している dotfiles。chezmoi が管理するファイルは公開リポジトリに入る。

## リポジトリ

| 場所 | 役割 |
| --- | --- |
| `~/.local/share/chezmoi` | chezmoi のソース。公開リポジトリと同期する |
| `~/.config`（この場所） | ローカル専用の git（push しない）。`.gitignore` は許可リスト方式で、新しいディレクトリは `!/<dir>/` を足すまで追跡されない。制限なしの PC では `*.local` も記録する |
| `docs/` | 公開ドキュメント |
| `docs/local/` | 非公開の作業ノート（chezmoi の管理外） |

この PC の種別（`open` / `restricted`）: `chezmoi data | grep machine`

## 規則

作業ごとの規則は `.claude/rules/` にある。

| ファイル | 内容 |
| --- | --- |
| [editing.md](rules/editing.md) | 設定を編集するとき（公開してよい内容か、chezmoi への取り込み） |
| [shell.md](rules/shell.md) | PATH・環境変数、zsh と nushell の設定 |
| [docs.md](rules/docs.md) | ドキュメント・規則を書くとき（`.claude/rules/`・`docs/`・`docs/local/` の使い分け） |
| [commit.md](rules/commit.md) | コミット・push するとき |
| [restricted-pc.md](rules/restricted-pc.md) | 制限付きの PC で作業するとき（公開できない情報の扱い、セットアップ中の apply とコミットの制限） |

この `.claude/` 以下も公開されるので、[docs.md](rules/docs.md) と同じ基準で書く。

## 詳しい手順

- 設定をどこに置くか（共通 / PC ごと / `*.local`）、管理に加えるか: [docs/local/config-separation.md](../docs/local/config-separation.md)
- chezmoi の操作、テンプレート、`modules.toml`: [docs/local/chezmoi-usage.md](../docs/local/chezmoi-usage.md)
- gitleaks のフックの検出への対処、ルールの追加: [docs/local/gitleaks.md](../docs/local/gitleaks.md)
- 制限付きの PC の変更を公開リポジトリに反映する: [docs/local/restricted-pc.md](../docs/local/restricted-pc.md)
- 中継リポジトリの deploy key、`~/.ssh/config`: [docs/local/deploy-key.md](../docs/local/deploy-key.md)
- zsh と nushell の役割分担、PATH・環境変数の仕組み: [docs/shell.md](../docs/shell.md)
