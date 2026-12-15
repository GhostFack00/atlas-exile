$root = Join-Path (Get-Location).Path 'poe2-atlas'
$files = Get-ChildItem $root -Recurse -Filter '*.html'

function Remove-Block([string]$text, [string]$pattern) {
  $rx = New-Object System.Text.RegularExpressions.Regex($pattern, 'IgnoreCase, Singleline')
  while ($rx.IsMatch($text)) { $text = $rx.Replace($text, '', 1) }
  return $text
}

$brandOld = [char]0x0425 + [char]0x043E + [char]0x0437 + [char]0x044F + [char]0x043A + [char]0x0430 + ' ' + [char]0x0432 + [char]0x0442 + [char]0x0443 + [char]0x043C + [char]0x0430 + [char]0x043D + [char]0x0430 + [char]0x0445
$brandNew = [char]0x0410 + [char]0x0442 + [char]0x043B + [char]0x0430 + [char]0x0441 + ' ' + [char]0x0418 + [char]0x0437 + [char]0x0433 + [char]0x043D + [char]0x0430 + [char]0x043D + [char]0x043D + [char]0x0438 + [char]0x043A + [char]0x0430

$newsTitle = [char]0x041D + [char]0x043E + [char]0x0432 + [char]0x043E + [char]0x0441 + [char]0x0442 + [char]0x0438 + ' ' + [char]0x043A + [char]0x0430 + [char]0x043D + [char]0x0430 + [char]0x043B + [char]0x0430
$mailOld = 'poe2mori.moon@gmail.com'
$mailNew = 'hello@atlas-exile.ru'

foreach ($f in $files) {
  $t = Get-Content -Raw -Encoding UTF8 $f.FullName

  $t = Remove-Block $t '<a class="btn primary chan"[\s\S]*?</a>'
  $t = Remove-Block $t ('<section[^>]*>\s*<div[^>]*>\s*<h2[^>]*>' + $newsTitle + '[\s\S]*?</section>\s*(?=<section|</main>)')
  $t = Remove-Block $t '<aside class="contacts card"[\s\S]*?</aside>'
  $t = Remove-Block $t '<footer class="ftr"[\s\S]*?</footer>'
  $t = Remove-Block $t '<section[^>]*id="ask"[\s\S]*?</section>'

  $t = $t.Replace($brandOld, $brandNew)
  $t = $t.Replace($mailOld, $mailNew)
  $t = $t.Replace('poe2mori.ru', 'atlas-exile.ru')

  $t = $t -replace 'https://t\.me/\+p-U2Q5P--jg3NDZi', 'https://t.me/poe2'
  $t = $t -replace 'https://t\.me/\+n-9wBSEM1ktjMjMy', 'https://t.me/poe2'
  $t = $t -replace 'https://www\.youtube\.com/channel/UCln7_yWN-MJDd5Blc-dMppQ', 'https://www.youtube.com/results?search_query=path+of+exile+2'
  $t = $t -replace 'https://twitch\.tv/mormur', 'https://www.twitch.tv/directory/category/path-of-exile-2'
  $t = $t -replace 'https://discord\.gg/532B2VJYqu', 'https://discord.com/invite/pathofexile'
  $t = $t -replace 'https://boosty\.to/poe2mori', 'https://www.poe2.com/'

  if ($t -notmatch 'assets/clean\.css') {
    $inject = '  <link rel="stylesheet" href="assets/clean.css" />' + "`n" +
      '  <link rel="preconnect" href="https://fonts.googleapis.com" />' + "`n" +
      '  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />' + "`n" +
      '  <link href="https://fonts.googleapis.com/css2?family=Cinzel:wght@600;700;800&#x26;family=Source+Sans+3:wght@400;500;600;700;800&#x26;display=swap" rel="stylesheet" />' + "`n" +
      '</head>'
    $t = $t.Replace('</head>', $inject)
  }
  if ($t -notmatch 'assets/clean\.js') {
    $t = $t.Replace('</body>', '  <script src="assets/clean.js" defer></script>' + "`n" + '</body>')
  }

  Set-Content -Path $f.FullName -Value $t -Encoding UTF8 -NoNewline
}

Write-Output ("cleaned {0} html files" -f $files.Count)
