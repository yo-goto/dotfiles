# direnv (https://direnv.net) 用のフック。
# nushellは`direnv hook <shell>`に未対応のため、
# `direnv export json`をpre_promptで読み込んで反映する方式を取る。

export-env {
  $env.config = (
    $env.config?
    | default {}
    | upsert hooks { default {} }
    | upsert hooks.pre_prompt { default [] }
  )
  let __direnv_hooked = (
    $env.config.hooks.pre_prompt | any { try { get __direnv_hook } catch { false } }
  )
  if not $__direnv_hooked {
    $env.config.hooks.pre_prompt = ($env.config.hooks.pre_prompt | append {
      __direnv_hook: true,
      code: {
        # direnvが入っていない環境では何もしない。外部コマンドが見つからない
        # エラーは`complete`では捕まえられず、毎プロンプト出続けてしまう
        if (which direnv | is-empty) { return }

        let result = (direnv export json | complete)

        # direnvの通知（loading… / `.envrc is blocked` 等）はstderrに出る。
        # 握り潰すと未allowの.envrcに気付けないので流す。ただし
        # `direnv: export +VAR …`（適用した変数名の羅列）だけは落とす。
        # nixのdevShellではstdenvの中身まで並んで100個超の1行になり、
        # 読む価値がないわりに画面を潰す
        let notes = ($result.stderr | lines | where {|l| not ($l =~ 'direnv: export ') })
        if ($notes | is-not-empty) {
          print --stderr ($notes | str join (char newline))
        }

        # .envrcが無ければstdoutは空。未allow等でexit_codeが非0でも
        # DIRENV_*だけの差分は返るので、それは取り込む（bash側のhookと同じ挙動。
        # 取り込まないとdirenvが毎プロンプト同じ失敗を繰り返す）
        let raw = ($result.stdout | str trim)
        if ($raw | is-empty) { return }
        let diff = (try { $raw | from json } catch { {} })
        if ($diff | describe --detailed | get type) != "record" { return }

        for key in ($diff | columns) {
          let val = ($diff | get $key)
          if $val == null {
            hide-env --ignore-errors $key
          } else {
            load-env {($key): $val}
          }
        }

        # nushellはPATHをlistで扱うが、direnvは文字列で返し、load-envは
        # 型変換をしない（ENV_CONVERSIONSはstartup時にしか効かない）。
        # 戻しておかないと補完や`which`が壊れる。
        # PATH以外のlist型env varは外部コマンドに渡らずdirenvからも見えないので、
        # 差分に現れることはない
        if ($diff | get --optional PATH | describe) == "string" {
          $env.PATH = ($env.PATH | split row (char esep) | uniq)
        }
      }
    })
  }
}
