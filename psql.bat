@echo off
chcp 65001 >nul
cd /d "%~dp0"
rem Docker icindeki PostgreSQL sunucusuna psql ile baglanir
docker compose exec -e PGCLIENTENCODING=UTF8 db psql -U arac_app -d arac_talep
