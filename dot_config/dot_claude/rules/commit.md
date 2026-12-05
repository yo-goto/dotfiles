# コミット・push するとき

- フックで止まったら、検出箇所を削除してから、もう一度コミットする。公開できないだけの情報は `*.local` に移し、トークンやパスワードはキーチェーンやパスワードマネージャーに移す（`*.local` にも書かない）
- `~/.config` の git にリモートを登録しない・push しない（`*.local` の公開できない情報も履歴に入っている）。push が止まっても `--no-verify` を使わない
- `~/.config` の `.gitignore` でトップレベルを許可する前に、認証情報・キャッシュが混ざっていないか確認する。混ざるなら、必要なファイルだけ許可する
- `*.local` をコミットするのは、制限なしの PC の `~/.config` の git だけ。chezmoi のソースには入れない
- dotfiles のリポジトリ操作（push、ブランチの作成・削除、PR）は `git` / `chezmoi git` だけで行う。`gh` は制限付きの PC では個人以外のアカウントでログインしていることがあるため、dotfiles には使わない
- `machine = restricted` の PC では、chezmoi ソースの push 先は `relay` だけ
- `machine = open` の PC では、公開リポジトリに push するコミットに署名が要る（制限付きの PC は、署名を検証できないコミットを取り込まない）。署名用の鍵がなければ、[コミットの署名と検証](../../docs/local/restricted-pc.md#コミットの署名と検証) の手順で作る
- 中継リポジトリから squash で取り込むときは、スクリプト・フック・mise やシェルの設定の変更も確認する（制限なしの PC で実行されるため）

詳細: [gitleaks の運用](../../docs/local/gitleaks.md)、[制限付きの PC からの変更の反映](../../docs/local/restricted-pc.md)
