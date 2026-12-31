@echo off
setlocal EnableExtensions
title Project Shinbun Launcher
cd /d "%~dp0"

set "VENV_DIR=.venv"
set "VENV_PY=%VENV_DIR%\Scripts\python.exe"
set "VENV_PYW=%VENV_DIR%\Scripts\pythonw.exe"

rem Fast path: launch immediately if local virtualenv is already set up.
if exist "%VENV_PY%" (
    "%VENV_PY%" -c "import PIL, numpy, converter" >nul 2>&1
    if not errorlevel 1 goto :check_tk_and_launch
)

echo ========================================================
echo   Project Shinbun - First-Time Setup Check
echo ========================================================
echo.

rem Locate system Python 3
set "SYS_PY="
where py >nul 2>&1
if not errorlevel 1 (
    py -3 -c "import sys; raise SystemExit(0 if sys.version_info >= (3,8) else 1)" >nul 2>&1
    if not errorlevel 1 set "SYS_PY=py -3"
)
if not defined SYS_PY (
    where python >nul 2>&1
    if not errorlevel 1 (
        python -c "import sys; raise SystemExit(0 if sys.version_info >= (3,8) else 1)" >nul 2>&1
        if not errorlevel 1 set "SYS_PY=python"
    )
)

if not defined SYS_PY (
    echo Python 3.8+ was not found on your system.
    where winget >nul 2>&1
    if not errorlevel 1 (
        choice /C YN /M "Install Python 3.12 now using winget"
        if errorlevel 2 goto :no_python
        winget install --id Python.Python.3.12 -e --accept-source-agreements --accept-package-agreements
        echo.
        echo Please close this window and double-click "Launch Shinbun.bat" again so PATH updates take effect.
        pause
        exit /b 0
    )
:no_python
    echo Please install Python 3.8+ from https://www.python.org/downloads/
    echo (Check "Add python.exe to PATH" during installation.)
    pause
    exit /b 1
)

if not exist "%VENV_PY%" (
    choice /C YN /M "Create local .venv and install dependencies (Pillow, numpy, project-shinbun)"
    if errorlevel 2 (
        echo Setup cancelled.
        pause
        exit /b 1
    )
    echo Creating virtual environment...
    %SYS_PY% -m venv "%VENV_DIR%"
    if errorlevel 1 (
        echo Failed to create virtual environment.
        pause
        exit /b 1
    )
) else (
    choice /C YN /M "Install/update missing Python dependencies (Pillow, numpy, project-shinbun)"
    if errorlevel 2 (
        echo Setup cancelled.
        pause
        exit /b 1
    )
)

echo Installing Python dependencies...
"%VENV_PY%" -m pip install --upgrade pip >nul 2>&1
"%VENV_PY%" -m pip install -e .
if errorlevel 1 (
    echo Dependency installation failed.
    pause
    exit /b 1
)

rem Optional FFmpeg check for synthesized .ogg BGM
where ffmpeg >nul 2>&1
if errorlevel 1 (
    echo.
    echo Optional: FFmpeg was not found. Without it, audio falls back to .wav SFX + .mid BGM.
    where winget >nul 2>&1
    if not errorlevel 1 (
        choice /C YN /M "Install FFmpeg now using winget for .ogg music synthesis"
        if not errorlevel 2 (
            winget install --id Gyan.FFmpeg -e --accept-source-agreements --accept-package-agreements
        )
    ) else (
        echo You can install FFmpeg later from https://ffmpeg.org/download.html
    )
)

:check_tk_and_launch
"%VENV_PY%" -c "import tkinter" >nul 2>&1
if errorlevel 1 (
    echo.
    echo tkinter is not installed in this Python build.
    echo Re-run the Python installer and enable "tcl/tk and IDLE".
    pause
    exit /b 1
)

if exist "%VENV_PYW%" (
    start "" "%VENV_PYW%" -m converter gui
) else (
    start "" "%VENV_PY%" -m converter gui
)
exit /b 0
