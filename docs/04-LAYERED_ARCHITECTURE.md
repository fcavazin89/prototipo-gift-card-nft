# PARTE 4: ARQUITETURA EM CAMADAS - DIAGRAMA COMPLETO

## 13. ARQUITETURA EM CAMADAS DO ECOSISTEMA GIFTYCARD

### 13.1 Visão Geral da Arquitetura

A arquitetura do GiftyCard segue um modelo em **4 camadas** com fluxo bidirecional de dados:

```
┌───────────────────────────────────────────────────────────────────────────┐
│                            FRONTEND & APIs                                │
├───────────────┬───────────────────┬───────────────────┬───────────────────┤
│  Web App      │  Mobile App       │  Admin Panel      │  Public APIs      │
│  (React)      │  (React Native)   │  (React)          │  (REST/GraphQL)   │
└───────┬───────┴─────────┬─────────┴─────────┬─────────┴─────────┬─────────┘
        │                 │                   │                   │
        ▼                 ▼                   ▼                   ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                        CAMADA DE APLICAÇÃO                                │
├───────────────┬───────────────────┬───────────────────┬───────────────────┤
│  Node.js      │  Microsserviços   │  ZK Endpoints     │  Database         │
│  (Express)    │  (60 serviços)    │  (zkSync)         │  (PostgreSQL)     │
└───────┬───────┴─────────┬─────────┴─────────┬─────────┴─────────┬─────────┘
        │                 │                   │                   │
        ▼                 ▼                   ▼                   ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                         BLOCKCHAIN LAYER                                  │
├───────────────┬───────────────────┬───────────────────┬───────────────────┤
│  Smart        │  L2 Networks      │  Oracles          │  Payment          │
│  Contracts    │  (Polygon)        │  (Chainlink)      │  Validator        │
└───────────────┴───────────────────┴───────────────────┴───────────────────┘
        │                 │                   │                   │
        ▼                 ▼                   ▼                   ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                           POS FÍSICO                                      │
├───────────────┬───────────────────┬───────────────────┬───────────────────┤
│  Terminal     │  Simulador Web    │  Integração       │  Validador        │
│  Físico       │                   │  maquininha       │  de Pagamento     │
└───────────────┴───────────────────┴───────────────────┴───────────────────┘
```

---

## 13.2 DIAGRAMA MERMAID COMPLETO DA ARQUITETURA

```mermaid
graph TB
    subgraph "CAMADA 1: FRONTEND & APIs"
        A1[Web App<br/>React + TypeScript]
        A2[Mobile App<br/>React Native + Expo]
        A3[Admin Panel<br/>React + Material-UI]
        A4[Public APIs<br/>REST + GraphQL]
        
        style A1 fill:#667eea,color:#fff
        style A2 fill:#667eea,color:#fff
        style A3 fill:#667eea,color:#fff
        style A4 fill:#667eea,color:#fff
    end
    
    subgraph "CAMADA 2: APLICAÇÃO (Backend)"
        B1[Node.js API<br/>Express Server]
        B2[Microsserviços<br/>60 serviços]
        B3[ZK Endpoints<br/>zkSync Prover]
        B4[Database Layer<br/>PostgreSQL + Redis]
        
        style B1 fill:#f093fb,color:#fff
        style B2 fill:#f093fb,color:#fff
        style B3 fill:#f093fb,color:#fff
        style B4 fill:#f093fb,color:#fff
    end
    
    subgraph "CAMADA 3: BLOCKCHAIN"
        C1[Smart Contracts<br/>Solidity 0.8.20]
        C2[L2 Networks<br/>Polygon/Arbitrum]
        C3[Oracles<br/>Chainlink Price Feeds]
        C4[Payment Validator<br/>Transaction Verifier]
        
        style C1 fill:#ff6b6b,color:#fff
        style C2 fill:#ff6b6b,color:#fff
        style C3 fill:#ff6b6b,color:#fff
        style C4 fill:#ff6b6b,color:#fff
    end
    
    subgraph "CAMADA 4: POS FÍSICO"
        D1[Terminal POS<br/>Hardware Device]
        D2[Simulador Web<br/>Browser-based POS]
        D3[Integração Maquininha<br/>Card Machine API]
        D4[Validador Pagamento<br/>Payment Gateway]
        
        style D1 fill:#43e97b,color:#333
        style D2 fill:#43e97b,color:#333
        style D3 fill:#43e97b,color:#333
        style D4 fill:#43e97b,color:#333
    end
    
    A1 --> B1
    A2 --> B1
    A3 --> B1
    A4 --> B2
    
    B1 --> B2
    B2 --> B3
    B2 --> B4
    B1 --> B4
    
    B1 --> C1
    B2 --> C1
    B2 --> C2
    B2 --> C3
    B2 --> C4
    
    C1 --> C2
    C3 --> C1
    C4 --> C1
    
    C1 --> D1
    C2 --> D2
    C4 --> D3
    C4 --> D4
    
    D1 --> C1
    D2 --> C2
    D3 --> C4
    D4 --> C4
```

