# PARTE 3: ARQUITETURA DE MICROSERVIÇOS

## 7. VISÃO GERAL DE MICROSERVIÇOS

### 7.1 Definição

Microserviços são **serviços independentes e implantáveis individualmente** que implementam capacidades específicas dentro de cada macroserviço. Cada microserviço:

- ✅ Possui seu próprio banco de dados
- ✅ Comunica-se via API REST ou mensageria
- ✅ Pode ser escalado independentemente
- ✅ Tem equipe responsável dedicada
- ✅ Deploy independente

### 7.2 Princípios de Design

1. **Single Responsibility:** Cada serviço faz uma coisa bem
2. **Database per Service:** Isolamento de dados
3. **Smart Endpoints, Dumb Pipes:** APIs RESTful, message queues
4. **Decentralized Governance:** Tech stack por serviço
5. **Failure Isolation:** Falhas não se propagam
6. **Independent Deployment:** Deploy sem afetar outros serviços

---

## 8. MAPA COMPLETO DE MICROSERVIÇOS

### 8.1 Visão Geral

```
┌─────────────────────────────────────────────────────────────────────┐
│                    MICROSERVICES ARCHITECTURE                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  GIFTYCARD PLATFORM (12 microserviços)                               │
│  ├── giftcard-api-service                                            │
│  ├── giftcard-crud-service                                           │
│  ├── redemption-service                                              │
│  ├── balance-service                                                 │
│  ├── transaction-service                                             │
│  ├── notification-service                                            │
│  ├── template-service                                                │
│  ├── qr-code-service                                                 │
│  ├── expiry-service                                                  │
│  ├── transfer-service                                                │
│  ├── topup-service                                                   │
│  └── validation-service                                              │
│                                                                       │
│  CRM PLATFORM (10 microserviços)                                     │
│  ├── customer-api-service                                            │
│  ├── customer-crud-service                                           │
│  ├── interaction-service                                             │
│  ├── segmentation-service                                            │
│  ├── loyalty-service                                                 │
│  ├── communication-service                                           │
│  ├── analytics-service                                               │
│  ├── search-service                                                  │
│  ├── journey-service                                                 │
│  └── scoring-service                                                 │
│                                                                       │
│  ERP PLATFORM (14 microserviços)                                     │
│  ├── inventory-api-service                                           │
│  ├── inventory-crud-service                                          │
│  ├── purchase-order-service                                          │
│  ├── sales-order-service                                             │
│  ├── supplier-service                                                │
│  ├── invoice-service                                                 │
│  ├── payment-service                                                 │
│  ├── warehouse-service                                               │
│  ├── stock-alert-service                                             │
│  ├── fulfillment-service                                             │
│  ├── tax-calculation-service                                         │
│  ├── pricing-service                                                 │
│  ├── reporting-service                                               │
│  └── reconciliation-service                                          │
│                                                                       │
│  BLOCKCHAIN PLATFORM (8 microserviços)                               │
│  ├── smart-contract-service                                          │
│  ├── nft-mint-service                                                │
│  ├── transaction-monitor-service                                     │
│  ├── event-listener-service                                          │
│  ├── wallet-service                                                  │
│  ├── gas-optimizer-service                                           │
│  ├── chainlink-oracle-service                                        │
│  └── contract-verify-service                                         │
│                                                                       │
│  MOBILE PLATFORM (6 microserviços)                                   │
│  ├── push-notification-service                                       │
│  ├── deep-link-service                                               │
│  ├── sync-service                                                    │
│  ├── offline-cache-service                                           │
│  ├── device-management-service                                       │
│  └── analytics-collector-service                                     │
│                                                                       │
│  INFRASTRUCTURE (10 microserviços)                                   │
│  ├── api-gateway                                                     │
│  ├── auth-service                                                    │
│  ├── rate-limiter-service                                            │
│  ├── logging-service                                                 │
│  ├── monitoring-service                                              │
│  ├── config-service                                                  │
│  ├── service-discovery                                               │
│  ├── circuit-breaker                                                 │
│  ├── cache-service                                                   │
│  └── scheduler-service                                               │
│                                                                       │
│  TOTAL: 60 MICROSERVIÇOS                                             │
│                                                                       │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 9. MICROSERVIÇOS DETALHADOS - GIFTYCARD PLATFORM

### 9.1 Gift Card CRUD Service

```mermaid
graph LR
    A[Client App] -->|REST API| B[giftcard-crud-service]
    B -->|Create/Read/Update/Delete| C[(giftcards_db)]
    B -->|Validate| D[validation-service]
    B -->|Publish Event| E[Event Bus]
    E -->|giftcard.created| F[notification-service]
    E -->|giftcard.created| G[blockchain-service]
    
    style B fill:#667eea,color:#fff
    style C fill:#4facfe,color:#fff
    style E fill:#ffc107,color:#333
