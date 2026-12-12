@echo off
chcp 65001 >nul
cd /d "%~dp0"
rem Konteynerleri durdurur; veriler arac_pgdata biriminde kalir
docker compose stop
pause
