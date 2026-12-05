export def ggl [
  --english (-e),
  --version (-v),
  --debug (-d),
  ...query: string,
] {
  const commandVersion = "0.1.0"
  const baseUrl = "https://www.google.com/search?q="

  let site = "Google"
  let browser = "Vivaldi"

  mut searchURL = ''
  mut keywords = ($query | str join %20)
  mut lang = ''
  mut flug_lang = 'lr'

  if ($english) { $lang = 'en' }

  # option commands
  if ($version) {
    print $"ggl.nu: ($commandVersion)"
    return
  }

  $flug_lang = ($flug_lang + '=' + $lang)
  $searchURL = ([$baseUrl, $keywords] | str join | [$in, $flug_lang] | str join '&')

  # for debugging
  if ($debug) {
    print $searchURL
    return
  }
  # main
  ^open -a $browser $searchURL
}