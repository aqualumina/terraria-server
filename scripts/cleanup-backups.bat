@echo off
REM Script untuk cleanup backup Terraria
REM Jalankan dari folder terraria-server/scripts

cd /d %~dp0..
powershell -ExecutionPolicy Bypass -File scripts\cleanup-backups.ps1
pause