```

**Explicação:**

**Client App (Esquerda)**
- Aplicações frontend (web, mobile)
- Faz requisições HTTP REST
- Recebe respostas JSON
- **Fluxo:** Envia requisição → Aguarda resposta → Atualiza UI

**giftcard-crud-service (Centro)**
- **Responsabilidade:** Operações CRUD de gift cards
- **Endpoints:**
  ```
  POST   /giftcards          # Criar gift card
  GET    /giftcards          # Listar gift cards
  GET    /giftcards/:id      # Detalhes do gift card
  PUT    /giftcards/:id      # Atualizar gift card
  DELETE /giftcards/:id      # Deletar gift card
  ```
- **Lógica de Negócio:**
  - Valida dados de entrada
  - Gera número único do card
  - Define data de expiração
  - Calcula taxas se aplicável
- **Por quê?** Serviço stateless, escalável horizontalmente

**giftcards_db (Direita)**
- **Tecnologia:** PostgreSQL
- **Schema:**
  ```sql
  CREATE TABLE giftcards (
    id UUID PRIMARY KEY,
    card_number VARCHAR(50) UNIQUE,
    customer_id UUID,
    initial_balance DECIMAL(15,2),
    current_balance DECIMAL(15,2),
    currency VARCHAR(10),
    status VARCHAR(20),
    issued_date DATE,
    expiry_date DATE,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
  );
  ```
- **Por quê PostgreSQL?** ACID compliance, transações confiáveis

**validation-service**
- **Responsabilidade:** Validar dados antes de persistir
- **Validações:**
  - Formato de email
  - Valor mínimo/máximo
  - Customer exists
  - Duplicate check
- **Por quê separado?** Reutilizado por outros serviços

**Event Bus (Amarelo)**
- **Tecnologia:** RabbitMQ / Apache Kafka
- **Função:** Mensageria assíncrona entre serviços
- **Vantagens:**
  - Desacoplamento
  - Retry automático
  - Escalabilidade
  - Resiliência a falhas

---

### 9.2 Redemption Service

```mermaid
graph TB
    A[POS System] -->|POST /redeem| B[redemption-service]
    B --> C{Validar Card}
    C -->|Inválido| D[Return Error]
    C -->|Válido| E{Verificar Saldo}
    E -->|Saldo Insuficiente| F[Return Insufficient Funds]
    E -->|Saldo OK| G{Verificar Expiração}
    G -->|Expirado| H[Return Expired Card]
    G -->|Válido| I[Processar Redenção]
    I --> J[(Update Balance)]
    I --> K[(Record Transaction)]
    I --> L[Event: redeemed]
    L --> M[notification-service]
    L --> N[analytics-service]
    I --> O[Return Success]
    
    style B fill:#ff6b6b,color:#fff
    style J fill:#4facfe,color:#fff
    style K fill:#4facfe,color:#fff
    style L fill:#ffc107,color:#333
