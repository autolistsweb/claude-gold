@echo off
setlocal EnableDelayedExpansion
title Spider Swarm - Installer
rem ============================================================
rem  Spider Swarm standalone installer bootstrap.
rem  1. Checks for Git (required for download).
rem  2. Downloads the project from GitHub.
rem  3. Locates MetaTrader 4 / 5 data folders.
rem  4. Installs the Expert Advisor and scripts.
rem  5. Configures the brain/GUI connection.
rem  6. Creates a desktop icon for one-click startup.
rem ============================================================

set "REPO=https://github.com/autolistsweb/claude-gold.git"
set "INSTALL=%LOCALAPPDATA%\SpiderSwarm"
set "PROJ=%INSTALL%\Project"

echo.
echo  [Spider Swarm] Standalone Installer
echo  ----------------------------------
echo.

rem ---------- 1. prerequisites ---------------------------------------
where git >nul 2>&1
if errorlevel 1 (
    echo  Git not found. Please install Git from https://git-scm.com/download/win
    echo  Then run this installer again.
    pause
    exit /b 1
)

rem ---------- 2. download project -------------------------------------
echo  Downloading files from GitHub...
if exist "%INSTALL%" rmdir /s /q "%INSTALL%"
mkdir "%INSTALL%" 2>nul
git clone --depth 1 "%REPO%" "%PROJ%" >nul 2>&1
if not exist "%PROJ%\setup.bat" (
    echo  Download failed. Check your internet connection.
    pause
    exit /b 1
)

rem ---------- 3. MetaTrader setup -------------------------------------
echo  Locating MetaTrader data folders...
set "MT4="
for /d %%D in ("%APPDATA%\MetaQuotes\Terminal\*") do (
    if exist "%%D\MQL4\Experts" (
        if not defined MT4 set "MT4=%%D"
    )
)

if defined MT4 (
    echo  Found MT4 at !MT4!
    copy /y "%PROJ%\mt4\*.mq4" "!MT4!\MQL4\Experts\" >nul 2>&1
    copy /y "%PROJ%\mt4\*.ex4" "!MT4!\MQL4\Experts\" >nul 2>&1
    echo  EA installed to MT4.
)

rem ---------- 4. Launcher and Desktop Icon ----------------------------
echo  Creating shortcuts...
(
echo @echo off
echo title Spider Swarm Launch
echo cd /d "%PROJ%\brain"
echo if exist dist\SpiderSwarmBrain.exe (
echo     start "" dist\SpiderSwarmBrain.exe
echo ) else (
echo     start "" python bridge.py
echo )
echo if exist dist\SpiderSwarmGUI.exe (
echo     start "" dist\SpiderSwarmGUI.exe
echo ) else (
echo     start "" python gui.py
echo )
) > "%INSTALL%\Run_Swarm.bat"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Spider Swarm.lnk');" ^
    "$s.TargetPath='%INSTALL%\Run_Swarm.bat';" ^
    "$s.WorkingDirectory='%PROJ%';" ^
    "$s.Description='Launch Spider Swarm Trading Agents';" ^
    "$s.Save()" 2>nul

echo.
echo  Setup Complete!
echo  Check your Desktop for the 'Spider Swarm' icon.
echo.
echo  Your IG Demo Details are saved in the project folder:
echo  %PROJ%\ig_demo_accounts.txt
echo.
pause
