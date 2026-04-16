# GiftyCard Smart Contracts - Complete Setup Guide

This guide will walk you through installing and configuring all the necessary tools for developing, testing, analyzing, and deploying the GiftyCard smart contracts.

## Prerequisites

Before you begin, ensure you have the following installed:

- **Node.js** (v16 or higher): [Download here](https://nodejs.org/)
- **Python** (v3.8 or higher): [Download here](https://www.python.org/downloads/)
- **Git**: [Download here](https://git-scm.com/downloads)
- **Rust** (for Foundry): Will be installed automatically

---

## 1. Hardhat Installation ✅

Hardhat is already configured in this project. To install dependencies:

```bash
npm install --legacy-peer-deps
```

### Available Hardhat Commands:

```bash
# Compile contracts
npm run compile

# Run tests
npm run test

# Run test coverage
npm run test:coverage

# Start local blockchain
npm run node

# Deploy to local network
npm run deploy:local

# Deploy to Sepolia testnet
npm run deploy:testnet

# Clean build artifacts
npm run clean
```

### Manual Hardhat Commands:

```bash
# Compile
npx hardhat compile

# Test
npx hardhat test

# Console
npx hardhat console

# Run custom scripts
npx hardhat run scripts/deploy.js --network localhost
```

---

## 2. Foundry Installation ✅

Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.

### Installation (Windows):

```powershell
# Download and run the installer
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/foundry-rs/foundry/main/forgeup/install.ps1' -OutFile 'install-foundry.ps1'
.\install-foundry.ps1

# After installation, restart your terminal and run:
foundryup
```

### Installation (Alternative - Manual):

```bash
# Using cargo (Rust package manager)
cargo install --git https://github.com/foundry-rs/foundry foundry-cli anvil cast --locked
```

### Verify Installation:

```bash
forge --version
cast --version
anvil --version
```

### Available Foundry Commands:

```bash
# Build contracts
forge build

# Run tests
forge test

# Run tests with verbose output
forge test -vvv

# Gas snapshot
forge snapshot

# Format contracts
forge fmt

# Start local test node
anvil

# Deploy contract
cast send <address> --private-key <key>

# Call contract function
cast call <address> "functionName()(uint256)"
```

### Foundry Testing:

```bash
# Run all tests
forge test

# Run specific test file
forge test --match-path test/YourTest.t.sol

# Run tests with gas report
forge test --gas-report

# Run invariant tests
forge test --mc InvariantTest
```

---

## 3. Slither Installation ✅

Slither is a Solidity static analysis framework for finding bugs and performing code review.

### Installation:

```bash
# Install via pip
pip install slither-analyzer

# Verify installation
slither --version
```

### Usage:

```bash
# Run analysis on entire project
slither .

# Run analysis on specific contract
slither contracts/GiftyCard.sol

# Generate JSON report
slither . --json slither-report.json

# Check for specific issue types
slither . --filter reentrancy

# Print human-readable summary
slither . --print human-summary

# Print inheritance graph
slither . --print inheritance

# Print control flow graph
slither . --print cfg
```

### Common Slither Commands:

```bash
# Detect all detectors
slither . --detect all

# Detect reentrancy vulnerabilities
slither . --detect reentrancy-eth,reentrancy-benign,reentrancy-unlimited-gas

# Detect unchecked return values
slither . --detect unchecked-transfer

# Generate DOT files for CFG
slither . --print cfg:GiftyCard.sol
```

---

## 4. Mythril Installation ✅

Mythril is a security analysis tool for EVM bytecode that uses symbolic execution to detect vulnerabilities.

### Installation:

```bash
# Install via pip
pip install mythril

# Verify installation
myth --version
```

### Usage:

```bash
# Analyze specific contract
myth analyze contracts/GiftyCard.sol

# Analyze with maximum states
myth analyze contracts/GiftyCard.sol --max-depth 100

# Generate JSON report
myth analyze contracts/GiftyCard.sol -o json > myth-report.json

# Check for specific vulnerability types
myth analyze contracts/GiftyCard.sol --query-module vulnerability

# Analyze compiled bytecode
myth analyze -f bytecode.txt

# Use with RPC for on-chain analysis
myth analyze -a 0xContractAddress --rpc https://mainnet.infura.io/v3/YOUR_KEY
```

### Advanced Mythril Options:

```bash
# Enable all checkers
myth analyze contracts/GiftyCard.sol --enable-all-checkers

# Limit analysis time (in seconds)
myth analyze contracts/GiftyCard.sol --execution-timeout 300

# Show execution tree
myth analyze contracts/GiftyCard.sol --show-mutation-log

# Analyze from Truffle/Hardhat project
myth analyze contracts/GiftyCard.sol --solc-json hardhat.config.js
```

---

## 5. Frontend Setup ✅

The frontend is a React application for interacting with the smart contracts.

### Installation:

```bash
cd frontend
npm install
```

### Running the Frontend:

```bash
# Development mode
npm start

# Build for production
npm run build

# Run tests
npm test

# Eject from Create React App (advanced)
npm run eject
```

### Frontend Features:

- **React** for UI components
- **Ethers.js v6** for blockchain interaction
- **Chainlink integration** for price feeds
- **WalletConnect** support
- **Responsive design**

### Connecting to Networks:

1. **Local Development**: 
   - Start local node: `npm run node`
   - Deploy contracts: `npm run deploy:local`
   - Start frontend: `npm run frontend`

2. **Testnet (Sepolia)**:
   - Deploy: `npm run deploy:testnet`
   - Connect MetaMask to Sepolia
   - Use deployed contract addresses

---

## 6. Chainlink Price Feed Integration ✅

Chainlink price feeds are already integrated into the project.

### Installed Packages:

```json
{
  "@chainlink/contracts": "^1.1.0"
}
```

### Contract: `ChainlinkPriceFeed.sol`

This contract provides:

- Real-time price monitoring
- Multiple token support
- Price staleness detection
- Automatic price feed management

### Available Price Feeds:

**Sepolia Testnet:**
- ETH/USD: `0x694AA1769357215DE4FAC081bf1f309aDC325306`

**Ethereum Mainnet:**
- ETH/USD: `0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419`

### Finding More Price Feeds:

Visit [Chainlink Data Feeds](https://docs.chain.link/data-feeds/price-feeds/addresses) for complete list of available feeds.

### Usage Example:

```solidity
// In your contract
import "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

AggregatorV3Interface internal priceFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);

(
    uint80 roundID,
    int256 price,
    uint256 startedAt,
    uint256 updatedAt,
    uint80 answeredInRound
) = priceFeed.latestRoundData();
```

---

## Complete Installation Script

### Windows (PowerShell):

```powershell
# Install Node.js dependencies
npm install --legacy-peer-deps

# Install Foundry
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/foundry-rs/foundry/main/forgeup/install.ps1' -OutFile 'install-foundry.ps1'
.\install-foundry.ps1
foundryup

# Install Python tools
pip install slither-analyzer mythril

# Install frontend dependencies
cd frontend
npm install
cd ..

# Verify installations
npx hardhat --version
forge --version
slither --version
myth --version
```

### Linux/Mac (Bash):

```bash
#!/bin/bash

# Install Node.js dependencies
npm install --legacy-peer-deps

# Install Foundry
curl -L https://foundry.paradigm.xyz | bash
foundryup

# Install Python tools
pip3 install slither-analyzer mythril

# Install frontend dependencies
cd frontend && npm install && cd ..

# Verify installations
npx hardhat --version
forge --version
slither --version
myth --version

echo "✅ All tools installed successfully!"
```

---

## Environment Configuration

Copy the `.env.example` file and fill in your values:

```bash
cp .env.example .env
```

### Required Environment Variables:

```env
# Your wallet private key (without 0x prefix for some tools)
PRIVATE_KEY=your_private_key_here

# API Keys
ETHERSCAN_API_KEY=your_etherscan_api_key
INFURA_API_KEY=your_infura_api_key
ALCHEMY_API_KEY=your_alchemy_api_key

# Network URLs (if needed)
MAINNET_URL=https://eth-mainnet.g.alchemy.com/v2/YOUR_KEY
SEPOLIA_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_KEY
```

---

## Quick Start Guide

### 1. Compile Contracts:

```bash
npm run compile
# or
forge build
```

### 2. Run Tests:

```bash
npm run test
# or
forge test -vvv
```

### 3. Run Security Analysis:

```bash
# Slither
npm run analyze:slither

# Mythril
npm run analyze:mythril
```

### 4. Deploy Locally:

```bash
# Terminal 1: Start local node
npm run node

# Terminal 2: Deploy contracts
npm run deploy:local

# Terminal 3: Start frontend
npm run frontend
```

### 5. Deploy to Testnet:

```bash
npm run deploy:testnet
```

---

## Troubleshooting

### Hardhat Issues:

```bash
# Clear cache
npx hardhat clean

# Reinstall dependencies
rm -rf node_modules package-lock.json
npm install --legacy-peer-deps
```

### Foundry Issues:

```bash
# Update Foundry
foundryup

# Clear cache
rm -rf cache_forge out
forge build
```

### Slither Issues:

```bash
# Reinstall
pip uninstall slither-analyzer
pip install slither-analyzer

# Install solc if missing
pip install py-solc-x
python -m solcx.install v0.8.20
```

### Mythril Issues:

```bash
# Reinstall
pip uninstall mythril
pip install mythril

# Install solc
pip install py-solc-x
```

### Frontend Issues:

```bash
cd frontend
rm -rf node_modules package-lock.json
npm install
```

---

## Project Structure

```
GIFTYCARD-SMARTCONTRACTS/
├── contracts/              # Smart contract source files
│   ├── GiftyCard.sol      # Main contract
│   ├── ChainlinkPriceFeed.sol  # Price monitoring
│   └── ...                # Other contracts
├── test/                   # Hardhat tests
├── tests/                  # Foundry tests
├── deploy/                 # Deployment scripts
├── frontend/               # React frontend
│   ├── src/               # Source code
│   └── package.json       # Frontend dependencies
├── scripts/                # Utility scripts
├── hardhat.config.js       # Hardhat configuration
├── foundry.toml           # Foundry configuration
├── slither.config.json    # Slither configuration
└── package.json           # Project dependencies
```

---

## Additional Resources

- **Hardhat Docs**: https://hardhat.org/docs
- **Foundry Book**: https://book.getfoundry.sh/
- **Slither Wiki**: https://github.com/crytic/slither/wiki
- **Mythril Docs**: https://mythril-classic.readthedocs.io/
- **Chainlink Docs**: https://docs.chain.link/
- **OpenZeppelin**: https://docs.openzeppelin.com/contracts/

---

## License

MIT License - See LICENSE file for details
