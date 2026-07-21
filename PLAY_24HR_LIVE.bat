@echo off
setlocal
cd /d "%~dp0"
where node >nul 2>nul
if %errorlevel%==0 (
  start "24HR LIVE Server" /min cmd /c "node server.mjs"
  timeout /t 2 /nobreak >nul
  start "" "http://127.0.0.1:4173"
) else (
  echo Node.js was not found. Opening the self-contained game directly.
  start "" "%~dp0index.html"
)
endlocal