---

## 13.3 EXPLICAÇÃO DETALHADA DE CADA CAMADA

### CAMADA 1: FRONTEND & APIs (Interface com Usuário)

```mermaid
graph LR
    subgraph "Web Applications"
        A1[Main Web App<br/>giftycard.com]
        A2[CRM Web<br/>crm.giftycard.com]
        A3[ERP Web<br/>erp.giftycard.com]
    end
    
    subgraph "Mobile Applications"
        B1[iOS App<br/>App Store]
        B2[Android App<br/>Google Play]
    end
    
    subgraph "Management Interfaces"
        C1[Admin Panel<br/>admin.giftycard.com]
        C2[Analytics Dashboard<br/>analytics.giftycard.com]
    end
    
    subgraph "API Endpoints"
        D1[REST APIs<br/>api.giftycard.com]
        D2[GraphQL API<br/>graphql.giftycard.com]
        D3[WebSocket<br/>ws.giftycard.com]
    end
    
    A1 --> D1
    A2 --> D1
    A3 --> D1
    B1 --> D1
    B2 --> D1
    C1 --> D1
    C2 --> D2
    D1 -.->|Real-time| D3
```

**Explicação Detalhada:**

#### 🌐 Web App (React + TypeScript)

**O que é:**
Aplicação web principal do GiftyCard, acessível via navegador.

**Tecnologias:**
- React 18+ com TypeScript
- React Router v6 para navegação
- Redux Toolkit para state management
- Material-UI para componentes visuais
- Axios para comunicação HTTP

**Funcionalidades:**
- ✅ Dashboard principal
- ✅ Gestão de Gift Cards
- ✅ Carteira digital (wallet)
- ✅ Histórico de transações
- ✅ Configurações de conta

**Arquitetura:**
```
User Browser
    ↓
CDN (CloudFront)
    ↓
Nginx (SSL + Load Balancing)
    ↓
React App (Static Files)
    ↓
Backend API (api.giftycard.com)
```

**Comunicação com Backend:**
```typescript
// Exemplo de chamada API
const response = await axios.get('/api/giftcards', {
  headers: {
    Authorization: `Bearer ${token}`
  }
});
```

---

#### 📱 Mobile App (React Native + Expo)

**O que é:**
Aplicativo mobile nativo para iOS e Android.

**Tecnologias:**
- React Native 0.73+
- Expo SDK 50+
- Expo Router para navegação
- ethers.js para blockchain
- SecureStore para dados sensíveis

**Funcionalidades:**
- ✅ Gift cards na palma da mão
- ✅ Scanner de QR Code
- ✅ Notificações push
- ✅ Autenticação biométrica
- ✅ Modo offline

