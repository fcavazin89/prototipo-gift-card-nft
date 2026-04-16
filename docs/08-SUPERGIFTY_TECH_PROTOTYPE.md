# 🎁 SuperGifty - Documentação Técnica do Protótipo
## Baseado no Protocolo Heictor (Tiago Ferreira Cavazin)

> **Autor:** Qwen3.6, atuando como Engenheiro Sênior de Blockchain e Arquiteto de Software  
> **Versão do Documento:** 1.0.0-alpha  
> **Data:** Janeiro 2026  
> **Licença:** CC BY 4.0 (conforme paper original)

---

## 📋 Sumário Executivo

O **SuperGifty** é uma Aplicação Descentralizada (DApp) que redefine cartões-presente como ativos digitais programáveis na blockchain. Baseado no Protocolo Heictor, integra **NFTs com ERC-6551 (Token-Bound Accounts)**, funcionalidades **DeFi** para geração de rendimento, e **privacidade opcional via ZKPs**.

```
┌─────────────────────────────────────────────────────┐
│  SUPERGIFTY: Gift Card 3.0                            │
├─────────────────────────────────────────────────────┤
│  • NFTs como carteiras programáveis (ERC-6551)      │
│  • Stablecoins com yield automático (DeFi)          │
│  • Privacidade opcional (Zero-Knowledge Proofs)     │
│  • Integração física/digital (QR Code futuro)       │
│  • UX simplificada para adoção em massa             │
└─────────────────────────────────────────────────────┘
```

---

## 🏗️ Arquitetura do Sistema

### Diagrama de Componentes

```mermaid
graph TB
    subgraph "Frontend (React/Next.js)"
        UI[Interface do Usuário]
        Wallet[Web3Modal + Wagmi]
        QR[Gerador/Leitor QR]
    end

    subgraph "Smart Contracts (Solidity/EVM)"
        Registry[ERC-6551 Registry]
        GiftyNFT[SuperGifty NFT Factory]
        TBA[Token-Bound Account]
        Yield[DeFi Yield Aggregator]
        ZK[Privacy Module - ZKP]
    end

    subgraph "Infraestrutura Off-chain"
        IPFS[Armazenamento NFT Metadata]
        Oracle[Price Oracle - Chainlink]
        Indexer[The Graph - Subgraph]
        API[Backend API - Node.js]
    end

    UI --> Wallet
    Wallet --> Registry
    Registry --> GiftyNFT
    GiftyNFT --> TBA
    TBA --> Yield
    TBA --> ZK
    GiftyNFT --> IPFS
    Yield --> Oracle
    TBA --> Indexer
    API --> Indexer
```

### Stack Tecnológica

| Camada | Tecnologia | Justificativa |
|--------|-----------|---------------|
| **Frontend** | React 18 + Next.js 14 + TypeScript | SSR, performance, ecossistema Web3 maduro |
| **Web3 Integration** | Wagmi + Viem + RainbowKit | Hooks React otimizados para EVM |
| **Smart Contracts** | Solidity ^0.8.20 + Foundry | Segurança, testes nativos, gas optimization |
| **Padrão NFT** | ERC-721 + ERC-6551 [[33]] | NFTs como carteiras programáveis |
| **Token** | ERC-20 (USDC/DAI) + ERC-4626 | Stablecoins + vaults DeFi padronizados |
| **Privacidade** | Semaphore/ZK-SNARKs (opcional) | Privacidade sem sacrificar compliance |
| **Indexação** | The Graph (Subgraphs) | Consultas eficientes off-chain |
| **Deploy** | Hardhat/Foundry + OpenZeppelin Defender | CI/CD seguro para contratos |

---

## 🧠 Smart Contracts: Especificação Técnica

### 1. SuperGiftyNFT.sol (ERC-721 + ERC-6551 Integration)

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@tokenbound/contracts/IERC6551Registry.sol";
import "./interfaces/IGiftyYield.sol";

/**
 * @title SuperGiftyNFT
 * @dev NFT que representa um cartão-presente com TBA (Token-Bound Account)
 * Cada NFT pode: armazenar stablecoins, gerar yield, ter metadata dinâmica
 */
