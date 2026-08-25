@echo off
REM Script untuk restart server Terraria
REM Jalankan dari folder terraria-server/scripts

cd /d %~dp0..
powershell -ExecutionPolicy Bypass -File scripts\restart-server.ps1
pause
