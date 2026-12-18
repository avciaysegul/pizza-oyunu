@echo off
rem Tas Firin Pizzacisi: oyunu bu bilgisayardaki WebGL derlemesinden baslatir.
rem Cift tiklayin. Kucuk bir sunucu penceresi acilir ve oyun tarayicida baslar.
rem Oyunla isiniz bitince "Tas Firin sunucu" penceresini kapatin.

cd /d "%~dp0Derleme\WebGL"
if not exist index.html (
    echo Oyunun WebGL derlemesi bulunamadi: %~dp0Derleme\WebGL
    echo Once Unityde "Tas Firin - WebGL derle" ile derleyin.
    pause
    exit /b 1
)

where python >nul 2>nul
if errorlevel 1 (
    echo Python bulunamadi. Oyunu internetten acmak icin:
    echo https://avciaysegul.github.io/pizza-oyunu/unity/
    start "" "https://avciaysegul.github.io/pizza-oyunu/unity/"
    pause
    exit /b 1
)

start "Tas Firin sunucu" /min python -m http.server 8765 --bind 127.0.0.1
timeout /t 2 /nobreak >nul
start "" "http://localhost:8765/"