**Arquitetura:**
```
Mobile Device
    ↓
Expo Go / Standalone App
    ↓
React Native Bridge
    ↓
Native Modules (Camera, Biometrics)
    ↓
Backend API (api.giftycard.com)
    ↓
Blockchain (via ethers.js)
```

**Comunicação:**
```typescript
// Mobile API call
const giftCards = await api.get('/giftcards');

// Blockchain interaction
const contract = new ethers.Contract(address, abi, signer);
await contract.redeem(cardId, amount);
```

---

#### 👨‍💼 Admin Panel

**O que é:**
Interface administrativa para gestão completa do sistema.

**Funcionalidades:**
- ✅ Gestão de usuários e permissões
- ✅ Monitoramento de serviços
- ✅ Configuração do sistema
- ✅ Reports e analytics
- ✅ Suporte ao cliente

**Acesso Restrito:**
- RBAC (Role-Based Access Control)
- Multi-factor authentication
- Audit log completo

---

#### 🔌 Public APIs

**REST APIs:**
```
Endpoints principais:
POST   /api/auth/login           # Autenticação
GET    /api/giftcards            # Listar gift cards
POST   /api/giftcards            # Criar gift card
POST   /api/giftcards/:id/redeem # Resgatar gift card
GET    /api/crm/customers        # Listar clientes
GET    /api/erp/inventory        # Gestão estoque
POST   /api/blockchain/tx        # Enviar transação
```

**GraphQL API:**
```graphql
query GetCustomerWithCards($customerId: ID!) {
  customer(id: $customerId) {
    id
    name
    email
    giftCards {
      id
      cardNumber
      balance
      status
    }
    totalSpent
    loyaltyPoints
  }
}
```

**WebSocket (Real-time):**
```javascript
// Real-time updates
const ws = new WebSocket('wss://ws.giftycard.com');
ws.onmessage = (event) => {
  const data = JSON.parse(event.data);
  if (data.type === 'giftcard.redeemed') {
    updateDashboard(data.payload);
  }
};
```

---

### CAMADA 2: APLICAÇÃO (Backend Processing)

```mermaid
graph TB
    subgraph "Node.js API Gateway"
        A1[Express Server<br/>Port 3001]
        A2[Middleware Stack<br/>Auth + Validation]
        A3[Request Router<br/>Path-based routing]
    end
    
    subgraph "Microsserviços"
        B1[Gift Card Services<br/>12 microsserviços]
        B2[CRM Services<br/>10 microsserviços]
        B3[ERP Services<br/>14 microsserviços]
        B4[Blockchain Services<br/>8 microsserviços]
        B5[Infrastructure<br/>6 microsserviços]
    end
    
    subgraph "ZK Endpoints"
        C1[zkSync Prover<br/>ZK Proof Generation]
        C2[Rollup Aggregator<br/>Batch Transactions]
        C3[State Manager<br/>Off-chain State]
    end
    
    subgraph "Database Layer"
        D1[(PostgreSQL<br/>Primary DB)]
        D2[(Redis<br/>Cache + Sessions)]
        D3[(Elasticsearch<br/>Search + Analytics)]
        D4[(Prometheus<br/>Metrics)]
    end
    
    A1 --> A2
    A2 --> A3
    A3 --> B1
    A3 --> B2
    A3 --> B3
    A3 --> B4
    
    B1 --> D1
    B2 --> D1
    B3 --> D1
    B4 --> C1
    B4 --> D1
    
    B2 --> D3
    B1 --> D2
    B4 --> D2
    
    C1 --> C2
    C2 --> C3
    C3 --> D1
    
    style A1 fill:#667eea,color:#fff
    style B1 fill:#f093fb,color:#fff
    style C1 fill:#43e97b,color:#333
    style D1 fill:#4facfe,color:#fff
```

**Explicação Detalhada:**

#### ⚙️ Node.js API (Express Server)

**O que é:**
Camada de aplicação principal que processa todas as requisições.

