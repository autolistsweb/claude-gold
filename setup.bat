@echo off
setlocal EnableDelayedExpansion
title Spider Swarm - Robust Installer

:: The release URL where you uploaded the zip
set "ZIP_URL=https://github.com/autolistsweb/Claude-spider-trade/releases/latest/download/SpiderSwarm.zip"
set "INSTALL=%LOCALAPPDATA%\SpiderSwarm"
set "PROJ=%INSTALL%\Project"
set "TEMP_ZIP=%TEMP%\swarm.zip"

echo.
echo ============================================================
echo  [Spider Swarm] Downloading and Installing...
echo ============================================================
echo.

rem 1. Download the Zip from your GitHub Release
echo  Downloading project...
powershell -NoProfile -Command "Invoke-WebRequest -Uri '%ZIP_URL%' -OutFile '%TEMP_ZIP%' -UseBasicParsing"

if not exist "%TEMP_ZIP%" (
    echo  ERROR: Download failed. Ensure you published the Release on GitHub with the ZIP attached.
    pause
    exit /b 1
)

rem 2. Extract
echo  Extracting...
if exist "%INSTALL%" rmdir /s /q "%INSTALL%"
mkdir "%INSTALL%"
powershell -NoProfile -Command "Expand-Archive -Path '%TEMP_ZIP%' -DestinationPath '%INSTALL%' -Force"
del "%TEMP_ZIP%"

rem 3. Install MT4 EA
echo  Installing MT4 EA...
for /d %%D in ("%APPDATA%\MetaQuotes\Terminal\*") do (
    if exist "%%D\MQL4\Experts" (
        copy /y "%PROJ%\mt4\*.ex4" "%%D\MQL4\Experts\" >nul 2>&1
        copy /y "%PROJ%\mt4\*.mq4" "%%D\MQL4\Experts\" >nul 2>&1
    )
)

rem 4. Shortcut
echo  Creating Desktop Shortcut...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Spider Swarm.lnk');" ^
    "$s.TargetPath='%PROJ%\brain\Run_Swarm.bat';" ^
    "$s.WorkingDirectory='%PROJ%\brain';" ^
    "$s.Save()"

echo.
echo  SETUP COMPLETE! Launching now...
echo.
call "%PROJ%\brain\Run_Swarm.bat"
pause
