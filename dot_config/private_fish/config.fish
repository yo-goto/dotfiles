# PATH管理
## homebrew
fish_add_path /opt/homebrew/bin
## Rustup & Cargo
set -gx RUSTUP_HOME $HOME/.rustup
set -gx CARGO_HOME $HOME/.cargo
fish_add_path $CARGO_HOME/bin
## Volta
set -gx VOLTA_HOME $HOME/.volta
fish_add_path $VOLTA_HOME/bin
## Deno
fish_add_path $HOME/.deno/bin
## Golang
set -gx GOPATH $HOME/go
## jsvu
fish_add_path $HOME/.jsvu

# haskell runtime # ghcup-env
set -q GHCUP_INSTALL_BASE_PREFIX[1]
or set GHCUP_INSTALL_BASE_PREFIX $HOME
fish_add_path $HOME/.cabal/bin $HOME/.ghcup/bin

## asdf install
# source /opt/homebrew/opt/asdf/libexec/asdf.fish
## starship init
starship init fish | source

# nushellで使う
# set -gx XDG_CONFIG_HOME $HOME/.config
