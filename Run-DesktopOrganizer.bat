@echo off
setlocal
cd /d "%~dp0"
echo Desktop Organizer
echo.
echo 1. Preview only
echo 2. Organize desktop files
echo 3. Organize desktop files and folders
echo.
set /p choice=Choose 1, 2, or 3: 

if "%choice%"=="1" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0DesktopOrganizer.ps1"
) else if "%choice%"=="2" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0DesktopOrganizer.ps1" -Execute
) else if "%choice%"=="3" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0DesktopOrganizer.ps1" -Execute -IncludeFolders
) else (
    echo Invalid choice.
)

echo.
pause
