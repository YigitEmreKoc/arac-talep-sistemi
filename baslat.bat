@echo off
chcp 65001 >nul
cd /d "%~dp0"
rem Araç Talep Sistemi — Docker ile başlatır (veritabanı + uygulama)
docker info >nul 2>&1
if errorlevel 1 (
    echo Docker Desktop aciliyor...
    start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    for /l %%i in (1,1,60) do (
        timeout /t 3 >nul
        docker info >nul 2>&1 && goto hazir
    )
    echo Docker Desktop acilamadi.
    goto hata
)
:hazir
docker compose up -d --build || goto hata
echo Uygulama hazirlaniyor...
for /l %%i in (1,1,40) do (
    curl -s -o nul http://127.0.0.1:5000/giris && goto acik
    timeout /t 2 >nul
)
echo Uygulama acilmadi. Ayrinti: docker compose logs app
goto hata
:acik
start "" http://localhost:5000/giris
echo Uygulama Docker uzerinde calisiyor. Kapatmak icin: durdur.bat
timeout /t 4 >nul
goto son
:hata
pause
:son