contract SuperGiftyNFT is ERC721, Ownable {
    
    // ERC-6551 Registry (deployed at known address) [[33]]
    IERC6551Registry public constant REGISTRY = 
        IERC6551Registry(0x000000006551c19487814612e58FE06813775758);
    
    // Implementation contract for TBA
    address public immutable TBA_IMPLEMENTATION;
    
    // Yield aggregator interface
    IGiftyYield public yieldStrategy;
    
    // Metadata URI base
    string private _baseTokenURI;
    
    // Estrutura do cartão-presente
    struct GiftyCard {
        uint256 faceValue;          // Valor nominal (em wei de stablecoin)
        uint256 issueDate;          // Data de emissão
        uint256 expiryDate;         // Data de expiração (0 = sem expiração)
        address issuer;            // Emissor (loja/brand)
        bool isRedeemed;           // Status de resgate
        bytes32 metadataHash;      // Hash de metadata off-chain (IPFS)
    }
    
    mapping(uint256 => GiftyCard) public cards;
    mapping(uint256 => address) public tokenBoundAccounts; // NFT ID -> TBA address
    
    event GiftyCardMinted(
        uint256 indexed tokenId,
        address indexed recipient,
        uint256 faceValue,
        address tbaAddress
    );
    
    event YieldDistributed(
        uint256 indexed tokenId,
        uint256 yieldAmount,
        uint256 timestamp
    );
    
    constructor(
        string memory name,
        string memory symbol,
        address _tbaImplementation,
        address _yieldStrategy
    ) ERC721(name, symbol) Ownable(msg.sender) {
        TBA_IMPLEMENTATION = _tbaImplementation;
        yieldStrategy = IGiftyYield(_yieldStrategy);
    }
    
    /**
     * @dev Mint de novo cartão-presente com TBA automático
     * @param to Destinatário do NFT
     * @param faceValue Valor do cartão em stablecoin (18 decimals)
     * @param expiryDate Timestamp de expiração (0 = perpétuo)
     * @param issuer Endereço da loja emissora
     * @param metadataHash Hash IPFS da arte/metadata do cartão
     */
    function mintGiftyCard(
        address to,
        uint256 faceValue,
        uint256 expiryDate,
        address issuer,
        bytes32 metadataHash
    ) external onlyOwner returns (uint256 tokenId) {
        tokenId = _nextTokenId(); // Implementar contador seguro
        
        // 1. Mint do NFT ERC-721 padrão
        _safeMint(to, tokenId);
        
        // 2. Criar Token-Bound Account via ERC-6551 Registry [[33]]
        address tba = REGISTRY.createAccount(
            TBA_IMPLEMENTATION,
            bytes32(0), // salt padrão
            block.chainid,
            address(this),
            tokenId
        );
        
        tokenBoundAccounts[tokenId] = tba;
        
        // 3. Registrar dados do cartão
        cards[tokenId] = GiftyCard({
            faceValue: faceValue,
            issueDate: block.timestamp,
            expiryDate: expiryDate,
            issuer: issuer,
            isRedeemed: false,
            metadataHash: metadataHash
        });
        
        // 4. Transferir stablecoins para o TBA (se fornecido)
        // (Lógica de funding externa ou via approve/transferFrom)
        
        emit GiftyCardMinted(tokenId, to, faceValue, tba);
        return tokenId;
    }
    
    /**
     * @dev Resgatar valor do cartão (burn do NFT ou transferência)
     * @param tokenId ID do cartão a resgatar
     * @param recipient Endereço para receber os fundos
     */
    function redeemCard(uint256 tokenId, address recipient) external {
        require(_isApprovedOrOwner(msg.sender, tokenId), "Not authorized");
        
        GiftyCard storage card = cards[tokenId];
        require(!card.isRedeemed, "Already redeemed");
        require(card.expiryDate == 0 || block.timestamp <= card.expiryDate, "Expired");
        
        address tba = tokenBoundAccounts[tokenId];
        uint256 balance = address(tba).balance; // + tokens ERC-20 se aplicável
        
        require(balance > 0, "No funds to redeem");
        
        // Transferir fundos do TBA para o recipient
        (bool success, ) = recipient.call{value: balance}("");
        require(success, "Transfer failed");
        
        card.isRedeemed = true;
        
        // Opcional: burn do NFT após resgate
        // _burn(tokenId);
    }
    
    /**
     * @dev Distribuir yield acumulado para o TBA do NFT
     * @notice Chamado periodicamente por keeper/oracle
     */
    function distributeYield(uint256 tokenId) external {
        require(msg.sender == address(yieldStrategy), "Only yield contract");
        
        address tba = tokenBoundAccounts[tokenId];
        uint256 yieldAmount = yieldStrategy.calculateYield(tokenId);
        
        if (yieldAmount > 0) {
            yieldStrategy.distributeToTBA(tokenId, tba, yieldAmount);
            emit YieldDistributed(tokenId, yieldAmount, block.timestamp);
        }
    }
    
    // ... funções auxiliares: tokenURI, supportsInterface, etc.
}
```

### 2. GiftyTBA.sol (ERC-6551 Account Implementation)

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@tokenbound/contracts/ERC6551Account.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

/**
 * @dev Implementação opinativa de TBA para SuperGifty
 * - Permite receber ETH e ERC-20 (stablecoins)
 * - Integração com estratégias DeFi para yield
 * - Controles de resgate e expiração
 */
contract GiftyTBA is ERC6551Account, ReentrancyGuard {
    
    // Mapeamento de tokens permitidos (stablecoins)
    mapping(address => bool) public allowedTokens;
    
    // Configurações de yield
    struct YieldConfig {
        bool autoCompound;
        address strategy;
        uint256 minThreshold;
    }
    
    YieldConfig public yieldConfig;
    
    // Eventos
    event TokenAllowed(address indexed token);
    event YieldConfigUpdated(bool autoCompound, address strategy);
    
    receive() external payable override {
        // Permitir recebimento de ETH (para chains com native token)
    }
    
    /**
     * @dev Executar transação com validação de signer + regras de negócio
     */
    function execute(
        address to,
        uint256 value,
        bytes calldata data,
        uint8 operation
    ) external payable override nonReentrant returns (bytes memory) {
        // 1. Validar signer (holder do NFT ou delegado)
        require(_isValidSigner(msg.sender), "Invalid signer");
        
        // 2. Validar operação contra regras do GiftyCard
        _validateGiftyOperation(to, value, data, operation);
        
        // 3. Atualizar state para tracking
        ++state;
        
        // 4. Executar chamada baixa nível
        bool success;
        bytes memory result;
        
        if (operation == 0) { // CALL
            (success, result) = to.call{value: value}(data);
        } else if (operation == 1) { // DELEGATECALL
            (success, result) = to.delegatecall(data);
        } else {
            revert("Unsupported operation");
        }
        
        if (!success) {
            assembly {
                revert(add(result, 32), mload(result))
            }
        }
        
        return result;
    }
    
    /**
     * @dev Validar operações específicas para cartões-presente
     */
    function _validateGiftyOperation(
        address to,
        uint256 value,
        bytes calldata data,
        uint8 operation
    ) internal view {
        // Exemplo: impedir transferências após expiração
        // (Lógica depende de consulta ao contrato NFT parent)
        
        // Exemplo: permitir apenas stablecoins aprovadas para transfers ERC-20
        if (data.length >= 4) {
            bytes4 selector = bytes4(data[:4]);
            if (selector == IERC20.transfer.selector) {
                address token = address(bytes20(data[4:24]));
                require(allowedTokens[token], "Token not allowed");
            }
        }
    }
    
    /**
     * @dev Admin: adicionar stablecoin permitida
     */
    function allowToken(address token) external onlyOwner {
        allowedTokens[token] = true;
        emit TokenAllowed(token);
    }
    
    // ... implementar isValidSigner, supportsInterface, etc.
}
```

