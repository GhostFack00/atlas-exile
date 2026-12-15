$root = Join-Path (Get-Location).Path 'poe2-atlas'
$files = Get-ChildItem $root -Recurse -Filter '*.html'

$footer = @'
<footer class="ae-footer">
  <div><strong>Атлас Изгнанника</strong><br />Гайды по Path of Exile 2. Без рекламы и сторонних каналов.</div>
  <div class="ae-links">
    <a href="index.html">Главная</a>
    <a href="strategies/index.html">Стратегии</a>
    <a href="bosses/index.html">Боссы</a>
    <a href="mechanics/index.html">Механики</a>
    <a href="tools/regex/index.html">Регексы</a>
    <a href="uniques/index.html">Уники</a>
  </div>
  <div>Фан-сайт, не связан с Grinding Gear Games. Игровые изображения © Grinding Gear Games.</div>
</footer>
'@

foreach ($f in $files) {
  $t = Get-Content -Raw -Encoding UTF8 $f.FullName
  if ($t -notmatch 'ae-footer') {
    $t = $t.Replace('</body>', ($footer + "`n</body>"))
  }
  if ($t -notmatch 'assets/footer\.css') {
    $t = $t.Replace('</head>', '  <link rel="stylesheet" href="assets/footer.css" />' + "`n</head>")
  }
  Set-Content -Path $f.FullName -Value $t -Encoding UTF8 -NoNewline
}

Write-Output ('added footer to ' + $files.Count + ' files')
