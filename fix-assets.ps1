$root = Join-Path (Get-Location).Path 'poe2-atlas'
$files = Get-ChildItem $root -Recurse -Filter '*.html'

foreach ($f in $files) {
  $rel = $f.FullName.Substring($root.Length + 1).Replace('\', '/')
  $depth = ($rel.Split('/').Count - 1)
  $prefix = if ($depth -gt 0) { ('../' * $depth) } else { '' }
  $t = Get-Content -Raw -Encoding UTF8 $f.FullName

  foreach ($name in @('clean.css', 'clean.js', 'footer.css')) {
    $t = $t.Replace('href="assets/' + $name + '"', 'href="' + $prefix + 'assets/' + $name + '"')
    $t = $t.Replace('src="assets/' + $name + '"', 'src="' + $prefix + 'assets/' + $name + '"')
  }

  Set-Content -Path $f.FullName -Value $t -Encoding UTF8 -NoNewline
}

Write-Output ('fixed asset paths in ' + $files.Count + ' files')
