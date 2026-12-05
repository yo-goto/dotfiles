#!/bin/sh
# macOS の nushell は XDG_CONFIG_HOME がないと ~/Library/Application Support/nushell を読む。
# zsh を通らずに起動しても同じ設定を読むように、~/.config/nushell へのシンボリックリンクにする。
# 中身のある既存の設定は消さずに警告だけ出す（手で統合する）。
[ "$(uname)" = Darwin ] || exit 0

src="$HOME/.config/nushell"
dst="$HOME/Library/Application Support/nushell"

if [ -L "$dst" ]; then
  [ "$(readlink "$dst")" = "$src" ] || echo "warning: $dst は別の場所へのリンク: $(readlink "$dst")" >&2
  exit 0
fi

if [ -d "$dst" ]; then
  # nushell が自動生成した config.nu / env.nu（コメントだけ）しかなければ退避して置き換える
  for f in "$dst"/* "$dst"/.[!.]*; do
    [ -e "$f" ] || continue
    case "$(basename "$f")" in
      config.nu|env.nu)
        if grep -v '^[[:space:]]*#' "$f" | grep -q '[^[:space:]]'; then
          echo "warning: $dst に既存の設定があるため、リンクに置き換えなかった（${f}）。手で統合してから消すこと" >&2
          exit 0
        fi ;;
      *)
        echo "warning: $dst に既存のファイルがあるため、リンクに置き換えなかった（${f}）。手で統合してから消すこと" >&2
        exit 0 ;;
    esac
  done
  mv "$dst" "$dst.bak-$(date +%Y%m%d%H%M%S)"
fi

mkdir -p "$(dirname "$dst")"
ln -s "$src" "$dst"
echo "linked: $dst -> $src"