### 3. GiftyYieldAggregator.sol (DeFi Integration)

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "./interfaces/IYieldStrategy.sol";

/**
 * @dev Agrega yield de múltiplas fontes DeFi para TBAs do SuperGifty
 * - Integra com Aave, Compound, Yearn via interfaces padronizadas
 * - Calcula yield proporcional por NFT/TBA
 * - Distribui automaticamente ou sob demanda
 */
contract GiftyYieldAggregator {
    using SafeERC20 for IERC20;
    
    // Estratégias de yield suportadas
    struct YieldStrategy {
        address protocol;      // Aave/Compound/etc.
        address pool;          // Pool específico
        uint256 allocationPct; // % do portfolio alocado
        bool active;
    }
    
    mapping(uint256 => mapping(address => uint256)) public tbaDeposits; // tokenId -> token -> amount
    YieldStrategy[] public strategies;
    
    // Eventos
    event YieldCalculated(uint256 indexed tokenId, uint256 totalYield);
    event YieldDistributed(uint256 indexed tokenId, address token, uint256 amount);
    
    /**
     * @dev Calcular yield acumulado para um TBA específico
     */
    function calculateYield(uint256 tokenId) external view returns (uint256) {
        uint256 totalYield = 0;
        
        for (uint256 i = 0; i < strategies.length; i++) {
            YieldStrategy storage strat = strategies[i];
            if (!strat.active) continue;
            
            uint256 deposited = tbaDeposits[tokenId][address(0)]; // ETH example
            if (deposited > 0) {
                // Consultar protocolo DeFi via interface
                uint256 protocolYield = IYieldStrategy(strat.protocol)
                    .calculateAccruedYield(strat.pool, deposited);
                
                totalYield += (protocolYield * strat.allocationPct) / 100;
            }
        }
        
        return totalYield;
    }
    
    /**
     * @dev Distribuir yield calculado para o TBA
     */
    function distributeToTBA(
        uint256 tokenId,
        address tba,
        uint256 yieldAmount
    ) external {
        // Validar caller + lógica de transferência
        // Implementar com reentrancy guard e checks-effects-interactions
    }
    
    // ... funções de gestão de estratégias, emergência, etc.
}
```

---

## 🔐 Segurança e Privacidade

### Matriz de Riscos e Mitigações

| Risco | Impacto | Probabilidade | Mitigação |
|-------|---------|--------------|-----------|
| **Centralização na emissão** (`onlyOwner`) | Alto | Alta | Multi-sig + timelock + DAO governance futuro |
| **Ownership cycles** (NFT → seu próprio TBA) | Crítico | Média | Validação no frontend + checks no contrato [[33]] |
| **Front-running de resgates** | Médio | Baixa | Commit-reveal scheme + ZK-proofs opcionais |
| **Oracle manipulation** (yield) | Alto | Baixa | Chainlink Decentralized Oracle Network + múltiplas fontes |
| **Reentrancy em execute()** | Crítico | Média | OpenZeppelin ReentrancyGuard + checks-effects-interactions |
| **Metadata centralizada (IPFS)** | Médio | Alta | Pinning distribuído + hashing on-chain para integridade |

### Módulo de Privacidade Opcional (ZKP)

```solidity
// Interface para integração com Semaphore/ZK-SNARKs
interface IGiftyPrivacy {
    /**
     * @dev Prova que o holder possui um GiftyCard válido sem revelar:
     * - Valor exato do cartão
     * - Identidade do holder
     * - Histórico de transações
     */
    function verifyCardOwnershipProof(
        bytes32 nullifierHash,
        uint256[8] calldata proof,
        bytes32 cardCommitment
    ) external view returns (bool);
    
