@echo off
:: =============================================================================
:: HurkTech.NetworkDiag
:: Version : 1.00
:: Developer : Mat Banke
:: Description : Launcher for HurkTech.NetworkDiag
:: =============================================================================

title HurkTech.NetworkDiag v1.00

:: -----------------------------------------------------------------
:: Verify PowerShell exists
:: -----------------------------------------------------------------
where powershell.exe >nul 2>&1
if errorlevel 1 (
    echo.
    echo ERROR: Windows PowerShell was not found.
    echo.
    pause
    exit /b
)

:: -----------------------------------------------------------------
:: Check for Administrator privileges
:: -----------------------------------------------------------------
net session >nul 2>&1

if %errorlevel% neq 0 (
    echo.
    echo Requesting Administrator privileges...
    echo.

    powershell.exe -NoProfile -Command ^
        "Start-Process -FilePath '%~f0' -Verb RunAs"

    exit /b
)

:: -----------------------------------------------------------------
:: Verify project structure
:: -----------------------------------------------------------------
if not exist "%~dp0NetworkDiag.ps1" (
    cls
    echo.
    echo **********************************************
    echo ERROR
    echo.
    echo NetworkDiag.ps1 could not be found.
    echo.
    echo Make sure Start.bat is located in the
    echo HurkTech.NetworkDiag folder.
    echo **********************************************
    echo.
    pause
    exit /b
)

:: -----------------------------------------------------------------
:: Create folders if missing
:: -----------------------------------------------------------------
if not exist "%~dp0Reports" mkdir "%~dp0Reports"
if not exist "%~dp0Logs" mkdir "%~dp0Logs"
if not exist "%~dp0Assets" mkdir "%~dp0Assets"
if not exist "%~dp0Modules" mkdir "%~dp0Modules"

:: -----------------------------------------------------------------
:: Launch
:: -----------------------------------------------------------------
cls

echo.
echo ===========================================================
echo           HurkTech.NetworkDiag v1.00
echo ===========================================================
echo.
echo Starting...
echo.

powershell.exe ^
    -NoLogo ^
    -NoProfile ^
    -ExecutionPolicy Bypass ^
    -File "%~dp0NetworkDiag.ps1"

echo.
echo.
pause