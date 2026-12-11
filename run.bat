@echo off
REM run.bat - starts the backend and the frontend, then opens the browser.
REM To stop the app, close the two server windows.

cd /d "%~dp0"
if not exist "backend\venv\Scripts\python.exe" goto need_setup
if not exist "frontend\node_modules" goto need_setup

REM If the database is missing (e.g. you deleted it to reset the demo), create it again.
if not exist "backend\uniresolve.db" (
  echo Database not found - creating it with the demo accounts...
  pushd backend
  venv\Scripts\python.exe seed.py
  popd
)

echo Starting the backend  on http://127.0.0.1:8000 ...
start "UniResolve backend" /D "%~dp0backend" cmd /k venv\Scripts\python.exe -m uvicorn main:app --reload --port 8000

echo Starting the frontend on http://localhost:5173 ...
start "UniResolve frontend" /D "%~dp0frontend" cmd /k npm run dev

echo Waiting a few seconds for both servers to start...
timeout /t 6 /nobreak >nul
start "" http://localhost:5173
echo.
echo The app is open in your browser. To stop it, close the two server windows.
timeout /t 5 >nul
exit /b 0

:need_setup
echo Please double-click setup.bat first (one-time install).
pause
exit /b 1