```

**Explicação:**

**POS System (Topo)**
- Ponto de venda (físico ou online)
- Envia código do card + valor
- Aguarda confirmação
- **Payload:**
  ```json
  {
    "card_number": "GC1234567890",
    "amount": 50.00,
    "merchant_id": "MERCH001",
    "location": "Store #123"
  }
  ```

**redemption-service (Vermelho)**
- **Crítico:** Serviço de alta segurança
- **Fluxo de Validação:**
  1. Card exists?
  2. Card active?
  3. Sufficient balance?
  4. Not expired?
  5. Not already redeemed?
- **Transaction Management:**
  - Usa database transaction
  - Rollback em caso de erro
  - Previne double-spending
- **Por quê vermelho?** Operação financeira crítica

**Validações em Cascata**
- Cada validação pode retornar erro específico
- Mensagens de erro claras para debug
- Logs detalhados para auditoria
- **Importante:** Ordem das validações importa (performance)

**Processar Redenção**
- **Atomic Transaction:**
  ```sql
  BEGIN;
  UPDATE giftcards 
  SET current_balance = current_balance - 50.00 
  WHERE id = 'xxx';
  
  INSERT INTO giftcard_transactions 
  (gift_card_id, type, amount, balance_after) 
  VALUES ('xxx', 'redeem', 50.00, new_balance);
  COMMIT;
  ```
- **Isolamento:** SERIALIZABLE isolation level
- **Lock:** Row-level lock para prevenir race conditions

**Event: redeemed**
- **Publicado após sucesso:**
  ```json
  {
    "event": "giftcard.redeemed",
    "data": {
      "card_id": "xxx",
      "amount": 50.00,
      "merchant_id": "MERCH001",
      "timestamp": "2026-04-09T10:30:00Z"
    }
  }
  ```
- **Consumers:**
  - notification-service: Envia confirmação ao usuário
  - analytics-service: Atualiza métricas

---

### 9.3 Balance Service

```mermaid
graph TB
    A[Multiple Services] -->|GET /balance/:cardId| B[balance-service]
    B --> C{Cache Check}
    C -->|Hit| D[Return from Cache]
    C -->|Miss| E[Query Database]
    E --> F[(giftcards_db)]
    F --> G[Update Cache]
    G --> H[Return Balance]
    
    I[transaction-service] -->|UPDATE /balance| B
    B --> J[Validate Transaction]
    J --> K[Update Database]
    K --> L[Invalidate Cache]
    K --> M[Return New Balance]
    
    style B fill:#43e97b,color:#333
    style D fill:#ffc107,color:#333
    style G fill:#ffc107,color:#333
    style L fill:#ffc107,color:#333
```

**Explicação:**

**Multiple Services (Topo)**
- **Consumers:**
  - giftcard-crud-service
  - redemption-service
  - topup-service
  - mobile app
  - dashboard
- **Pattern:** Read-heavy workload
- **Requisição:** `GET /balance/GC1234567890`

**Cache Check (Amarelo)**
- **Tecnologia:** Redis
- **Strategy:** Cache-Aside (Lazy Loading)
- **Fluxo:**
  1. Check Redis: `GET balance:GC1234567890`
  2. If exists → Return immediately
  3. If not → Query database → Update cache
- **TTL:** 5 minutos
- **Key Format:** `balance:{card_id}`
- **Por quê cache?** 90%+ das requisições são reads

**Update Database (Centro)**
- **Triggered by:** Transações (redeem, topup, transfer)
- **Fluxo:**
  1. Validate transaction (signed?)
  2. Execute in transaction
  3. Invalidate cache: `DEL balance:{card_id}`
  4. Return new balance
- **Importante:** Cache invalidation é crítico para consistência

**Por quê serviço separado?**

1. **Performance:** Cache centralizado evita queries repetidas
2. **Consistência:** Single source of truth para saldos
3. **Escalabilidade:** Pode escalar independentemente (mais RAM para cache)
4. **Monitoring:** Métricas específicas de balance queries

---

## 10. MICROSERVIÇOS DETALHADOS - CRM PLATFORM

### 10.1 Customer CRUD Service

```mermaid
graph LR
    A[CRM Frontend] -->|REST API| B[customer-crud-service]
    B -->|Create| C[(customers_db)]
    B -->|Index| D[Elasticsearch]
    B -->|Publish| E[Event Bus]
    E -->|customer.created| F[search-service]
    E -->|customer.created| G[loyalty-service]
    E -->|customer.created| H[wallet-service]
    
    I[Mobile App] -->|GraphQL| B
    J[API Gateway] -->|REST| B
    
    style B fill:#4facfe,color:#fff
    style C fill:#4facfe,color:#fff
    style D fill:#ffc107,color:#333
    style E fill:#ffc107,color:#333
