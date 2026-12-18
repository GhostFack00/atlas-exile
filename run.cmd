@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"

echo ==========================================
echo   Atlas of Exile - local server / publish
echo ==========================================
echo.
echo [1] Run site locally (opens browser)
echo [2] Create private GitHub repo + publish (needs GitHub CLI login)
echo [3] Publish to EXISTING private GitHub repo (enter URL)
echo [4] Exit
echo.
set /p choice=Choose 1-4: 

if "%choice%"=="1" goto local
if "%choice%"=="2" goto create
if "%choice%"=="3" goto existing
goto end

:local
echo.
echo Starting local server at http://localhost:8080/
echo Press Ctrl+C to stop.
start "" "http://localhost:8080/"
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$listener = New-Object System.Net.HttpListener; ^
   $listener.Prefixes.Add('http://localhost:8080/'); ^
   $listener.Start(); ^
   while ($listener.IsListening) { ^
     $ctx = $listener.GetContext(); ^
     $path = $ctx.Request.Url.LocalPath.TrimStart('/'); ^
     if ([string]::IsNullOrWhiteSpace($path)) { $path = 'index.html' }; ^
     $full = Join-Path (Get-Location) $path.Replace('/','\\'); ^
     if (Test-Path $full -PathType Container) { $full = Join-Path $full 'index.html' }; ^
     if (Test-Path $full -PathType Leaf) { ^
       $bytes = [System.IO.File]::ReadAllBytes($full); ^
       $ext = [System.IO.Path]::GetExtension($full).ToLower(); ^
       $mime = switch ($ext) { '.html' {'text/html; charset=utf-8'} '.css' {'text/css; charset=utf-8'} '.js' {'application/javascript; charset=utf-8'} '.json' {'application/json; charset=utf-8'} '.png' {'image/png'} '.jpg' {'image/jpeg'} '.jpeg' {'image/jpeg'} '.webp' {'image/webp'} '.svg' {'image/svg+xml'} '.gif' {'image/gif'} default {'application/octet-stream'} }; ^
       $ctx.Response.ContentType = $mime; ^
       $ctx.Response.OutputStream.Write($bytes,0,$bytes.Length); ^
     } else { ^
       $ctx.Response.StatusCode = 404; ^
       $msg = [System.Text.Encoding]::UTF8.GetBytes('Not found'); ^
       $ctx.Response.OutputStream.Write($msg,0,$msg.Length); ^
     }; ^
     $ctx.Response.OutputStream.Close(); ^
   }"
goto end

:create
echo.
where gh >nul 2>nul
if errorlevel 1 (
  echo GitHub CLI (gh) is not installed.
  echo Install it from https://cli.github.com/ then run: gh auth login
  echo After that run this script again and choose option 2.
  echo.
  echo Alternative: choose option 3 and paste your private repo URL.
  pause
  goto end
)
set /p reponame=Repo name (default: atlas-exile): 
if "%reponame%"=="" set reponame=atlas-exile
echo Creating PRIVATE repo and pushing...
gh repo create %reponame% --private --source=. --remote=origin --push
if errorlevel 1 (
  echo.
  echo Failed. Make sure you are logged in: gh auth login
  pause
  goto end
)
echo Done. Repo created and pushed.
pause
goto end

:existing
echo.
set /p repourl=Paste your PRIVATE GitHub repo URL: 
if "%repourl%"=="" goto end
git remote remove origin 2>nul
git remote add origin %repourl%
git push -u origin main
if errorlevel 1 (
  echo.
  echo Push failed. Common fixes:
  echo - Make sure the repo exists and is empty
  echo - Make sure you have access (GitHub login/credentials)
  echo - If asked for password, use a GitHub Personal Access Token
  pause
  goto end
)
echo Done. Pushed to %repourl%
pause
goto end

:end
endlocal
