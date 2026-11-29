@echo off
setlocal
cd /d "%~dp0\..\.."
node tools/native/generate-parity-fixtures.mjs || exit /b 1
godot --headless --path godot --import || exit /b 1
godot --headless --path godot --script res://tests/native/native_foundation_smoke.gd || exit /b 1
godot --headless --path godot res://scenes/native/world_candidate.tscn --quit-after 300 || exit /b 1
exit /b 0
