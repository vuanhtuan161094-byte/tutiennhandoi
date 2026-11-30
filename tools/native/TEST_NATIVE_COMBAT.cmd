@echo off
setlocal
cd /d "%~dp0\..\.."
node tools/native/generate-basic-hit-fixture.mjs || exit /b 1
godot --headless --path godot --import || exit /b 1
godot --headless --path godot --script res://tests/native/native_basic_hit_smoke.gd || exit /b 1
exit /b 0
