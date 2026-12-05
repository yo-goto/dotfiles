(require (prefix-in helix. "helix/commands.scm"))
(require (prefix-in helix.static. "helix/static.scm"))
(require "mattwparas-helix-package/cogs/keymaps.scm")

;; forest.hx (file tree explorer)
(require "forest/forest.scm")

;; 開く位置と、常に非表示にするエントリ
(forest-configure! 'left #:ignore (list ".git" "target" "__pycache__"))

;; UIスタイル: 'snacks (サイドパネル+ファジー検索, デフォルト) か 'mini (フローティングMiller columns)
(forest-set-style! 'snacks)

;; SPC e で forest.hx の開閉
(keymap (global) (normal (space (e ":forest-open"))))
