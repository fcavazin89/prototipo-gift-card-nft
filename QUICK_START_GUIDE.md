# 🚀 Guia Rápido - GiftyCard CRM & ERP System

## ✅ O QUE FOI CRIADO

### 📦 **Infraestrutura DevOps Completa**
- ✅ Docker Compose com 12+ serviços
- ✅ CI/CD Pipeline (GitHub Actions)
- ✅ Monitoring (Prometheus + Grafana)
- ✅ Log Aggregation (ELK Stack)
- ✅ Nginx Reverse Proxy
- ✅ Auto-scaling ready

### 🎯 **CRM (Customer Relationship Management)**
- ✅ Dashboard com métricas em tempo real
- ✅ Gestão de Clientes (CRUD completo)
- ✅ Sistema de segmentação de clientes
- ✅ Rastreamento de interações
- ✅ Integração com wallet blockchain
- ✅ Analytics e relatórios avançados

### 🏢 **ERP (Enterprise Resource Planning)**
- ✅ Dashboard empresarial
- ✅ Gestão de inventário
- ✅ Pedidos de compra e venda
- ✅ Gestão de fornecedores
- ✅ Sistema financeiro (faturas, pagamentos)
- ✅ Alertas de stock

### 🎁 **Ecossistema GiftyCard**
- ✅ Criação de Gift Cards com blockchain
- ✅ Resgate de Gift Cards
- ✅ NFT Integration
- ✅ Chainlink Price Feed
- ✅ Transaction tracking

---

## 🌐 URLs dos Serviços

| Serviço | URL | Porta |
|---------|-----|-------|
| **Main App** | http://localhost:3000 | 3000 |
| **CRM** | http://localhost:3002 | 3002 |
| **ERP** | http://localhost:3003 | 3003 |
| **Backend API** | http://localhost:3001 | 3001 |
| **Blockchain** | http://localhost:8545 | 8545 |
| **Grafana** | http://localhost:3004 | 3004 |
| **Prometheus** | http://localhost:9090 | 9090 |
| **Kibana** | http://localhost:5601 | 5601 |

---

## 🚀 COMO INICIAR

### Método 1: Docker (Recomendado)

```bash
# Iniciar tudo com um comando
.\start-all.bat

# OU manualmente
docker-compose up -d
```

### Método 2: Desenvolvimento Local

```bash
# Terminal 1 - Blockchain
anvil --port 8545 --chain-id 31337

# Terminal 2 - Backend
cd backend
npm install
npm start

# Terminal 3 - Main Frontend
cd frontend
npm install
npm start

# Terminal 4 - CRM
cd crm
npm install
npm start

# Terminal 5 - ERP
cd erp
npm install
npm start
```

---

## 🦊 Configuração MetaMask

1. Abra MetaMask
2. Adicionar rede:
   - **Nome**: Hardhat Local
   - **RPC**: http://localhost:8545
   - **Chain ID**: 31337
   - **Moeda**: ETH

3. Importar conta:
   - **Chave privada**: `0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80`
   - **Saldo**: 10,000 ETH (fictício)

---

## 📊 Endpoints da API

### CRM
```
GET    /api/crm/customers           # Listar clientes
POST   /api/crm/customers           # Criar cliente
GET    /api/crm/customers/:id       # Detalhes do cliente
```

### Gift Cards
```
GET    /api/giftcards               # Listar gift cards
POST   /api/giftcards               # Criar gift card
POST   /api/giftcards/:id/redeem    # Resgatar gift card
```

### Analytics
```
GET    /api/analytics/dashboard     # Dashboard overview
GET    /api/analytics/sales         # Sales analytics
GET    /api/analytics/giftcards     # Gift card stats
```

---

## 🗄️ Banco de Dados

### Módlos Criados:

**CRM:**
- `customers` - Clientes
- `customer_interactions` - Interações
- `customer_segments` - Segmentos

**ERP:**
- `products` - Produtos/Inventário
- `suppliers` - Fornecedores
- `purchase_orders` - Pedidos de compra
- `sales_orders` - Pedidos de venda
- `gift_cards` - Gift Cards
- `invoices` - Faturas
- `payments` - Pagamentos

**Blockchain:**
- `blockchain_transactions` - Transações
- `smart_contract_events` - Eventos
- `nft_metadata` - NFTs

---

## 📁 Estrutura de Arquivos

```
GIFTYCARD/
├── backend/               # API Node.js
│   ├── src/
│   │   ├── routes/       # Endpoints
│   │   │   ├── crm/      # CRM endpoints
│   │   │   ├── erp/      # ERP endpoints
│   │   │   └── giftcards.js
│   │   └── server.js
│   └── package.json
│
├── crm/                   # CRM React
│   ├── src/
│   │   ├── pages/        # Dashboard, Customers, etc
│   │   └── styles/
│   └── package.json
│
├── erp/                   # ERP React
│   ├── src/
│   │   ├── pages/        # Dashboard, Inventory, etc
│   │   └── styles/
│   └── package.json
│
├── frontend/              # Main React App
├── database/init.sql      # Database schema
├── docker-compose.yml     # Docker orchestration
├── .github/workflows/     # CI/CD pipeline
└── monitoring/            # Prometheus + Grafana
```

---

## 🔧 Comandos Úteis

### Docker
```bash
# Iniciar serviços
docker-compose up -d

# Parar serviços
docker-compose down

# Ver logs
docker-compose logs -f

# Ver status
docker-compose ps

# Rebuild
docker-compose up -d --build
```

### Desenvolvimento
```bash
# Instalar dependências
npm install --legacy-peer-deps

# Rodar testes
npm test

# Build produção
npm run build
```

---

## 📈 Monitoring

### Prometheus (http://localhost:9090)
- Métricas de performance
- HTTP request duration
- Database queries
- Blockchain transactions

### Grafana (http://localhost:3004)
- Dashboards visuais
- System overview
- API performance
- Business KPIs
- Login: admin / admin

### Kibana (http://localhost:5601)
- Log visualization
- Error tracking
- Activity monitoring

---

## 🎯 Próximos Passos

1. ✅ Acessar CRM: http://localhost:3002
2. ✅ Acessar ERP: http://localhost:3003
3. ✅ Conectar MetaMask
4. ✅ Criar primeiros clientes
5. ✅ Criar gift cards
6. ✅ Monitorar métricas

---

## 📚 Documentação Completa

- `README_COMPLETE_SYSTEM.md` - Documentação completa
- `SETUP_GUIDE.md` - Guia de instalação
- `METAMASK_SETUP.md` - Configuração MetaMask

---

## ⚠️ Notas Importantes

- **Blockchain Local**: Testnet privada, ETH fictício
- **Segurança**: Mude JWT_SECRET em produção
- **Performance**: Use Docker Compose para desenvolvimento
- **Produção**: Configure SSL e variáveis de ambiente seguras

---

**Status: ✅ SISTEMA COMPLETO E OPERACIONAL!**

Todos os serviços foram criados e estão prontos para uso.
