$root = Join-Path (Get-Location).Path 'poe2-atlas'
$files = Get-ChildItem $root -Recurse -Filter '*.html'

$brandOld = [string]::Concat([char]1061,[char]1086,[char]1079,[char]1103,[char]1081,[char]1082,[char]1072,' ',[char]1074,[char]1090,[char]1091,[char]1084,[char]1072,[char]1085,[char]1072,[char]1093)
$brandNew = [string]::Concat([char]0x0410,[char]0x0442,[char]0x043B,[char]0x0430,[char]0x0441,' ',[char]0x0418,[char]0x0437,[char]0x0433,[char]0x043D,[char]0x0430,[char]0x043D,[char]0x043D,[char]0x0438,[char]0x043A,[char]0x0430)
$newsTitle = [string]::Concat([char]0x041D,[char]0x043E,[char]0x0432,[char]0x043E,[char]0x0441,[char]0x0442,[char]0x0438,' ',[char]0x043A,[char]0x0430,[char]0x043D,[char]0x0430,[char]0x043B,[char]0x0430)
$footerText = [string]::Concat([char]0x0413,[char]0x0430,[char]0x0439,[char]0x0434,[char]0x044B,' ',[char]0x043F,[char]0x043E,' ',[char]0x041F,[char]0x0430,[char]0x0442,[char]0x043E,[char]0x0445,[char]0x0415,[char]0x041A,[char]0x0441,[char]0x0438,[char]0x043B,[char]0x0435,', ',[char]0x0411,[char]0x0435,[char]0x0437,' ',[char]0x0440,[char]0x0435,[char]0x043A,[char]0x043B,[char]0x0430,[char]0x043C,[char]0x044B,' ',[char]0x0438,' ',[char]0x0441,[char]0x0442,[char]0x043E,[char]0x0440,[char]0x043E,[char]0x043D,[char]0x043D,[char]0x0438,[char]0x0445,' ',[char]0x043A,[char]0x0430,[char]0x043D,[char]0x0430,[char]0x043B,[char]0x043E,[char]0x0432)
$homeText = [string]::Concat([char]0x0413,[char]0x043B,[char]0x0430,[char]0x0432,[char]0x043D,[char]0x0430,[char]0x044F)
$stratText = [string]::Concat([char]0x0421,[char]0x0442,[char]0x0440,[char]0x0430,[char]0x0442,[char]0x0435,[char]0x0433,[char]0x0438,[char]0x0438)
$bossText = [string]::Concat([char]0x0411,[char]0x043E,[char]0x0441,[char]0x0441,[char]0x044B)
$mechText = [string]::Concat([char]0x041C,[char]0x0435,[char]0x0445,[char]0x0430,[char]0x043D,[char]0x0438,[char]0x043A,[char]0x0438)
$regexText = [string]::Concat([char]0x0420,[char]0x0435,[char]0x0433,[char]0x0435,[char]0x043A,[char]0x0441,[char]0x044B)
$uniqueText = [string]::Concat([char]0x0423,[char]0x043D,[char]0x0438,[char]0x043A,[char]0x0438)
$disclaimer = [string]::Concat([char]0x0424,[char]0x0430,[char]0x043D,'-',[char]0x0441,[char]0x0430,[char]0x0439,[char]0x0442,' ',[char]0x043D,[char]0x0435,' ',[char]0x0441,[char]0x0432,[char]0x044F,[char]0x0437,[char]0x0430,[char]0x043D,' ',[char]0x0441,' ',[char]0x0413,[char]0x0420,[char]0x0438,[char]0x043D,[char]0x0433,[char]0x0413,[char]0x0435,[char]0x0440,' ',[char]0x0413,[char]0x0430,[char]0x043C,[char]0x0435,[char]0x0441,'.')

function Remove-Block([string]$text, [string]$pattern) {
  $rx = New-Object System.Text.RegularExpressions.Regex($pattern, 'IgnoreCase, Singleline')
  while ($rx.IsMatch($text)) { $text = $rx.Replace($text, '', 1) }
  return $text
}

