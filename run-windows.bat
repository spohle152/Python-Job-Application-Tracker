@echo off
rem One-click runner for Windows.
rem Double-click this file to install dependencies and launch the Job Application Tracker.

setlocal EnableExtensions
cd /d "%~dp0"

echo ============================================
echo   Job Application Tracker - Windows launcher
echo ============================================
echo.

rem --- Locate a Python 3 interpreter -------------------------------------------
set "PY="
py -3 --version >nul 2>nul && set "PY=py -3"
if not defined PY (
    python --version >nul 2>nul && set "PY=python"
)
if not defined PY (
    echo [ERROR] Python 3 was not found on your PATH.
    echo         Install it from https://www.python.org/downloads/ and be sure to
    echo         tick "Add python.exe to PATH" during setup, then run this again.
    echo.
    pause
    exit /b 1
)

rem --- Create the virtual environment on first run ---------------------------
if not exist ".venv\Scripts\python.exe" (
    echo Creating virtual environment in .venv ...
    %PY% -m venv .venv
    if errorlevel 1 (
        echo [ERROR] Could not create the virtual environment.
        echo.
        pause
        exit /b 1
    )
)

set "VENV_PY=.venv\Scripts\python.exe"

rem --- Install / refresh dependencies when requirements.txt changes ----------
set "NEEDS_INSTALL=1"
if exist ".venv\requirements.lock" (
    fc /b "requirements.txt" ".venv\requirements.lock" >nul 2>nul && set "NEEDS_INSTALL="
)

if defined NEEDS_INSTALL (
    echo Installing dependencies ...
    "%VENV_PY%" -m pip install --upgrade pip
    "%VENV_PY%" -m pip install -r requirements.txt
    if errorlevel 1 (
        echo [ERROR] Dependency installation failed.
        echo.
        pause
        exit /b 1
    )
    copy /y "requirements.txt" ".venv\requirements.lock" >nul
)

rem --- Launch --------------------------------------------------------------------
echo.
echo Starting Job Application Tracker ...
echo (Keep this window open while using the app. Close the app window to quit.)
echo.
"%VENV_PY%" app.py
set "EXIT_CODE=%errorlevel%"

if not "%EXIT_CODE%"=="0" (
    echo.
    echo [ERROR] The app exited with code %EXIT_CODE%.
    pause
)

endlocal
exit /b %EXIT_CODE%
