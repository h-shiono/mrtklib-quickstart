@echo off
REM ============================================================================
REM  mrtklib-quickstart  -  Windows entry point (default: Web Serial API)
REM
REM  Starts the mrtklib-docker-ui container and opens the UI in Microsoft Edge.
REM  The receiver stays with Windows: the UI opens its COM port from the
REM  browser (Web Serial API), so nothing is attached to WSL and no administrator
REM  privileges are needed.
REM
REM  To pass the receiver into the container instead (usbipd-win), for long
REM  unattended sessions, use start-usbipd.bat.
REM
REM  The actual work lives in lib\start-browser.ps1.
REM ============================================================================
setlocal

set "LIB=%~dp0lib"

powershell -NoProfile -ExecutionPolicy Bypass -File "%LIB%\start-browser.ps1" || goto :error

echo.
echo Done. If the browser did not open, open the address shown above in your browser.
pause
exit /b 0

:error
echo.
echo An error occurred. Check the message above and docs\ja\90-troubleshooting.
pause
exit /b 1
