@echo off
setlocal
title Voice Chat Ultimate Launcher
color 0A
cls

echo ==================================================
echo   VOICE CHAT LAUNCHER - SYSTEM INITIALIZATION
echo ==================================================
echo.

:: 1. VERIFICARE DOCKER
echo [1/6] Verific status Docker...
docker -v >nul 2>&1
if %errorlevel% neq 0 (
    color 0C
    echo.
    echo [EROARE] Docker nu este pornit!
    echo Te rog deschide Docker Desktop si incearca din nou.
    pause
    exit
)
echo [OK] Docker este activ.

:: 2. CURATARE AGRESIVA (Zombies)
echo.
echo [2/6] Curat procesele vechi...
echo --------------------------------------------------
docker rm -f chat-database >nul 2>&1
docker rm -f voice-chat-app >nul 2>&1
docker-compose down --remove-orphans >nul 2>&1
echo [OK] Sistem curat.

:: 3. PORNIRE
echo.
echo [3/6] Construiesc si pornesc serverul...
call docker-compose up -d --build

:: 4. CAUTARE LINK CLOUDFLARE
echo.
echo [4/6] Astept generarea link-ului securizat...
echo [INFO] Scanez log-urile (asteapta putin)...

:SEARCH_LOOP
for /f "usebackq tokens=*" %%A in (`powershell -Command "docker-compose logs tunnel 2>&1 | Select-String 'https://[a-zA-Z0-9-]+\.trycloudflare\.com' -AllMatches | Select-Object -ExpandProperty Matches | Select-Object -ExpandProperty Value | Select-Object -Last 1"`) do (
    set "TUNNEL_URL=%%A"
)

if defined TUNNEL_URL (
    goto FOUND
)

timeout /t 2 /nobreak >nul
goto SEARCH_LOOP

:FOUND
cls
echo ==================================================
echo          SISTEM ONLINE - CONEXIUNE REUSITA
echo ==================================================
echo.
echo [5/6] Link generat!
echo.
echo --------------------------------------------------
echo   LINK PUBLIC: %TUNNEL_URL%
echo --------------------------------------------------
echo.

:: 5. PAUZA DE STABILIZARE (AICI E MODIFICAREA)
echo [6/6] Stabilizare conexiune Cloudflare...
echo        (Asteptam 10 secunde pentru propagare)
echo.
timeout /t 10

echo.
echo [AUTO] Deschid browserul...

:: Deschide linkul
start %TUNNEL_URL%

echo.
echo [IMPORTANT]
echo 1. Nu inchide aceasta fereastra neagra!
echo 2. Trimite link-ul de mai sus prietenilor.
echo 3. Cand ai terminat, inchide fereastra si Docker va face curatenie.
echo.
pause