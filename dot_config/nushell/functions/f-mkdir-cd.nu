# ディレクトリを作成して移動
export def --env mkdir-cd [dirname: path] {
  mkdir $dirname
  cd $dirname
}
