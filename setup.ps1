# GiftyCard Smart Contracts - Complete Installation Script
# Run this script in PowerShell on Windows

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "GiftyCard Smart Contracts Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Node.js is installed
Write-Host "[1/6] Checking Node.js installation..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version
    Write-Host "✓ Node.js is installed: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Node.js is not installed. Please install from https://nodejs.org/" -ForegroundColor Red
    exit 1
}

# Check if Python is installed
Write-Host ""
Write-Host "[2/6] Checking Python installation..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "✓ Python is installed: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Python is not installed. Please install from https://www.python.org/downloads/" -ForegroundColor Red
    exit 1
}

# Install Node.js dependencies
Write-Host ""
Write-Host "[3/6] Installing Node.js dependencies (Hardhat, Chainlink, etc.)..." -ForegroundColor Yellow
if (Test-Path "node_modules") {
    Write-Host "Node modules already exist. Skipping..." -ForegroundColor Cyan
} else {
    npm install --legacy-peer-deps
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Node.js dependencies installed successfully" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed to install Node.js dependencies" -ForegroundColor Red
        exit 1
    }
}

# Install Foundry
Write-Host ""
Write-Host "[4/6] Installing Foundry (Forge, Cast, Anvil)..." -ForegroundColor Yellow
try {
    $forgeVersion = forge --version 2>&1
    if ($forgeVersion) {
        Write-Host "✓ Foundry is already installed" -ForegroundColor Green
    }
} catch {
    Write-Host "Installing Foundry..." -ForegroundColor Cyan
    
    # Check if foundryup exists
    $foundryupExists = Get-Command foundryup -ErrorAction SilentlyContinue
    if ($foundryupExists) {
        foundryup
    } else {
        # Download and install Foundry
        $installerUrl = "https://raw.githubusercontent.com/foundry-rs/foundry/main/forgeup/install.ps1"
        $installerPath = Join-Path $PSScriptRoot "install-foundry.ps1"
        
        try {
            Invoke-WebRequest -Uri $installerUrl -OutFile $installerPath
            & $installerPath
            
            # Add to PATH for current session
            $foundryBinPath = "$env:USERPROFILE\.foundry\bin"
            if (Test-Path $foundryBinPath) {
                $env:Path += ";$foundryBinPath"
                foundryup
            }
        } catch {
            Write-Host "Warning: Could not auto-install Foundry. Please install manually from https://book.getfoundry.sh/" -ForegroundColor Yellow
        }
    }
}

# Install Slither and Mythril
Write-Host ""
Write-Host "[5/6] Installing Slither and Mythril (security analysis tools)..." -ForegroundColor Yellow

# Check if pip is available
try {
    pip --version 2>&1 | Out-Null
    
    # Install Slither
    Write-Host "Installing Slither..." -ForegroundColor Cyan
    pip install slither-analyzer --upgrade --user
    
    # Install Mythril
    Write-Host "Installing Mythril..." -ForegroundColor Cyan
    pip install mythril --upgrade --user
    
    Write-Host "✓ Security analysis tools installed successfully" -ForegroundColor Green
} catch {
    Write-Host "Warning: Could not install Python tools. Make sure pip is available." -ForegroundColor Yellow
}

# Install frontend dependencies
Write-Host ""
Write-Host "[6/6] Installing frontend dependencies..." -ForegroundColor Yellow
if (Test-Path "frontend") {
    Set-Location frontend
    if (Test-Path "node_modules") {
        Write-Host "Frontend node modules already exist. Skipping..." -ForegroundColor Cyan
    } else {
        npm install --legacy-peer-deps
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ Frontend dependencies installed successfully" -ForegroundColor Green
        } else {
            Write-Host "✗ Failed to install frontend dependencies" -ForegroundColor Red
        }
    }
    Set-Location ..
} else {
    Write-Host "Warning: frontend directory not found" -ForegroundColor Yellow
}

# Verify installations
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Verifying Installations..." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Hardhat
try {
    $hardhatVersion = npx hardhat --version 2>&1 | Select-Object -First 1
    Write-Host "✓ Hardhat: $hardhatVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Hardhat: Not installed" -ForegroundColor Red
}

# Foundry
try {
    $forgeVersion = forge --version 2>&1 | Select-Object -First 1
    Write-Host "✓ Foundry (Forge): $forgeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Foundry (Forge): Not installed" -ForegroundColor Red
}

# Slither
try {
    $slitherVersion = slither --version 2>&1
    Write-Host "✓ Slither: $slitherVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Slither: Not installed" -ForegroundColor Red
}

# Mythril
try {
    $mythVersion = myth --version 2>&1
    Write-Host "✓ Mythril: $mythVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Mythril: Not installed" -ForegroundColor Red
}

# Frontend
if (Test-Path "frontend/node_modules") {
    Write-Host "✓ Frontend: Dependencies installed" -ForegroundColor Green
} else {
    Write-Host "✗ Frontend: Dependencies not installed" -ForegroundColor Red
}

# Chainlink
if (Test-Path "node_modules/@chainlink") {
    Write-Host "✓ Chainlink Contracts: Installed" -ForegroundColor Green
} else {
    Write-Host "✗ Chainlink Contracts: Not installed" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Copy .env.example to .env and configure your environment variables" -ForegroundColor White
Write-Host "2. Run 'npm run compile' to compile contracts" -ForegroundColor White
Write-Host "3. Run 'npm run test' to run tests" -ForegroundColor White
Write-Host "4. Run 'npm run analyze:slither' for security analysis" -ForegroundColor White
Write-Host "5. Run 'npm run frontend' to start the web interface" -ForegroundColor White
Write-Host ""
Write-Host "For detailed instructions, see SETUP_GUIDE.md" -ForegroundColor Cyan
Write-Host ""