```

**Explicação:**

**CRM Frontend + Mobile App + API Gateway**
- **Múltiplos consumers:**
  - CRM Web (React)
  - Mobile App (React Native)
  - API Gateway (outros serviços)
- **Protocolos:**
  - REST para simplicidade
  - GraphQL para queries complexas
- **Autenticação:** JWT token em todos os requests

**customer-crud-service (Azul)**
- **Endpoints:**
  ```
  POST   /customers          # Criar cliente
  GET    /customers          # Listar com paginação
  GET    /customers/:id      # Detalhes completos
  PUT    /customers/:id      # Atualizar informações
  DELETE /customers/:id      # Soft delete
  POST   /customers/search   # Busca avançada
  ```
- **Validações:**
  - Email único
  - Phone format
  - Wallet address format (0x...)
  - Required fields
- **Business Logic:**
  - Generate customer ID
  - Set default segment
  - Initialize loyalty points (0)
  - Create audit log

**customers_db**
- **Schema principal:**
  ```sql
  CREATE TABLE customers (
    id UUID PRIMARY KEY,
    email VARCHAR(255) UNIQUE,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone VARCHAR(20),
    wallet_address VARCHAR(42),
    status VARCHAR(20),
    total_purchases DECIMAL(15,2),
    total_spent DECIMAL(15,2),
    loyalty_points INTEGER,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
  );
  ```
- **Índices:** email, wallet_address, status

**Elasticsearch (Amarelo)**
- **Por quê Elasticsearch?**
  - Full-text search
  - Fuzzy matching
  - Autocomplete
  - Multi-field search
  - Fast filtering
- **Indexed fields:**
  - name (first + last)
  - email
  - phone
  - company
  - wallet_address
- **Sync:** Via Event Bus (eventual consistency)

---

### 10.2 Segmentation Service

```mermaid
graph TB
    A[Marketing Team] -->|Create Segment| B[segmentation-service]
    B --> C{Define Criteria}
    C --> D[total_spent > 1000]
    C --> E[gift_cards_count >= 5]
    C --> F[loyalty_points > 500]
    C --> G[last_purchase < 30 days]
    
    B --> H[Evaluate Customers]
    H --> I[Query customers_db]
    I --> J{Match Criteria?}
    J -->|Yes| K[Add to Segment]
    J -->|No| L[Skip]
    
    K --> M[(segments_db)]
    M --> N[Update Segment Count]
    
    O[Scheduled Job] -->|Nightly| H
    
    P[customer.updated] -->|Event| Q[Re-evaluate Customer]
    Q --> J
    
    style B fill:#f093fb,color:#fff
    style H fill:#ffc107,color:#333
    style M fill:#4facfe,color:#fff
    style Q fill:#ffc107,color:#333
```

**Explicação:**

**Marketing Team (Topo)**
- **Usuários do serviço:** Equipe de marketing
- **Interface:** CRM Frontend
- **Ações:**
  - Criar segmentos dinâmicos
  - Definir critérios complexos
  - Agendar re-avaliação
- **Exemplo de Segmento:**
  ```json
  {
    "name": "VIP Customers",
    "criteria": {
      "total_spent": { "gt": 1000 },
      "gift_cards_count": { "gte": 5 },
      "loyalty_points": { "gt": 500 }
    },
    "auto_update": true
  }
  ```

**segmentation-service (Roxo)**
- **Responsabilidade:** Gerenciar segmentos de clientes
- **Tipos de Segmento:**
  1. **Static:** Lista fixa de clientes
  2. **Dynamic:** Critérios avaliados continuamente
  3. **Predictive:** Baseado em ML scoring
- **Operações:**
  - Create segment
  - Update criteria
  - Evaluate customers
  - Get segment members
  - Get segment analytics

**Evaluate Customers (Amarelo)**
- **Processo Batch:**
  1. Query todos customers elegíveis
  2. Aplica critérios um a um
  3. Adiciona ao segmento se match
  4. Remove se não match mais
- **Performance:**
  - Batch processing (1000 por vez)
  - Parallel queries
  - Index optimization
- **Scheduled:** Nightly job (2 AM)

**Event-Driven Re-evaluation (Amarelo)**
- **Trigger:** `customer.updated` event
- **Fluxo:**
  1. Customer data changed
  2. Find all dynamic segments
  3. Re-evaluate customer against each
  4. Add/remove as needed
  5. Update segment counts
- **Vantagem:** Segmentos sempre atualizados

---

## 11. MICROSERVIÇOS DETALHADOS - BLOCKCHAIN PLATFORM

### 11.1 Smart Contract Service

```mermaid
graph TB
    A[Other Services] -->|Deploy Contract| B[smart-contract-service]
    B --> C{Compile Contract}
    C --> D[Solidity Compiler]
    D --> E{Compilation OK?}
    E -->|No| F[Return Error]
    E -->|Yes| G[Estimate Gas]
    G --> H[Check Wallet Balance]
    H -->|Insufficient| I[Return Error]
    H -->|Sufficient| J[Send Transaction]
    J --> K[Ethereum Network]
    K --> L{Transaction Mined?}
    L -->|Success| M[Store Contract Address]
    L -->|Failed| N[Return Error]
    M --> O[(contracts_db)]
    M --> P[Verify on Etherscan]
    
    style B fill:#ff6b6b,color:#fff
    style D fill:#ffc107,color:#333
    style K fill:#ff6b6b,color:#fff
    style M fill:#4facfe,color:#fff
