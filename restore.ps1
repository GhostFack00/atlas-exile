$src = 'C:\Users\hotto\Downloads\Telegram Desktop\poe2mori.ru.zip'
$dst = Join-Path (Get-Location).Path 'poe2-atlas'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$z = [System.IO.Compression.ZipFile]::OpenRead($src)
$files = @($z.Entries | Where-Object { $_.FullName.EndsWith('.html') })
foreach ($e in $files) {
  $sub = $e.FullName.Substring('poe2mori.ru/'.Length).Replace('/', '\')
  $target = Join-Path $dst $sub
  $dir = Split-Path $target
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $stream = $e.Open()
  $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::UTF8, $true)
  $text = $reader.ReadToEnd()
  $reader.Close()
  [System.IO.File]::WriteAllText($target, $text, (New-Object System.Text.UTF8Encoding($false)))
}
$z.Dispose()
Write-Output ('restored ' + $files.Count + ' html files')
