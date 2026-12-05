# ディレクトリ移動
abbr -a .   "cd ../"
abbr -a ..  "cd ../../"
abbr -a ... "cd ../../../"
abbr -a .2  "cd ../../"
abbr -a .3  "cd ../../../"
abbr -a .4  "cd ../../../../"
# builtin
abbr -a sc "source"
# exa
abbr -a ext  "exa --classify --tree --level=2 -a --ignore-glob='node_modules*|.git*'"

# git
abbr -a gs "git status"
abbr -a gb "git branch"
abbr -a gc 'git commit -m'
abbr -a gb 'git branch -a'
abbr -a gw 'git worktree'
### git log のグラフを色づけて見やすく
abbr -a glog "git log --date=relative -40 --graph"
abbr -a gt "git log --graph --all --format='%x09%C(cyan bold)%an%Creset%x09%C(yellow)%h%Creset %C(magenta reverse)%d%Creset %s'"
abbr -a ghb "gh browse"
abbr -a ghcp "git push origin HEAD && gh pr create --web"

abbr -a gbc 'git --no-pager reflog | awk \'$3 == "checkout:" && /moving from/ {print $8}\' | uniq | head'
