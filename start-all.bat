@echo off
echo ========================================
echo   GIFTYCARD CRM + ERP SYSTEM STARTER
echo ========================================
echo.

:: Check if Docker is installed
where docker >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Docker is not installed!
    echo Please install Docker Desktop: https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
)

echo [1/4] Checking Docker...
docker --version
echo.

echo [2/4] Starting all services with Docker Compose...
echo This may take a few minutes on first run...
echo.

docker-compose up -d

if %errorlevel% neq 0 (
    echo [ERROR] Failed to start services
    pause
    exit /b 1
)

echo.
echo [3/4] Waiting for services to initialize...
timeout /t 10 /nobreak >nul
echo.

echo [4/4] Checking service status...
echo.

docker-compose ps

echo.
echo ========================================
echo   SERVICES ARE RUNNING!
echo ========================================
echo.
echo Access the following URLs in your browser:
echo.
echo   Main Application:  http://localhost:3000
echo   CRM System:        http://localhost:3002
echo   ERP System:        http://localhost:3003
echo   Backend API:       http://localhost:3001
echo   Blockchain:        http://localhost:8545
echo   Grafana:           http://localhost:3004 (admin/admin)
echo   Prometheus:        http://localhost:9090
echo   Kibana:            http://localhost:5601
echo.
echo ========================================
echo   META MASK CONFIGURATION
echo ========================================
echo.
echo Network Name:     Hardhat Local
echo RPC URL:          http://localhost:8545
echo Chain ID:         31337
echo Currency:         ETH
echo.
echo Test Account:
echo Address:  0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
echo Private Key: 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
echo.
echo ========================================
echo.
echo To stop all services: docker-compose down
echo To view logs:         docker-compose logs -f
echo.
pause
