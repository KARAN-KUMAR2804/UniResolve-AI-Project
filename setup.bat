@echo off
REM setup.bat - first-time install. Double-click it ONCE.
REM 1. creates the Python virtual environment   2. installs the backend libraries
REM 3. creates the database with demo data       4. installs the frontend packages

cd /d "%~dp0"
echo === UniResolve AI - first-time setup ===
echo.

REM ---- Check that Python 3.12+ and Node.js are installed ----
where python >nul 2>nul
if errorlevel 1 goto no_python
python -c "import sys; sys.exit(0 if sys.version_info >= (3, 12) else 1)"
if errorlevel 1 goto no_python
where npm >nul 2>nul
if errorlevel 1 goto no_node

echo [1/4] Creating the Python virtual environment (backend\venv)...
REM A venv copied from another computer does not work here, so remove a broken one first.
if exist "backend\venv\Scripts\python.exe" (
  backend\venv\Scripts\python.exe -c "import sys" >nul 2>nul || rmdir /s /q backend\venv
)
if not exist "backend\venv\Scripts\python.exe" python -m venv backend\venv
if not exist "backend\venv\Scripts\python.exe" goto failed

echo [2/4] Installing the backend libraries...
backend\venv\Scripts\python.exe -m pip install -r backend\requirements.txt
if errorlevel 1 goto failed

echo [3/4] Creating the database with demo data...
pushd backend
venv\Scripts\python.exe seed.py
if errorlevel 1 (popd & goto failed)
popd

echo [4/4] Installing the frontend packages (this can take a minute)...
pushd frontend
call npm install
if errorlevel 1 (popd & goto failed)
popd

echo.
echo === Setup finished. Now double-click run.bat ===
pause
exit /b 0

:no_python
echo [ERROR] Python 3.12 or newer was not found.
echo         Install it from https://www.python.org and tick "Add python.exe to PATH".
pause
exit /b 1

:no_node
echo [ERROR] Node.js was not found.
echo         Install the LTS version from https://nodejs.org
pause
exit /b 1

:failed
echo.
echo [ERROR] Setup stopped because the step above failed. Read the message above.
pause
exit /b 1