```

**Explicação:**

**Other Services (Topo)**
- **Consumers:**
  - giftcard-crud-service (mint NFT)
  - nft-mint-service
  - admin panel
- **Operações:**
  - Deploy new contract
  - Call contract function
  - Read contract state
  - Upgrade contract (proxy)

**smart-contract-service (Vermelho)**
- **Responsabilidade:** Interação com blockchain
- **Tecnologias:**
  - ethers.js v6
  - Foundry (compilação)
  - Hardhat (testing)
- **Funções:**
  - Compile Solidity code
  - Estimate gas costs
  - Sign transactions
  - Send to network
  - Wait for confirmations
  - Handle reverts
- **Segurança:**
  - Private key em HSM
  - Multi-sig para deploy
  - Gas limit validation

**Solidity Compiler (Amarelo)**
- **Versão:** solc 0.8.20+
- **Processo:**
  1. Parse .sol files
  2. Resolve imports
  3. Compile to bytecode
  4. Generate ABI
  5. Run optimizer
- **Output:**
  - Bytecode (deployment)
  - ABI (interface)
  - Source map (debugging)

**Ethereum Network (Vermelho)**
- **Networks suportadas:**
  - Ethereum Mainnet
  - Sepolia (testnet)
  - Polygon
  - Local (Anvil)
- **Transaction Flow:**
  1. Create transaction
  2. Sign with private key
  3. Send to node (Infura/Alchemy)
  4. Wait for inclusion in block
  5. Wait for confirmations (12 blocks)
  6. Return receipt
- **Gas:** Otimizado via chainlink-oracle-service

---

### 11.2 Chainlink Oracle Service

```mermaid
graph LR
    A[Price Request] --> B[chainlink-oracle-service]
    B --> C[Subscribe to Price Feed]
    C --> D[Chainlink Network]
    D --> E[Multiple Oracles]
    E --> F[Aggregated Price]
    F --> G[Update Local Cache]
    G --> H[(prices_db)]
    G --> I[Publish Price Update]
    I --> J[giftcard-service]
    I --> K[analytics-service]
    I --> L[mobile-app]
    
    M[Price Stale Check] --> N{Price Age > 1hr?}
    N -->|Yes| O[Request Fresh Price]
    N -->|No| P[Use Cached Price]
    
    style B fill:#43e97b,color:#333
    style D fill:#ffc107,color:#333
    style H fill:#4facfe,color:#fff
    style I fill:#ffc107,color:#333
