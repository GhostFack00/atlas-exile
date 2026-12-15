@echo off
setlocal
cd /d "%~dp0"
echo Starting Atlas Exile local server...
echo Open: http://localhost:8080/
echo Press Ctrl+C to stop.
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$listener = New-Object System.Net.HttpListener; ^
   $listener.Prefixes.Add('http://localhost:8080/'); ^
   $listener.Start(); ^
   Write-Host 'Server running at http://localhost:8080/'; ^
   Start-Process 'http://localhost:8080/'; ^
   while ($listener.IsListening) { ^
     $ctx = $listener.GetContext(); ^
     $path = $ctx.Request.Url.LocalPath.TrimStart('/'); ^
     if ([string]::IsNullOrWhiteSpace($path)) { $path = 'index.html' }; ^
     $full = Join-Path (Get-Location) $path.Replace('/','\\'); ^
     if (Test-Path $full -PathType Leaf) { ^
       $bytes = [System.IO.File]::ReadAllBytes($full); ^
       $ext = [System.IO.Path]::GetExtension($full).ToLower(); ^
       $mime = switch ($ext) { '.html' {'text/html; charset=utf-8'} '.css' {'text/css; charset=utf-8'} '.js' {'application/javascript; charset=utf-8'} '.png' {'image/png'} '.jpg' {'image/jpeg'} '.jpeg' {'image/jpeg'} '.webp' {'image/webp'} '.svg' {'image/svg+xml'} '.gif' {'image/gif'} default {'application/octet-stream'} }; ^
       $ctx.Response.ContentType = $mime; ^
       $ctx.Response.OutputStream.Write($bytes,0,$bytes.Length); ^
     } else { ^
       $ctx.Response.StatusCode = 404; ^
       $msg = [System.Text.Encoding]::UTF8.GetBytes('Not found'); ^
       $ctx.Response.OutputStream.Write($msg,0,$msg.Length); ^
     }; ^
     $ctx.Response.OutputStream.Close(); ^
   }"