**Arquitetura do Express:**
```typescript
// server.ts
const app = express();

// Middleware Stack
app.use(helmet());              // Security headers
app.use(cors());                // CORS policy
app.use(compression());         // Gzip compression
app.use(rateLimiter);           // Rate limiting
app.use(authMiddleware);        // JWT validation
app.use(requestLogger);         // Logging

// Routes
app.use('/api/giftcards', giftcardRoutes);
app.use('/api/crm', crmRoutes);
app.use('/api/erp', erpRoutes);
app.use('/api/blockchain', blockchainRoutes);

// Error Handling
app.use(errorHandler);
```

**Escalabilidade:**
- Horizontal com PM2 cluster mode
- Load balancing com Nginx
- Auto-scaling com Docker + Kubernetes

---

#### 🔧 Microsserviços (60 Serviços)

**Distribuição:**

| Macroserviço | Microsserviços | Responsabilidade |
|--------------|----------------|------------------|
| Gift Card Platform | 12 | Gestão completa de gift cards |
| CRM Platform | 10 | Relacionamento com clientes |
| ERP Platform | 14 | Gestão empresarial |
| Blockchain Platform | 8 | Integração blockchain |
| Mobile Platform | 6 | Serviços mobile |
| Infrastructure | 10 | Infraestrutura base |

**Comunicação entre Serviços:**
```
Synchronous:  REST/HTTP para queries simples
Asynchronous: RabbitMQ/Kafka para eventos
Database:     Cada serviço tem seu próprio DB
```

**Exemplo de Serviço:**
```typescript
// giftcard-crud-service
@app.post('/giftcards')
async createGiftCard(@Body() dto: CreateGiftCardDto) {
  // 1. Validate data
  const validation = await validate(dto);
  
  // 2. Generate card number
  const cardNumber = generateCardNumber();
  
  // 3. Save to database
  const card = await db.giftcards.create({
    cardNumber,
    ...dto
  });
  
  // 4. Publish event
  await eventBus.publish('giftcard.created', card);
  
  // 5. Return response
  return card;
}
```

---

#### 🔐 ZK Endpoints (Zero-Knowledge Proofs)

**O que é:**
Camada de privacidade usando zk-SNARKs para transações privadas.

**Funcionalidades:**
- ✅ Provar posse de gift card sem revelar número
- ✅ Validar transação sem expor valor
- ✅ Verificar identidade sem revelar dados
- ✅ Rollup de transações para reduzir custos

**Fluxo ZK:**
```
1. User wants to redeem gift card
2. Client generates ZK proof:
   - I know the card number
   - Card has sufficient balance
   - Card is not expired
3. Submit proof to ZK Endpoint
4. Endpoint verifies proof
5. If valid, execute on blockchain
6. No sensitive data exposed
```

**Tecnologias:**
- zkSync Era
- circom (circuit compiler)
- snarkJS (proof generation)
- ethers.js (blockchain interaction)

---

#### 💾 Database Layer

**PostgreSQL (Primary DB):**
```sql
-- 50+ tables across all modules
-- ACID compliant
-- Read replicas for scaling
-- Automatic backups
```

**Redis (Cache + Sessions):**
```
Cache Strategy:
- Gift card balances: 5 min TTL
- User sessions: 7 days TTL
- API responses: 1 min TTL
- Rate limit counters: 1 min TTL
```

**Elasticsearch (Search + Analytics):**
```
Indexed data:
- Customers (name, email, phone)
- Gift cards (card number, status)
- Transactions (for analytics)
- Logs (for debugging)
```

**Prometheus (Metrics):**
```
Collected metrics:
- Request latency (p50, p95, p99)
- Error rates
- Database query times
- Cache hit rates
- Blockchain gas costs
```

---

### CAMADA 3: BLOCKCHAIN LAYER

