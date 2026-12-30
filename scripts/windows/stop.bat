@echo off
REM ============================================================================
REM  stop.bat  -  tear down (counterpart to start.bat and start-usbipd.bat)
REM
REM  Stops/removes the container. Where usbipd-win is installed it also
REM  detaches the receiver's USB from WSL, so the receiver returns to Windows.
REM
REM  Does NOT require administrator (like detach.bat). Docker Desktop / WSL are
REM  left running and the usbipd bind is kept, so the next start stays quick.
REM ============================================================================
setlocal

set "LIB=%~dp0lib"

powershell -NoProfile -ExecutionPolicy Bypass -File "%LIB%\stop-container.ps1" || goto :error
REM  Only the usbipd path attaches the receiver to WSL. Without usbipd-win
REM  there is nothing to detach, and usb-detach.ps1 would fail on its absence.
REM  (goto, not a parenthesised block: %errorlevel% inside one is expanded
REM  when the block is parsed, before `where` has run.)
where usbipd >nul 2>&1
if errorlevel 1 goto :done
powershell -NoProfile -ExecutionPolicy Bypass -File "%LIB%\usb-detach.ps1" || goto :error

:done

echo.
echo Done.
pause
exit /b 0

:error
echo.
echo An error occurred. Check the message above and docs\ja\90-troubleshooting.
pause
exit /b 1
