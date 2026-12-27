@echo off
setlocal
pushd "%~dp0"
set "MODE="
set "TEST="
if /i "%~1"=="test" (
  set "MODE=--audio-driver Dummy --windowed"
  set "TEST=-- --test"
)
set "GODOT=%~dp0..\Godot-4.8\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" set "GODOT=godot"
if not exist ".godot\imported\hero.png-*.ctex" (
  "%GODOT%" --headless --path . --import
  if errorlevel 1 goto error
)
"%GODOT%" --path . --log-file .godot/survivor-preview.log --rendering-method gl_compatibility --resolution 1280x720 %MODE% --script res://side/source/survivor/preview.gd %TEST%
if errorlevel 1 goto error
popd
exit /b 0
:error
echo Survivor preview failed. Check Godot 4.8 and .godot\survivor-preview.log.
if not defined TEST pause
popd
exit /b 1
