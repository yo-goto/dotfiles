# chezmoi の管理対象と mise のツールを、PC の種別ごとに一覧する
# 例: chez-list（この PC）/ chez-list restricted / chez-list restricted --files

# 指定した種別で apply したときの管理対象ファイル
def chez-managed-files [machine: string] {
  let tmp = (mktemp -d)
  $"[data]\nmachine = \"($machine)\"\n" | save $"($tmp)/chezmoi.toml"
  let files = (^chezmoi managed --include files --config $"($tmp)/chezmoi.toml" --persistent-state $"($tmp)/state.db" | lines)
  rm -rf $tmp
  $files
}

# mise の設定ファイル（ソース側）のツール一覧
def chez-mise-tools [path: string, scope: string] {
  if not ($path | path exists) { return [] }
  let tools = (open $path | get -o tools | default {})
  $tools | transpose tool version | insert scope $scope
}

export def chez-list [
  machine?: string  # open / restricted（省略時はこの PC の種別）
  --files (-f)      # 管理対象のファイルをすべて表示する
] {
  let data = (^chezmoi data --format json | from json)
  let machines = ($data.modules | columns | where $it != "common")
  let target = ($machine | default ($data | get -o machine | default ""))
  if $target not-in $machines {
    error make { msg: $"種別は ($machines | str join ' / ') のどれかを指定してください: ($target)" }
  }

  let managed = (chez-managed-files $target)
  # 他の種別のどれにも入らないファイル = この種別だけのファイル
  let others = ($machines | where $it != $target | each {|m| chez-managed-files $m } | flatten | uniq)
  let only = ($managed | where $it not-in $others)

  # 管理対象をディレクトリ（~/.config の直下、それ以外はホーム直下）ごとに数える
  let dirs = ($managed
    | each {|f| let p = ($f | split row "/"); if $p.0 == ".config" { $p.1 } else { $p.0 } }
    | uniq --count
    | rename dir files)

  let src = (^chezmoi source-path)
  let mise = (
    (chez-mise-tools $"($src)/dot_config/mise/config.toml" "common")
    | append (chez-mise-tools $"($src)/dot_config/mise/conf.d/($target).toml" $target)
  )

  let result = {
    machine: $target
    files: ($managed | length)
    only_this_machine: $only
    dirs: $dirs
    mise: $mise
  }
  if $files { $result | insert all_files $managed } else { $result }
}