```mermaid
graph TB
    subgraph "Smart Contracts"
        A1[GiftyCard Contract<br/>Main Logic]
        A2[VoucherNFT Contract<br/>NFT Representation]
        A3[TradingPlatform<br/>Secondary Market]
        A4[ChainlinkPriceFeed<br/>Oracle Integration]
    end
    
    subgraph "L2 Networks"
        B1[Ethereum Mainnet<br/>Layer 1]
        B2[Polygon PoS<br/>Layer 2 - Scaling]
        B3[Arbitrum One<br/>Layer 2 - Optimistic]
        B4[zkSync Era<br/>Layer 2 - ZK Rollup]
    end
    
    subgraph "Oracles"
        C1[Chainlink Network<br/>Decentralized Oracles]
        C2[ETH/USD Price Feed<br/>Mainnet + Sepolia]
        C3[BTC/USD Price Feed<br/>External Data]
        C4[Custom Data Feeds<br/>Business Logic]
    end
    
    subgraph "Payment Validator"
        D1[Transaction Verifier<br/>Validate TX Status]
        D2[Signature Validator<br/>ECDSA Recovery]
        D3[Multi-sig Wallet<br/>2-of-3 Approval]
        D4[Gas Optimizer<br/>Cost Reduction]
    end
    
    A1 --> B2
    A2 --> B2
    A3 --> B2
    A4 --> B1
    
    B1 --> C1
    B2 --> C1
    B3 --> C1
    B4 --> C1
    
    C1 --> C2
    C1 --> C3
    C1 --> C4
    
    A1 --> D1
    A2 --> D2
    A3 --> D3
    A4 --> D4
    
    D1 --> A1
    D2 --> A2
    D3 --> A3
    D4 --> A4
    
    style A1 fill:#ff6b6b,color:#fff
    style B1 fill:#ffc107,color:#333
    style C1 fill:#43e97b,color:#333
    style D1 fill:#4facfe,color:#fff
```

**Explicação Detalhada:**

#### 📜 Smart Contracts (Solidity)

**GiftyCard Contract:**
```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract GiftyCard {
    struct GiftCard {
        string cardNumber;
        address owner;
        uint256 balance;
        uint256 createdAt;
        uint256 expiresAt;
        bool isActive;
    }
    
    mapping(string => GiftCard) public cards;
    
    function createCard(
        string memory _cardNumber,
        uint256 _initialBalance,
        uint256 _duration
    ) external payable {
        require(msg.value == _initialBalance, "Incorrect value");
        
        cards[_cardNumber] = GiftCard({
            cardNumber: _cardNumber,
            owner: msg.sender,
            balance: _initialBalance,
            createdAt: block.timestamp,
            expiresAt: block.timestamp + _duration,
            isActive: true
        });
        
        emit CardCreated(_cardNumber, msg.sender, _initialBalance);
    }
    
    function redeem(string memory _cardNumber, uint256 _amount) external {
        GiftCard storage card = cards[_cardNumber];
        
        require(card.isActive, "Card not active");
        require(block.timestamp < card.expiresAt, "Card expired");
        require(card.balance >= _amount, "Insufficient balance");
        
        card.balance -= _amount;
        payable(msg.sender).transfer(_amount);
        
        emit CardRedeemed(_cardNumber, msg.sender, _amount);
    }
}
```

**Contratos Deployados:**
- ✅ GiftyCard.sol - Lógica principal
- ✅ VoucherNFT.sol - NFT representation (ERC721)
- ✅ TradingPlatform.sol - Secondary market
- ✅ ChainlinkPriceFeed.sol - Oracle integration

---

#### 🔗 L2 Networks (Scaling Solutions)

**Por quê Layer 2?**
- Ethereum Mainnet: ~$10-50 por transação
- Polygon: ~$0.01 por transação
- Arbitrum: ~$0.10 por transação
- zkSync: ~$0.15 por transação

**Comparação:**

