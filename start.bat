@echo off
setlocal
cd /d "%~dp0"

echo ==========================================
echo   Train Pulser - Starting Application
echo ==========================================
echo.

where python >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Python was not found in PATH. Please install Python 3.11+ and try again.
    pause
    exit /b 1
)

if not exist "data\model.joblib" (
    echo [NOTE] data\model.joblib not found.
    echo        To build the full historical DB and train the ML model, run:
    echo          python etl\clean.py
    echo          python live\feed.py backfill 2025-03-01 2026-10-31
    echo          python live\weather.py
    echo          python model\train.py ^&^& python model\backtest.py
    echo.
)

echo Starting Flask web server on http://127.0.0.1:5000 ...
start "Train Pulser - Web Server" cmd /k "python app.py"

ping -n 3 127.0.0.1 >nul

echo Starting live feed worker ...
start "Train Pulser - Live Feed" cmd /k "python live\feed.py live"

echo Opening http://127.0.0.1:5000 in your browser ...
start "" "http://127.0.0.1:5000"

echo.
echo Train Pulser is starting in two separate terminal windows.
echo Close those windows to stop the server and live feed.
endlocal
