@echo off
setlocal
cd /d "%~dp0"
if not exist ".env.local" (
  echo Missing .env.local
  echo Copy .env.local.example to .env.local, then run this script again.
  pause
  exit /b 1
)
where docker >nul 2>nul
if errorlevel 1 (
  echo Docker Desktop / Docker CLI was not found. Install and start Docker Desktop first.
  pause
  exit /b 1
)
docker info >nul 2>nul
if errorlevel 1 (
  echo Docker Desktop is not running. Start it and try again.
  pause
  exit /b 1
)
echo Starting DocuMind AI...
docker compose -f docker-compose.local.yml up -d --build
if errorlevel 1 (
  echo Startup failed. Check the Docker Desktop logs.
  pause
  exit /b 1
)
echo.
echo DocuMind AI: http://localhost:8080
echo API docs:    http://localhost:8080/api/docs
echo.
pause
