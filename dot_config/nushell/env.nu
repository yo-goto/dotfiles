# env.nu: nushell 固有の環境設定

# 環境変数を文字列と値の間で変換する方法
# 変換は config.nu を読み込んだ後に行われる
$env.ENV_CONVERSIONS = {
  "PATH": {
    from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
    to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
  }
  "Path": {
    from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
    to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
  }
}

# source / use でスクリプトを探すディレクトリ
$env.NU_LIB_DIRS = [
  ($nu.default-config-dir | path join 'scripts')
  ($nu.data-dir | path join 'completions')
]

# プラグインのバイナリを探すディレクトリ
$env.NU_PLUGIN_DIRS = [
  ($nu.default-config-dir | path join 'plugins')
]

# PATH と共通の環境変数は ~/.zshenv で設定し、zsh から引き継ぐ
# ここでは重複だけ取り除く
$env.PATH = ($env.PATH | split row (char esep) | uniq)

# Starship のプロンプト
def create_left_prompt [] {
  starship prompt --cmd-duration $env.CMD_DURATION_MS $'--status=($env.LAST_EXIT_CODE)'
}
$env.STARSHIP_SHELL = "nu"
$env.PROMPT_COMMAND = { || create_left_prompt }
$env.PROMPT_COMMAND_RIGHT = ""
$env.PROMPT_INDICATOR = ""
$env.PROMPT_INDICATOR_VI_INSERT = ""
$env.PROMPT_INDICATOR_VI_NORMAL = ""
