# 設定を編集するとき

- chezmoi が管理するファイルには、公開してよい内容だけを書く。公開できない情報（個人のもの以外のメールアドレス、非公開のドメイン、非公開のツール名、制限付きの PC のユーザー名・ホスト名）と、その PC だけの値は `*.local` に書く: `git/config.local`、`mise/config.local.toml`、`gitleaks/local.toml`、`zsh/.zshenv.local.zsh`、`zsh/.zshrc.local.zsh`、`nushell/autoload/*.local.nu`
- 編集したら `chezmoi re-add <file>` でソースに取り込む。新しいファイルは `chezmoi add <file>`
- テンプレート（`chezmoi source-path <file>` が `.tmpl` で終わるもの）は `chezmoi edit <file>` で編集する
- 管理から外すファイルは、ソース側を `git rm` する
- 終わったら `chezmoi status` が空であることを確認する

詳細: [設定の分け方](../../docs/local/config-separation.md)、[chezmoi の使い方](../../docs/local/chezmoi-usage.md)
