@echo off
setlocal
cd /d "%~dp0\..\.."
where godot >nul 2>&1
if errorlevel 1 (
  echo Godot CLI not found on PATH.
  exit /b 1
)
godot --path godot res://scenes/native/world_candidate.tscn
exit /b %errorlevel%
