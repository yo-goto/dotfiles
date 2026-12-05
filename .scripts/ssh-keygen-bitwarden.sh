#!/bin/sh
# git の SSH 署名（gpg.ssh.program）で使う ssh-keygen。署名用の鍵は Bitwarden の保管庫にあるので、
# Bitwarden のデスクトップアプリの SSH エージェントに署名を頼む。dotfiles のリポジトリでだけ使う（他の ssh はいつものエージェントのまま）
# Bitwarden のソケットがなければ、そのときの SSH_AUTH_SOCK を使う（鍵をファイルで持つ PC 向け）
for sock in \
  "$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock" \
  "$HOME/.bitwarden-ssh-agent.sock"; do
  if [ -S "$sock" ]; then
    SSH_AUTH_SOCK="$sock"
    export SSH_AUTH_SOCK
    break
  fi
done
exec ssh-keygen "$@"