| Network | Type | Tx Cost | Finality | Security |
|---------|------|--------|----------|----------|
| Ethereum L1 | Rollup | $10-50 | 12 min | Máxima |
| Polygon PoS | Sidechain | $0.01 | 5 sec | Alta |
| Arbitrum | Optimistic | $0.10 | 7 days | Alta |
| zkSync | ZK Rollup | $0.15 | 10 min | Máxima |

**Fluxo de Transação:**
```
1. User initiates tx on L2
2. L2 batches multiple txs
3. L2 submits proof to L1
4. L1 verifies proof
5. State updated on L1
6. Finality achieved
```

---

#### 🔮 Oracles (Chainlink)

**O que é:**
Serviço que traz dados do mundo real para a blockchain.

**Chainlink Price Feeds:**
```solidity
// Using Chainlink ETH/USD feed
AggregatorV3Interface internal priceFeed = 
    AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);

function getETHPrice() public view returns (int256) {
    (
        uint80 roundID,
        int256 price,
        uint256 startedAt,
        uint256 timeStamp,
        uint80 answeredInRound
    ) = priceFeed.latestRoundData();
    
    require(answeredInRound >= roundID, "Stale price");
    require(timeStamp > 0, "Round not complete");
    require(price > 0, "Invalid price");
    
    return price;
}
```

**Funcionamento:**
1. 21+ independent node operators
2. Cada node consulta múltiplas exchanges
3. Dados agregados (median)
4. Posted on-chain a cada ~1 hora
5. Smart contracts leem preço

**Price Feeds Configurados:**
- ETH/USD: Sepolia `0x694AA1769357215DE4FAC081bf1f309aDC325306`
- ETH/USD: Mainnet `0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419`

---

#### ✅ Payment Validator

**O que é:**
Serviço que valida transações de pagamento antes de confirmar na blockchain.

**Fluxo de Validação:**
```
1. Payment initiated
2. Transaction created
3. Signature verified (ECDSA)
4. Multi-sig approval (2-of-3)
5. Gas price optimized
6. Transaction sent
7. Confirmation awaited (12 blocks)
8. Status updated in DB
```

**Componentes:**
- **Transaction Verifier:** Confirma status na blockchain
- **Signature Validator:** Verifica assinaturas digitais
- **Multi-sig Wallet:** Requer múltiplas aprovações
- **Gas Optimizer:** Escolhe melhor momento para enviar

---

### CAMADA 4: POS FÍSICO (Point of Sale)

```mermaid
graph TB
    subgraph "Hardware POS"
        A1[Terminal POS<br/>Verifone P400]
        A2[Card Reader<br/>NFC + Chip + Swipe]
        A3[Receipt Printer<br/>Thermal Printer]
        A4[PIN Pad<br/>Encrypted Input]
    end
    
    subgraph "Simulador Web POS"
        B1[Web POS Interface<br/>Browser-based]
        B2[QR Code Scanner<br/>Camera Integration]
        B3[NFC Reader<br/>Mobile Device]
        B4[Dashboard POS<br/>Real-time Monitoring]
    end
    
    subgraph "Integração Maquininha"
        C1[Payment Processor API<br/>Sandbox Environment]
        C2[Payment Gateway<br/>Test Environment]
        C3[Transaction Processor<br/>Staging Environment]
        C4[Payment Processor API<br/>Production Environment]
    end
    
    subgraph "Validador de Pagamento"
        D1[Blockchain Verifier<br/>TX Confirmation]
        D2[Fraud Detection<br/>ML-based Scoring]
        D3[Chargeback Handler<br/>Dispute Management]
        D4[Settlement Engine<br/>Fund Distribution]
    end
    
    A1 --> B1
    A2 --> B2
    A3 --> B3
    A4 --> B4
    
    B1 --> C1
    B2 --> C2
    B3 --> C3
    B4 --> C4
    
    C1 --> D1
    C2 --> D1
    C3 --> D2
    C4 --> D2
    
    D1 --> D3
    D2 --> D4
    D3 --> D4
    D4 --> E[(Settlement DB)]
    
    style A1 fill:#43e97b,color:#333
    style B1 fill:#43e97b,color:#333
    style C1 fill:#ffc107,color:#333
    style D1 fill:#ff6b6b,color:#fff
```

