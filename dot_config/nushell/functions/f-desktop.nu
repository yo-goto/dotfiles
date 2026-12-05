# src: https://pc-karuma.net/mac-finder-createdesktop-false/

# macOSのFinderでデスクトップを非表示にする
export def "desktop hide" [] {
  ^defaults write com.apple.finder CreateDesktop -boolean false
  ^killAll Finder
}

# macOSのFinderでデスクトップを表示する
export def "desktop show" [] {
  ^defaults write com.apple.finder CreateDesktop -boolean true
  ^killAll Finder
}
