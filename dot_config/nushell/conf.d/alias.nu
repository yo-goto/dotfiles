## APPs
alias pdfexpert = ^open -a 'PDF Expert'
## vim -> nvim
alias vim = nvim
## ANSI escape code を取り除く
alias sedesc = gsed 's/\x1b\[[0-9;]*m//g'

## zellij
alias zl = zellij

## eza
alias l = eza
## 通常リスト
alias ll = ls -l

alias sql = sqlite3
alias cli-sql = litecli

alias hq = harlequin
alias oat = openapi-tui

# lazy
alias lg = lazygit
alias lq = lazysql
alias lk = lazydocker

# claude
alias cl = claude

# obsidian
alias ob = obsidian

# nawabari（worktree への配線）
alias nb = nawabari

# abbreviations（スペース・Enter で展開される。履歴には展開後が残る）
$env.config.abbreviations = {
  # git / gh
  gs: "git status"
  gib: "git branch"
  ghprv: "gh pr view --web"
  ghprc: "gh pr create --web"
  ghprch: "gh pr checkout"
  # zellij（zl-a: セッションがあればアタッチ、なければ作成 https://zenn.dev/matken/articles/alacritty-and-zellij）
  zl-a: "zellij attach --index 0 --create"
  zl-w: "zellij -l welcome"
  zr: "zellij run"
  tm: "tmux a"
  # nawabari
  nbs: "nawabari status"
  nbl: "nawabari status --by-link"
  nbw: "nawabari sync"
  chez: "chezmoi"
}
