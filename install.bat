@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0"

if not exist "backend\requirements.txt" goto missing_files
if not exist "frontend\package.json" goto missing_files

echo Checking Python 3.12...
call :find_python
if not errorlevel 1 goto python_ready

echo Python 3.12 not found. Installing with Windows Package Manager...
where winget >nul 2>&1
if errorlevel 1 goto python_missing
winget install --id Python.Python.3.12 --exact --source winget --accept-package-agreements --accept-source-agreements
call :find_python
if errorlevel 1 goto python_missing

:python_ready
%PYTHON312% --version
if errorlevel 1 goto error

echo Checking Node.js...
call :find_node
if not errorlevel 1 goto node_ready
echo Node.js or npm not found. Attempting automatic installation...
where winget >nul 2>&1
if errorlevel 1 goto node_missing
winget install --id OpenJS.NodeJS.LTS --exact --source winget --accept-package-agreements --accept-source-agreements
call :find_node
if errorlevel 1 goto node_missing
:node_ready
node --version
call npm --version

echo Checking Gemini API key...

powershell -NoProfile -Command "$ErrorActionPreference = 'Stop'; $path = 'backend/.env'; $lines = @(); if (Test-Path -LiteralPath $path) { $lines = @(Get-Content -LiteralPath $path) }; if ($lines -match '^\s*GEMINI_API_KEY\s*=\s*[^\s#]+') { Write-Host 'Existing API key preserved.'; exit 0 }; Write-Host 'Get your Gemini API key at https://aistudio.google.com/apikey'; $key = (Read-Host 'Enter your Gemini API key').Trim(); if ([string]::IsNullOrWhiteSpace($key)) { throw 'API key cannot be empty.' }; $lines = @($lines | Where-Object { $_ -notmatch '^\s*GEMINI_API_KEY\s*=' }); $lines += ('GEMINI_API_KEY=' + $key); [System.IO.File]::WriteAllLines((Join-Path (Get-Location).Path $path), [string[]]$lines, (New-Object System.Text.UTF8Encoding($false))); Write-Host 'API key saved locally.'"

if errorlevel 1 goto key_error

echo Installing backend dependencies...
if exist "backend\venv\Scripts\python.exe" (
    "backend\venv\Scripts\python.exe" -c "import sys; sys.exit(sys.version_info[:2] != (3, 12))" >nul 2>&1
    if errorlevel 1 (
        echo Replacing incompatible virtual environment...
        rmdir /s /q "backend\venv"
        if exist "backend\venv" goto venv_error
    )
)
%PYTHON312% -m venv backend\venv
if errorlevel 1 goto venv_error

"backend\venv\Scripts\python.exe" -m pip install -r backend\requirements.txt
if errorlevel 1 goto backend_error

echo Installing frontend dependencies...
cd frontend
call npm install
if errorlevel 1 goto frontend_error

echo.
echo Installation complete!
pause
exit /b 0

:python_missing
echo Python 3.12 could not be located or installed automatically.
echo Install Python 3.12 from https://www.python.org/downloads/release/python-31210/
echo Then run this installer again.
goto error

:find_python
set "PYTHON312="
py -3.12 -c "import sys; sys.exit(sys.version_info[:2] != (3, 12))" >nul 2>&1
if not errorlevel 1 (
    set "PYTHON312=py -3.12"
    exit /b 0
)
for %%P in ("%LOCALAPPDATA%\Programs\Python\Python312\python.exe" "%ProgramFiles%\Python312\python.exe") do (
    if exist "%%~P" (
        "%%~P" -c "import sys; sys.exit(sys.version_info[:2] != (3, 12))" >nul 2>&1
        if not errorlevel 1 (
            set PYTHON312="%%~P"
            exit /b 0
        )
    )
)
python -c "import sys; sys.exit(sys.version_info[:2] != (3, 12))" >nul 2>&1
if not errorlevel 1 (
    set "PYTHON312=python"
    exit /b 0
)
exit /b 1

:find_node
if exist "%ProgramFiles%\nodejs\node.exe" set "PATH=%ProgramFiles%\nodejs;%PATH%"
if exist "%LOCALAPPDATA%\Programs\nodejs\node.exe" set "PATH=%LOCALAPPDATA%\Programs\nodejs;%PATH%"
node --version >nul 2>&1
if errorlevel 1 exit /b 1
call npm --version >nul 2>&1
if errorlevel 1 exit /b 1
exit /b 0

:missing_files
echo Project files are missing. Extract the entire GitHub ZIP using Extract All.
echo Run install.bat from the extracted project folder.
goto error

:node_missing
echo Install the LTS version of Node.js from https://nodejs.org/en/download
echo Include npm and PATH options. Close this window and run install.bat again.
goto error

:key_error
echo Could not save the Gemini API key. Enter a nonempty key and check folder permissions.
echo Get a key at https://aistudio.google.com/apikey
goto error

:venv_error
echo Could not create or replace the Python environment.
echo Close running application windows and check folder permissions, then retry.
goto error

:backend_error
echo Python dependency installation failed. Check your internet connection and the error above.
echo If the error persists, share the error output with the project maintainer.
goto error

:frontend_error
echo Frontend dependency installation failed. Check your internet connection and the error above.
echo If the error persists, share the error output with the project maintainer.
goto error

:error
echo.
echo Installation failed. Check the error above.
pause
exit /b 1