**Explicação Detalhada:**

#### 💳 Terminal POS (Hardware)

**O que é:**
Dispositivo físico para processar pagamentos em lojas.

**Hardware Suportado:**
- Verifone P400
- Ingenico iCT250
- PAX A920 (Android-based)
- Square Reader

**Funcionalidades:**
- ✅ Leitura de cartão (chip, swipe, NFC)
- ✅ Digitação de PIN (criptografado)
- ✅ Impressão de recibo
- ✅ Conexão com blockchain
- ✅ Offline mode (store & forward)

**Fluxo de Uso:**
```
1. Customer presents gift card (QR code or NFC)
2. Merchant scans/reads card
3. POS queries blockchain for balance
4. Merchant enters amount
5. Customer confirms on PIN pad
6. Transaction signed and broadcast
7. Receipt printed
8. Balance updated on-chain
```

---

#### 🖥️ Simulador Web POS

**O que é:**
Versão web do POS para quem não tem hardware físico.

**Tecnologias:**
- React + TypeScript
- Camera API (QR code scanning)
- NFC API (mobile browsers)
- Web3.js/ethers.js

**Funcionalidades:**
- ✅ Scanner de QR code via câmera
- ✅ Leitura NFC (dispositivos compatíveis)
- ✅ Dashboard em tempo real
- ✅ Relatórios de vendas
- ✅ Integração com blockchain

**Interface:**
```
┌─────────────────────────────────────┐
│  GiftyCard POS Terminal             │
├─────────────────────────────────────┤
│                                     │
│  [📷 Scan QR Code]                  │
│  [💳 Enter Card Number]             │
│  [📱 NFC Read]                      │
│                                     │
│  Card: GC1234567890                 │
│  Balance: $100.00                   │
│                                     │
│  Amount: [_________]                │
│                                     │
│  [✓ Confirm]  [✗ Cancel]           │
│                                     │
└─────────────────────────────────────┘
```

---

#### 🔌 Integração com Processadores de Pagamento

**O que é:**
APIs genéricas de processadores de pagamento para ambiente de testes e produção.

**Ambiente de Testes:**
- **Simulador Local:** Mock API para desenvolvimento
- **Sandbox:** Ambiente de testes do processador
- **Fake Transactions:** Transações simuladas sem custo
- **Debug Mode:** Logs detalhados para troubleshooting

**Ambiente de Produção:**
- **Production API:** Endpoint real de processamento
- **Live Transactions:** Transações reais com dinheiro
- **Monitoring:** Alertas de falhas e performance
- **Fallback:** Múltiplos processadores para redundância

**Fluxo de Integração:**
```
1. POS inicia transação
2. Envia para processador configurado
3. Processador valida cartão
4. Autoriza débito
5. Confirmação recebida
6. POS atualiza gift card na blockchain
7. Recibo impresso
```

**Configuração Genérica:**
```typescript
// Configuração do processador
const paymentConfig = {
  environment: process.env.NODE_ENV === 'production' 
    ? 'production' 
    : 'sandbox',
  
  endpoints: {
    sandbox: process.env.PAYMENT_SANDBOX_URL || 'http://localhost:4000',
    production: process.env.PAYMENT_PRODUCTION_URL
  },
  
  credentials: {
    apiKey: process.env.PAYMENT_API_KEY,
    secretKey: process.env.PAYMENT_SECRET_KEY,
    merchantId: process.env.MERCHANT_ID
  }
};

// Initiate payment
const payment = await paymentProcessor.createPayment({
  amount: 5000, // R$ 50.00
  method: 'debit_card',
  installments: 1,
  environment: paymentConfig.environment
});

// Process payment
const result = await paymentProcessor.processPayment(payment.id);

if (result.approved) {
  // Update gift card on blockchain
  await redeemGiftCard(cardId, 50.00);
  printReceipt(result);
}
```

