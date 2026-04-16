# 🎁 GiftyCard Smart Contracts

> **Plataforma Web3 descentralizada para emissão, gerenciamento e negociação de Gift Cards como NFTs (ERC-721) com Token Bound Accounts (ERC-6551) e suporte a Account Abstraction (ERC-4337).**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)
[![Solidity](https://img.shields.io/badge/Solidity-^0.8.20-blue)](https://soliditylang.org/)
[![Version](https://img.shields.io/badge/Version-v0.1.0--MVP-green)]()

---

## 📋 Índice

- [Visão Geral](#visão-geral)
- [Arquitetura](#arquitetura)
- [Contratos Inteligentes](#contratos-inteligentes)
- [Requisitos do Sistema](#requisitos-do-sistema)
- [Instalação](#instalação)
- [Configuração](#configuração)
- [Uso](#uso)
- [Frontend](#frontend)
- [Testes](#testes)
- [Segurança](#segurança)
- [Documentação](#documentação)
- [Licença](#licença)

---

## Visão Geral

O **GiftyCard Ecosystem** é uma solução blockchain que permite:

- 🎴 **Emissão de Gift Cards como NFTs** — Cada vale-presente é um NFT único com saldo, validade e metadados on-chain.
- 🏦 **Token Bound Accounts (TBA)** — Cada NFT possui sua própria carteira inteligente (ERC-6551 + ERC-4337), permitindo que o Gift Card detenha tokens, receba cashback e realize transações.
- 🔒 **Lastro de Garantia** — Comerciantes devem depositar lastro antes de emitir Gift Cards, garantindo transparência e proteção ao consumidor.
- 💰 **Protocolo DeFi (GiftyDeFi)** — Saldos parados nas TBAs podem ser alocados automaticamente em pools de liquidez para gerar rendimento.
- 🕵️ **Privacidade ZK (GiftyZK)** — Transações protegidas por Zero-Knowledge Proofs para anonimidade de saldos.

---

## Arquitetura

```
GIFTYCARD-SMARTCONTRACTS/
├── contracts/                  # Contratos inteligentes Solidity
│   ├── GiftyCard.sol           # Contrato principal ERC-721 (Gift Cards)
│   ├── EnhancedGiftyCard.sol   # Versão aprimorada com categorias e saldo parcial
│   ├── SuperGiftCard.sol       # Versão completa com todas as integrações
│   ├── GiftyCashback.sol       # Módulo de cashback e recompensas
│   ├── GiftyDeFi.sol           # Integração com protocolos DeFi
│   ├── GiftyZK.sol             # Zero-Knowledge proof integration
│   ├── VoucherNFT.sol          # NFT de voucher padrão
│   ├── EnhancedVoucherNFT.sol  # Voucher com features avançadas
│   ├── VoucherManager.sol      # Gerenciador de vouchers
│   ├── TradingPlatform.sol     # Marketplace secundário de Gift Cards
│   ├── ERC6551Account.sol      # Token Bound Account (TBA)
│   ├── ERC6551Registry.sol     # Registry de TBAs
│   └── interfaces/             # Interfaces dos contratos
│       ├── IGiftyCard.sol
│       ├── IGiftyCashback.sol
│       ├── IGiftyDeFi.sol
│       ├── IGiftyZK.sol
│       ├── IERC6551.sol
│       ├── ITrading.sol
│       └── IVoucherNFT.sol
├── artifacts/                  # ABIs e artefatos de compilação
├── deploy/                     # Scripts e configurações de deploy
├── scripts/                    # Scripts de automação
├── tests/                      # Suíte de testes
├── frontend/                   # Aplicação React (Dashboard Web3)
│   └── src/
│       ├── components/         # Componentes React
│       ├── hooks/              # Custom hooks (Ethers.js)
│       ├── services/           # Serviços de conexão blockchain
│       └── consts/             # Endereços e configurações
└── docs/                       # Documentação do projeto
    ├── PRD.md                  # Product Requirements Document
    ├── ROADMAP.md              # Roadmap de Produto
    ├── BACKLOG.md              # Backlog Priorizado
    ├── PM_DOCUMENT.md          # Documento Product Manager
    ├── PO_DOCUMENT.md          # Documento Product Owner
    ├── CONTRACT_GARANTIA.md    # Especificação do Contrato de Garantia
    └── 05-NFT_PROTOTYPE_ANALYSIS.md  # Análise de Integração NFT
```

---

## Contratos Inteligentes

### Contratos Principais

| Contrato | Padrão | Descrição |
|----------|--------|-----------|
| `GiftyCard.sol` | ERC-721 + ERC-6551 | Gift Card NFT com Token Bound Account |
| `EnhancedGiftyCard.sol` | ERC-721 | Versão com categorias, saldo parcial e expiração |
| `SuperGiftCard.sol` | ERC-721 | Versão completa com multi-sig e auditoria |
| `GiftyCashback.sol` | ERC-20 | Token de cashback e rewards |
| `GiftyDeFi.sol` | — | Integração com pools DeFi (Aave/Compound) |
| `GiftyZK.sol` | — | Resgates com Zero-Knowledge Proofs |
| `VoucherNFT.sol` | ERC-721 | Voucher simples para comerciantes |
| `TradingPlatform.sol` | — | Marketplace com leilão (bid/ask) e royalties |

### Contratos de Infraestrutura ERC-6551

| Contrato | Descrição |
|----------|-----------|
| `ERC6551Registry.sol` | Registry oficial para criação de TBAs |
| `ERC6551Account.sol` | Implementação da Token Bound Account |

### Interfaces

| Interface | Implementada por |
|-----------|-----------------|
| `IGiftyCard` | `GiftyCard.sol` |
| `IGiftyCashback` | `GiftyCashback.sol` |
| `IGiftyDeFi` | `GiftyDeFi.sol` |
| `IGiftyZK` | `GiftyZK.sol` |
| `IERC6551` | `ERC6551Account.sol` |
| `ITrading` | `TradingPlatform.sol` |
| `IVoucherNFT` | `VoucherNFT.sol` |

---

## Requisitos do Sistema

### Pré-requisitos de Software

| Ferramenta | Versão Mínima | Finalidade |
|------------|---------------|------------|
| Node.js | `v18.x` ou superior | Runtime JavaScript |
| npm | `v9.x` ou superior | Gerenciador de pacotes |
| Git | `2.x` | Controle de versão |
| Python | `3.8+` | Ferramentas de análise |
| Foundry | Última versão | Testes e deploy Solidity |

### Variáveis de Ambiente

Crie um arquivo `.env` na raiz do projeto com as seguintes variáveis:

```env
# Network RPC URLs
SEPOLIA_RPC_URL=https://sepolia.infura.io/v3/YOUR_INFURA_KEY
POLYGON_RPC_URL=https://polygon-rpc.com
LOCALHOST_RPC_URL=http://127.0.0.1:8545

# Chaves de Deploy
PRIVATE_KEY=0xyour_private_key_here

# API Keys
ETHERSCAN_API_KEY=your_etherscan_key
POLYGONSCAN_API_KEY=your_polygonscan_key
INFURA_API_KEY=your_infura_key

# Endereços dos Contratos (preencher após deploy)
GIFTYCARD_CONTRACT_ADDRESS=0x...
CASHBACK_TOKEN_ADDRESS=0x...
ERC6551_REGISTRY_ADDRESS=0x000000006551c19487814612e58FE06813775758
ERC6551_ACCOUNT_IMPLEMENTATION=0x...
GARANTIA_CONTRACT_ADDRESS=0x...

# Frontend
REACT_APP_ALCHEMY_KEY=your_alchemy_key
REACT_APP_NETWORK=sepolia
```

> **Atenção:** Nunca commite o arquivo `.env` com chaves privadas reais. O arquivo `.gitignore` já está configurado para ignorá-lo.

---

## Instalação

### 1. Clonar o Repositório

```bash
git clone https://github.com/seu-usuario/GIFTYCARD-SMARTCONTRACTS.git
cd GIFTYCARD-SMARTCONTRACTS
```

### 2. Instalar Dependências do Projeto

```bash
npm install
```

### 3. Instalar Foundry (Ferramenta de Contratos)

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

### 4. Instalar Ferramentas de Análise de Segurança

```bash
# Slither — Análise estática de contratos
pip install slither-analyzer

# Mythril — Análise de segurança simbólica
pip install mythril
```

### 5. Instalar Dependências do Frontend

```bash
cd frontend
npm install
cd ..
```

---

## Configuração

### Configurar Rede Local (Hardhat)

```bash
# Iniciar nó local
npx hardhat node

# Em outro terminal, fazer o deploy
npx hardhat run scripts/deploy.js --network localhost
```

### Configurar Rede de Testes (Sepolia)

```bash
# Verificar saldo da carteira de deploy
npx hardhat run scripts/check-balance.js --network sepolia

# Fazer deploy na Sepolia
npx hardhat run scripts/deploy.js --network sepolia
```

---

## Uso

### Compilar Contratos

```bash
npx hardhat compile
```

### Executar Deploy

```bash
# Rede local
npx hardhat run deploy/deploy.js --network localhost

# Testnet Sepolia
npx hardhat run deploy/deploy.js --network sepolia
```

### Interagir com os Contratos (via Script)

```bash
# Criar um Gift Card
npx hardhat run scripts/create-giftcard.js --network localhost

# Consultar saldo de lastro de um comerciante
npx hardhat run scripts/check-balance.js --network localhost

# Registrar uma Token Bound Account para um NFT
npx hardhat run scripts/create-tba.js --network localhost
```

### Fluxo Básico de Uso

```
1. Comerciante deposita lastro → GarantiaGiftCard.depositarLastro()
2. Emissão do Gift Card como NFT → GiftyCard.createGiftCard()
3. TBA criada automaticamente → ERC6551Registry.createAccount()
4. Usuário recebe NFT e usa a TBA para resgatar tokens
5. Cashback creditado automaticamente na TBA → GiftyCashback
```

---

## Frontend

O frontend é uma aplicação **React + Ethers.js** que permite:

- Conectar carteira MetaMask
- Visualizar Gift Cards NFTs na carteira
- Consultar saldo e histórico de lastro de comerciantes
- Ver transações da TBA associada ao NFT

### Iniciar o Frontend

```bash
cd frontend
npm install
npm start
```

Acesse em: `http://localhost:3000`

### Estrutura do Frontend

```
frontend/src/
├── hooks/
│   └── useWeb3.ts          # Hook de conexão MetaMask (Ethers.js v6)
├── services/
│   └── garantia.ts         # Serviço de consulta ao contrato de garantia
├── components/
│   └── GiftyDashboard.tsx  # Painel principal (Saldo + Histórico + NFTs)
└── consts/
    └── contracts.ts        # Endereços e ABIs dos contratos
```

---

## Testes

### Executar Todos os Testes

```bash
npx hardhat test
```

### Executar Testes com Cobertura

```bash
npx hardhat coverage
```

### Executar Testes com Foundry

```bash
forge test
forge test -vvv   # Verbose output
forge coverage    # Coverage report
```

---

## Segurança

### Análise Estática com Slither

```bash
slither contracts/
slither contracts/GiftyCard.sol --print human-summary
```

### Análise Simbólica com Mythril

```bash
myth analyze contracts/GiftyCard.sol
myth analyze contracts/GiftyCashback.sol --execution-timeout 90
```

### Boas Práticas Implementadas

- **Reentrância:** Uso de `ReentrancyGuard` da OpenZeppelin em todos os contratos com saques.
- **Controle de Acesso:** `Ownable` e `AccessControl` para funções administrativas.
- **Overflow/Underflow:** Solidity `^0.8.x` previne por padrão.
- **Lastro Obrigatório:** Comerciantes não podem emitir Gift Cards sem saldo depositado.
- **Validações de Entrada:** `require()` em todos os parâmetros críticos.

---

## Documentação

A pasta `docs/` contém a documentação completa do produto:

| Arquivo | Descrição |
|---------|-----------|
| [PRD.md](docs/PRD.md) | Product Requirements Document — Visão, Objetivo e Requisitos |
| [ROADMAP.md](docs/ROADMAP.md) | Fases do projeto até 2027 |
| [BACKLOG.md](docs/BACKLOG.md) | Backlog priorizado com Story Points |
| [PM_DOCUMENT.md](docs/PM_DOCUMENT.md) | Documento estratégico do Product Manager |
| [PO_DOCUMENT.md](docs/PO_DOCUMENT.md) | Documento tático do Product Owner |
| [CONTRACT_GARANTIA.md](docs/CONTRACT_GARANTIA.md) | Especificação do contrato de garantia e lastro |
| [05-NFT_PROTOTYPE_ANALYSIS.md](docs/05-NFT_PROTOTYPE_ANALYSIS.md) | Análise de integração do protótipo NFT |

---

## Licença

MIT — veja [LICENSE](./LICENSE) para mais detalhes.

---

> Desenvolvido com ❤️ para o ecossistema GiftyCard Web3.