```

**Explicação:**

**chainlink-oracle-service (Verde)**
- **Responsabilidade:** Obter preços externos confiáveis
- **Chainlink Feeds:**
  - ETH/USD: `0x694AA1769357215DE4FAC081bf1f309aDC325306` (Sepolia)
  - BTC/USD: Address configurada
  - LINK/USD: Address configurada
- **Funções:**
  - Subscribe a price feeds
  - Cache prices locally
  - Monitor staleness
  - Alert on stale prices
  - Convert currencies

**Chainlink Network (Amarelo)**
- **Como funciona:**
  1. Múltiplos oracles independentes
  2. Cada oracle consulta exchanges
  3. Aggregated median price
  4. Posted on-chain
  5. Updated ~every hour
- **Descentralização:**
  - 21+ independent node operators
  - Sybil resistant
  - Economic security
- **Por quê confiável?**
  - Data de múltiplas fontes
  - Sem single point of failure
  - Auditado extensivamente

**Update Local Cache**
- **Por quê cache?**
  - Evitar calls on-chain (gas)
  - Melhorar performance
  - Reduzir dependência externa
- **TTL:** 1 hora (mesmo que Chainlink)
- **Invalidation:**
  - Time-based (1 hour)
  - Event-based (on-chain update)
  - Manual (admin override)

---

## 12. MICROSERVIÇOS DETALHADOS - INFRASTRUCTURE

### 12.1 API Gateway

```mermaid
graph TB
    A[Client Apps] -->|All Requests| B[API Gateway]
    B --> C{Authentication}
    C -->|Invalid Token| D[401 Unauthorized]
    C -->|Valid Token| E{Rate Limit Check}
    E -->|Exceeded| F[429 Too Many Requests]
    E -->|OK| G{Route Request}
    
    G -->|/api/giftcards/*| H[giftcard-services]
    G -->|/api/crm/*| I[crm-services]
    G -->|/api/erp/*| J[erp-services]
    G -->|/api/blockchain/*| K[blockchain-services]
    G -->|/api/mobile/*| L[mobile-services]
    
    B --> M[Request Logging]
    B --> N[Response Transformation]
    B --> O[CORS Handling]
    B --> P[SSL Termination]
    B --> Q[Load Balancing]
    
    style B fill:#667eea,color:#fff
    style C fill:#ffc107,color:#333
    style E fill:#ffc107,color:#333
    style G fill:#ffc107,color:#333
```

**Explicação:**

**API Gateway (Roxo) - O "Recebador" Central**
- **Função:** Single entry point para todo o sistema
- **Por quê necessário?**
  - Centraliza autenticação
  - Rate limiting global
  - Request routing
  - Load balancing
  - SSL/TLS termination
  - CORS handling
  - Request/response transformation
  - API versioning
  - Request ID tracking

**Authentication (Amarelo)**
- **Fluxo:**
  1. Extract JWT from header: `Authorization: Bearer {token}`
  2. Verify signature
  3. Check expiration
  4. Extract user info
  5. Attach to request context
- **Se inválido:** Retorna 401 imediatamente
- **Se válido:** Prossegue para próximo check

**Rate Limit Check (Amarelo)**
- **Algorithm:** Token Bucket
- **Limits:**
  - Anonymous: 100 req/hour
  - Authenticated: 1000 req/hour
  - Admin: 10000 req/hour
- **Headers:**
  ```
  X-RateLimit-Limit: 1000
  X-RateLimit-Remaining: 950
  X-RateLimit-Reset: 1617724800
  ```
- **Se excedido:** Retorna 429 com retry-after

**Route Request (Amarelo)**
- **Routing table:**
  ```yaml
  /api/giftcards/*: giftcard-services:3001
  /api/crm/*: crm-services:3002
  /api/erp/*: erp-services:3003
  /api/blockchain/*: blockchain-services:3004
  /api/mobile/*: mobile-services:3005
  ```
- **Load balancing:** Round-robin ou least-connections
- **Service discovery:** Consul ou etcd

---

### 12.2 Auth Service

```mermaid
graph TB
    A[Login Request] --> B[auth-service]
    B --> C{Validate Credentials}
    C -->|Invalid| D[401 Invalid Credentials]
    C -->|Valid| E[Generate JWT Token]
    E --> F[Store Refresh Token]
    F --> G[(tokens_db)]
    G --> H[Return Access Token]
    H --> I[Return Refresh Token]
    
    J[Refresh Request] --> B
    B --> K{Validate Refresh Token}
    K -->|Invalid/Expired| L[Require Re-login]
    K -->|Valid| M[Generate New Access Token]
    M --> N[Return New Token]
    
    O[Logout Request] --> B
    B --> P[Blacklist Token]
    P --> Q[(blacklist_db)]
    
    style B fill:#ff6b6b,color:#fff
    style E fill:#ffc107,color:#333
    style G fill:#4facfe,color:#fff
    style Q fill:#4facfe,color:#fff
```

**Explicação:**

**auth-service (Vermelho)**
- **Importância:** Segurança de todo o sistema
- **Responsabilidades:**
  - User authentication
  - Token generation
  - Token validation
  - Token refresh
  - Token revocation
  - Password reset
  - Session management
- **Segurança:**
  - BCrypt password hashing (cost: 12)
  - JWT with short expiry (15 min)
  - Refresh tokens com longer expiry (7 days)
  - Token blacklist para logout
  - Rate limiting por IP

**Generate JWT Token (Amarelo)**
- **Payload:**
  ```json
  {
    "sub": "user-uuid",
    "email": "user@example.com",
    "roles": ["user"],
    "wallet": "0x...",
    "iat": 1617724800,
    "exp": 1617725700
  }
  ```
- **Signing:** RS256 (asymmetric)
- **Keys:**
  - Private key: Auth service only
  - Public key: Shared com todos serviços
- **Validation:** Cada serviço valida independentemente

**Token Blacklist (Centro)**
- **Por quê necessário?** JWTs são stateless, mas precisamos de logout
- **Implementation:**
  ```sql
  CREATE TABLE token_blacklist (
    jti VARCHAR(255) PRIMARY KEY,
    expires_at TIMESTAMP
  );
  ```
- **Cleanup:** Cron job remove expired tokens daily
- **Check:** Cada serviço verifica blacklist antes de aceitar token

---