    /**
     * @dev Permitir resgate anônimo (valor ofuscado)
     */
    function redeemWithPrivacy(
        uint256 tokenId,
        bytes calldata zkProof,
        address recipient
    ) external;
}
```

> **Nota:** Privacidade via ZKP é **opcional** e configurável por emissor, balanceando compliance regulatório (KYC/AML) com privacidade do usuário [[26]].

---

## 🔄 Fluxos de Transação Principais

### 1. Emissão de Cartão-Presente

```mermaid
sequenceDiagram
    participant Merchant as Loja/Emissor
    participant Contract as SuperGiftyNFT
    participant Registry as ERC-6551 Registry
    participant IPFS as IPFS/Arweave
    participant User as Destinatário
    
    Merchant->>Contract: mintGiftyCard(to, value, expiry, metadataHash)
    Contract->>Registry: createAccount(implementation, salt, chainId, NFT, tokenId)
    Registry-->>Contract: Retorna endereço do TBA
    Contract->>IPFS: Upload metadata (arte, termos, QR)
    IPFS-->>Contract: Retorna CID
    Contract->>User: Emit evento GiftyCardMinted + NFT
    User->>Wallet: Recebe NFT + acesso ao TBA
```

### 2. Geração de Yield Automático

```mermaid
graph LR
    A[TBA com stablecoins] --> B[Yield Aggregator]
    B --> C[Aave/Compound Pool]
    C --> D[Yield Acumulado]
    D --> E[Keeper Oracle]
    E --> F[distributeYield(tokenId)]
    F --> G[TBA recebe yield]
    G --> H[Saldo do cartão aumenta]
```

### 3. Resgate no Mundo Físico (Futuro - QR Code)

```
1. Usuário abre app SuperGifty → seleciona cartão
2. App gera QR Code dinâmico contendo:
   - tokenId + assinatura do TBA
   - valor a resgatar (parcial/total)
   - timestamp + nonce (anti-replay)
