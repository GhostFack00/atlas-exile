$root = Join-Path (Get-Location).Path 'poe2-atlas'
$files = Get-ChildItem $root -Recurse -Filter '*.html'

foreach ($f in $files) {
  $rel = $f.FullName.Substring($root.Length + 1).Replace('\', '/')
  $depth = ($rel.Split('/').Count - 1)
  $prefix = if ($depth -gt 0) { ('../' * $depth) } else { '' }
  $t = Get-Content -Raw -Encoding UTF8 $f.FullName

  $t = $t -replace '(<footer class="ae-footer">[\s\S]*?</footer>)', {
    param($m)
    $block = $m.Groups[1].Value
    $block = $block -replace 'href="index\.html"', ('href="' + $prefix + 'index.html"')
    $block = $block -replace 'href="strategies/index\.html"', ('href="' + $prefix + 'strategies/index.html"')
    $block = $block -replace 'href="bosses/index\.html"', ('href="' + $prefix + 'bosses/index.html"')
    $block = $block -replace 'href="mechanics/index\.html"', ('href="' + $prefix + 'mechanics/index.html"')
    $block = $block -replace 'href="tools/regex/index\.html"', ('href="' + $prefix + 'tools/regex/index.html"')
    $block = $block -replace 'href="uniques/index\.html"', ('href="' + $prefix + 'uniques/index.html"')
    return $block
  }

  Set-Content -Path $f.FullName -Value $t -Encoding UTF8 -NoNewline
}

Write-Output ('fixed footer links in ' + $files.Count + ' files')