---

#### ✅ Validador de Pagamento

**O que é:**
Serviço que valida e protege contra fraudes.

**Componentes:**

**1. Blockchain Verifier:**
```typescript
async verifyTransaction(txHash: string): Promise<boolean> {
  const tx = await provider.getTransactionReceipt(txHash);
  
  return (
    tx !== null &&
    tx.status === 1 &&
    tx.confirmations >= 12
  );
}
```

**2. Fraud Detection (ML):**
```python
# Machine Learning model
def detect_fraud(transaction):
    features = extract_features(transaction)
    fraud_score = model.predict(features)
    
    if fraud_score > 0.8:
        return 'HIGH_RISK'
    elif fraud_score > 0.5:
        return 'MEDIUM_RISK'
    else:
        return 'LOW_RISK'
```

**3. Chargeback Handler:**
- Monitora disputas
- Automatiza respostas
- Mantém evidências
- Calcula custos

**4. Settlement Engine:**
- Distribui fundos
- Calcula taxas
- Reconcilia contas
- Gera relatórios

---

## 13.4 FLUXO COMPLETO DE DADOS

```mermaid
sequenceDiagram
    participant User
    participant WebApp
    participant API
    participant Microservice
    participant Database
    participant Blockchain
    participant POS
    
    User->>WebApp: Create Gift Card
    WebApp->>API: POST /api/giftcards
    API->>API: Authenticate & Validate
    API->>Microservice: Route to giftcard-service
    Microservice->>Database: Save gift card
    Database-->>Microservice: Confirm saved
    Microservice->>Blockchain: Mint NFT (optional)
    Blockchain-->>Microservice: TX confirmed
    Microservice-->>API: Return card details
    API-->>WebApp: Success response
    WebApp-->>User: Show gift card
    
    User->>POS: Redeem Gift Card
    POS->>Blockchain: Check balance
    Blockchain-->>POS: Balance confirmed
    POS->>POS: Enter amount
    POS->>Blockchain: Redeem transaction
    Blockchain-->>Microservice: Event emitted
    Microservice->>Database: Update balance
    POS-->>User: Print receipt
```

**Explicação do Fluxo:**

**1. Criação de Gift Card:**
```
Usuário → Web App → API Gateway → Gift Card Service → Database
                                           ↓
                                      Blockchain (mint NFT)
                                           ↓
                                    Confirmação → Usuário
```

**2. Resgate de Gift Card:**
```
Usuário → POS → Blockchain (check balance)
                      ↓
                Blockchain (redeem TX)
                      ↓
              Event Bus → Microservice → Database
                      ↓
                Recibo → Usuário
```

---

## 13.5 MATRIZ DE RESPONSABILIDADES

| Camada | Componente | Responsabilidade | Tecnologia |
|--------|-----------|------------------|------------|
| **Frontend** | Web App | Interface usuário web | React |
| | Mobile App | Interface usuário mobile | React Native |
| | Admin Panel | Gestão administrativa | React |
| | Public APIs | Integrações externas | REST/GraphQL |
| **Aplicação** | Node.js API | Processamento principal | Express |
| | Microsserviços | Lógica de negócio | Node.js |
| | ZK Endpoints | Privacidade | zkSync |
| | Database | Persistência | PostgreSQL |
| **Blockchain** | Smart Contracts | Lógica on-chain | Solidity |
| | L2 Networks | Escalabilidade | Polygon |
| | Oracles | Dados externos | Chainlink |
| | Payment Validator | Validação TX | Multi-sig |
| **POS** | Terminal | Hardware físico | Genérico |
| | Simulador | Web-based POS | React |
| | Maquininha | Processadores | Sandbox/Prod |
| | Validador | Segurança | ML + Blockchain |

---