3. Lojista escaneia QR com terminal POS integrado
4. Terminal valida assinatura on-chain (via RPC leve)
5. Se válido: executa redeemCard() → fundos transferidos
6. NFT marcado como redeemed ou burnado
```

---

## 📦 Estrutura do Repositório (Monorepo)

```
supergifty-protocol/
├── contracts/                 # Smart Contracts (Foundry)
│   ├── src/
│   │   ├── SuperGiftyNFT.sol
│   │   ├── GiftyTBA.sol
│   │   ├── GiftyYieldAggregator.sol
│   │   ├── interfaces/
│   │   └── libraries/
│   ├── test/                  # Testes Foundry (forge test)
│   ├── script/                # Deploy scripts (forge script)
│   └── foundry.toml
├── frontend/                  # Next.js + TypeScript
│   ├── src/
│   │   ├── components/        # UI: CardMinter, WalletConnect, QRGenerator
│   │   ├── hooks/             # useGiftyContract, useTBABalance
│   │   ├── lib/               # wagmi config, ABIs, utils
│   │   └── pages/
│   ├── public/
│   └── next.config.js
├── subgraph/                  # The Graph indexing
│   ├── schema.graphql
│   ├── src/mapping.ts
│   └── subgraph.yaml
├── docs/                      # Documentação técnica
│   ├── ARCHITECTURE.md
│   ├── SECURITY.md
│   └── API.md
├── .github/workflows/         # CI/CD: tests, coverage, deploy
├── package.json (root)
└── README.md
```

---

## 🚀 Roadmap de Desenvolvimento

### Fase 1: MVP (3 meses)
- [ ] Deploy de contratos em testnet (Sepolia)
- [ ] Frontend básico: mint, visualizar, transferir NFTs
- [ ] Integração com MetaMask/RainbowKit
- [ ] Testes unitários + cobertura >90%
- [ ] Auditoria interna de segurança

### Fase 2: Beta Fechado (2 meses)
- [ ] Integração com yield (Aave V3 testnet)
- [ ] Subgraph para indexação de eventos
- [ ] Sistema de permissões para emissores
- [ ] Beta com 10-20 parceiros comerciais

### Fase 3: Mainnet Launch (2 meses)
- [ ] Auditoria externa (OpenZeppelin/Spearbit)
- [ ] Deploy em Ethereum Mainnet + L2 (Base/Arbitrum)
- [ ] Programa de bug bounty
- [ ] Documentação pública + SDK para desenvolvedores

### Fase 4: Escala (contínuo)
- [ ] Integração QR Code físico
- [ ] Módulo de privacidade ZKP (opcional)
- [ ] Cross-chain TBAs (LayerZero/CCIP)
- [ ] DAO governance para parâmetros do protocolo

---

## ⚠️ Considerações Finais e Próximos Passos

### Paradoxo de Centralização (Identificado no Paper)
O Protocolo Heictor reconhece que a emissão inicial via `onlyOwner` cria um ponto centralizado. Para o SuperGifty:

```solidity
// Solução proposta: Multi-sig + Timelock + Gradual Decentralization
contract SuperGiftyNFT is Ownable {
    // Fase 1: Multi-sig Gnosis Safe (3/5 signers)
    // Fase 2: TimelockController (24h delay para mudanças críticas)
    // Fase 3: Transferir ownership para DAO governance token
}
```

### Compliance Regulatório (Brasil/LATAM)
- **Stablecoins:** Priorizar USDC/DAI com reservas auditadas
- **KYC/AML:** Camada off-chain para emissores comerciais (não para P2P)
- **Tributação:** Metadata on-chain para rastreabilidade fiscal (opcional)

### Próximos Passos Imediatos
1. [ ] Clonar repositório base: `git clone https://github.com/tokenbound/contracts` [[31]]
2. [ ] Configurar ambiente Foundry: `forge init supergifty-protocol`
3. [ ] Implementar testes para `SuperGiftyNFT.mintGiftyCard()`
4. [ ] Prototipar frontend com wagmi + viem
5. [ ] Agendar revisão de arquitetura com equipe de segurança

---

> **Disclaimer:** Este documento é um protótipo técnico para fins de desenvolvimento. Não constitui aconselhamento financeiro, jurídico ou de investimento. Smart contracts devem passar por auditoria profissional antes de deploy em mainnet.

**Referências Técnicas:**
- ERC-6551 Specification [[33]]
- Protocolo Heictor - Relatório Técnico (Cavazin, 2025) [[26]]
- OpenZeppelin Contracts Documentation
- Foundry Book - Testing & Deployment

---

*Documento gerado por Qwen3.6 • Para contribuições, acesse: `github.com/supergifty/protocol` (fictício)*