foreach ($f in $files) {
  $t = Get-Content -Raw -Encoding UTF8 $f.FullName

  $t = Remove-Block $t '<a class="btn primary chan"[\s\S]*?</a>'
  $t = Remove-Block $t ('<section[^>]*>\s*<div[^>]*>\s*<h2[^>]*>' + $newsTitle + '[\s\S]*?</section>\s*(?=<section|</main>)')
  $t = Remove-Block $t '<aside class="contacts card"[\s\S]*?</aside>'
  $t = Remove-Block $t '<footer class="ftr"[\s\S]*?</footer>'
  $t = Remove-Block $t '<section[^>]*id="ask"[\s\S]*?</section>'

  $t = $t.Replace($brandOld, $brandNew)
  $t = $t.Replace('poe2mori.moon@gmail.com', 'hello@atlas-exile.ru')
  $t = $t.Replace('poe2mori.ru', 'atlas-exile.ru')

  $t = $t -replace 'https://t\.me/\+p-U2Q5P--jg3NDZi', 'https://t.me/poe2'
  $t = $t -replace 'https://t\.me/\+n-9wBSEM1ktjMjMy', 'https://t.me/poe2'
  $t = $t -replace 'https://www\.youtube\.com/channel/UCln7_yWN-MJDd5Blc-dMppQ', 'https://www.youtube.com/results?search_query=path+of+exile+2'
  $t = $t -replace 'https://twitch\.tv/mormur', 'https://www.twitch.tv/directory/category/path-of-exile-2'
  $t = $t -replace 'https://discord\.gg/532B2VJYqu', 'https://discord.com/invite/pathofexile'
  $t = $t -replace 'https://boosty\.to/poe2mori', 'https://www.poe2.com/'

  if ($t -notmatch 'clean\.css') {
    $lines = @(
      '  <link rel="stylesheet" href="clean.css" />',
      '  <link rel="stylesheet" href="footer.css" />',
      '  <link rel="preconnect" href="https://fonts.googleapis.com" />',
      '  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />',
      '  <link href="https://fonts.googleapis.com/css2?family=Cinzel:wght@600;700;800&#x26;family=Source+Sans+3:wght@400;500;600;700;800&#x26;display=swap" rel="stylesheet" />',
      '</head>'
    )
    $t = $t.Replace('</head>', ($lines -join "`n"))
  }
  if ($t -notmatch 'clean\.js') {
    $t = $t.Replace('</body>', ('  <script src="clean.js" defer></script>' + "`n" + '</body>'))
  }

  if ($t -notmatch 'ae-footer') {
    $rel = $f.FullName.Substring($root.Length + 1).Replace('\', '/')
    $depth = ($rel.Split('/').Count - 1)
    $prefix = if ($depth -gt 0) { ('../' * $depth) } else { '' }
    $footer = '<footer class="ae-footer">' +
      '<div><strong>' + $brandNew + '</strong><br />' + $footerText + '</div>' +
      '<div class="ae-links">' +
      '<a href="' + $prefix + 'index.html">' + $homeText + '</a>' +
      '<a href="' + $prefix + 'strategies/index.html">' + $stratText + '</a>' +
      '<a href="' + $prefix + 'bosses/index.html">' + $bossText + '</a>' +
      '<a href="' + $prefix + 'mechanics/index.html">' + $mechText + '</a>' +
      '<a href="' + $prefix + 'tools/regex/index.html">' + $regexText + '</a>' +
      '<a href="' + $prefix + 'uniques/index.html">' + $uniqueText + '</a>' +
      '</div><div>' + $disclaimer + '</div></footer>'
    $t = $t.Replace('</body>', ($footer + "`n</body>"))
  }

  Set-Content -Path $f.FullName -Value $t -Encoding UTF8 -NoNewline
}

Write-Output ('processed ' + $files.Count + ' html files')
