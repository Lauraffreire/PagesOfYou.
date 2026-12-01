@echo off
setlocal
cd /d "%~dp0"

powershell -NoProfile -Command "try { Invoke-WebRequest -UseBasicParsing -Uri 'http://localhost:5500/index.html' -TimeoutSec 2 | Out-Null } catch { exit 1 }"
if errorlevel 1 (
    start "Pages of You" /min python -m http.server 5500 --bind 127.0.0.1
)

powershell -NoProfile -Command "for ($attempt = 0; $attempt -lt 10; $attempt++) { try { Invoke-WebRequest -UseBasicParsing -Uri 'http://localhost:5500/index.html' -TimeoutSec 2 | Out-Null; exit 0 } catch { Start-Sleep -Milliseconds 300 } }; exit 1"
if errorlevel 1 (
    echo Nao foi possivel iniciar o Pages of You. Verifica se o Python esta disponivel.
    pause
    exit /b 1
)

start "" "http://localhost:5500/#area"
