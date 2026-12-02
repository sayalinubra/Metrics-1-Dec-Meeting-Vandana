@echo off
REM Opens the Reddit Reply Impact dashboard in your browser.
REM If it isn't running yet, starts it first in a minimised window (closing that window stops the dashboard).
cd /d "%~dp0"

powershell -NoProfile -Command "try { Invoke-WebRequest -UseBasicParsing http://localhost:8501/_stcore/health -TimeoutSec 2 | Out-Null; exit 0 } catch { exit 1 }"
if not errorlevel 1 goto open

start "Reddit Reply Impact - keep this window open while you use the dashboard" /min ".venv\Scripts\python.exe" -m streamlit run dashboard.py --server.headless true --server.port 8501

REM wait up to 40 seconds for it to be ready
powershell -NoProfile -Command "for ($i = 0; $i -lt 40; $i++) { try { Invoke-WebRequest -UseBasicParsing http://localhost:8501/_stcore/health -TimeoutSec 2 | Out-Null; exit 0 } catch { Start-Sleep -Seconds 1 } }; exit 1"
if errorlevel 1 (
  echo The dashboard didn't start. Open the minimised window to see why.
  pause
  exit /b 1
)

:open
start "" http://localhost:8501
