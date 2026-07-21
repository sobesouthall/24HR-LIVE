@echo off
setlocal
set "ROOT=%~dp0"
set "GODOT=%ROOT%.tools\godot\Godot_v4.7-stable_win64.exe"

if not exist "%GODOT%" (
  echo Godot executable not found:
  echo %GODOT%
  pause
  exit /b 1
)

start "24HR LIVE" "%GODOT%" --path "%ROOT%godot"
endlocal
