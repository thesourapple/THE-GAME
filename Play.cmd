@echo off
setlocal
pushd "%~dp0"
set "ENGINE=%~dp0..\Godot-4.8\Godot_v4.8-stable_win64.exe"
if not exist "%ENGINE%" set "ENGINE=godot"
set "NEEDS_IMPORT="
for %%G in (drum_ramp east_verge near_fence fuel_tin line_filter start_battery field_items field_faces district_road bike outlander room_home room_garage room_market room_plant bay_pickup bay_view bay_trim horizon canopy store_trim station_front station_detail station_apron station_pickup shop_detail canopy_lip traffic hero walker limper runner driver rider) do (
  if not exist ".godot\imported\%%G.png-*.ctex" set "NEEDS_IMPORT=1"
)
if defined NEEDS_IMPORT (
  "%ENGINE%" --headless --path . --import
  if errorlevel 1 goto error
)
if /i "%~1"=="actors" (
  "%ENGINE%" --path . --max-fps 60 --audio-driver Dummy --script res://tests/cast_preview.gd
) else if /i "%~1"=="traffic" (
  "%ENGINE%" --path . --script res://tests/traffic_preview.gd
) else if /i "%~1"=="store" (
  "%ENGINE%" --path . --script res://tests/workshop_preview.gd -- --store
) else if /i "%~1"=="workshop" (
  "%ENGINE%" --path . --script res://tests/workshop_preview.gd
) else (
  "%ENGINE%" --path .
)
if errorlevel 1 goto error
popd
exit /b 0
:error
echo Open project.godot in Godot 4.8 and press F5.
pause
popd
exit /b 1
