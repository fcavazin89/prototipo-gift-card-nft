# 🎁 GiftyCard - Blockchain CRM & ERP System

## 🚀 Complete Enterprise System with Blockchain Integration

GiftyCard is now a **full-featured enterprise system** with:
- ✅ **CRM** (Customer Relationship Management)
- ✅ **ERP** (Enterprise Resource Planning)
- ✅ **Blockchain Integration** (Smart Contracts & NFTs)
- ✅ **DevOps Infrastructure** (Docker, CI/CD, Monitoring)
- ✅ **Analytics & Reporting**

---

## 📋 System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    GIFTYCARD ECOSYSTEM                        │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │   Main App   │  │   CRM App    │  │   ERP App    │       │
│  │  (React)     │  │  (React)     │  │  (React)     │       │
│  │  :3000       │  │  :3002       │  │  :3003       │       │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘       │
│         │                  │                  │               │
│         └──────────────────┼──────────────────┘               │
│                            │                                  │
│                     ┌──────▼───────┐                          │
│                     │  Nginx Proxy │                          │
│                     │    :80/:443  │                          │
│                     └──────┬───────┘                          │
│                            │                                  │
│                     ┌──────▼───────┐                          │
│                     │  Backend API │                          │
│                     │   Node.js    │                          │
│                     │    :3001     │                          │
│                     └──────┬───────┘                          │
│                            │                                  │
│         ┌──────────────────┼──────────────────┐              │
│         │                  │                  │               │
│  ┌──────▼──────┐  ┌───────▼──────┐  ┌───────▼──────┐        │
│  │ PostgreSQL  │  │    Redis     │  │  Blockchain  │        │
│  │   :5432     │  │   :6379      │  │  (Anvil)     │        │
│  │             │  │              │  │   :8545      │        │
│  └─────────────┘  └──────────────┘  └──────────────┘        │
│                                                               │
│  ┌──────────────────────────────────────────────────┐        │
│  │          Monitoring & Logging                     │        │
│  │  Prometheus (:9090) | Grafana (:3004) | Kibana    │        │
│  └──────────────────────────────────────────────────┘        │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎯 Features Overview

### 1. **CRM - Customer Relationship Management**

#### Features:
- ✅ Customer Management (CRUD)
- ✅ Customer Segmentation
- ✅ Interaction Tracking
- ✅ Wallet Address Integration
- ✅ Customer Analytics & Reporting
- ✅ Loyalty Points System
- ✅ Customer Journey Tracking

#### Pages:
- **Dashboard**: Overview of key metrics
- **Customers**: List, search, create, view details
- **Interactions**: Track all customer communications
- **Segments**: Group customers by criteria

### 2. **ERP - Enterprise Resource Planning**

#### Features:
- ✅ Inventory Management
- ✅ Purchase Orders
- ✅ Sales Orders
- ✅ Supplier Management
- ✅ Financial Management
- ✅ Invoice Tracking
- ✅ Payment Processing
- ✅ Stock Alerts & Monitoring

#### Pages:
- **Dashboard**: Business overview
- **Inventory**: Product & stock management
- **Orders**: Sales & purchase orders
- **Suppliers**: Vendor management
- **Finance**: Invoices & payments

### 3. **Gift Card System**

#### Features:
- ✅ Gift Card Creation (On-chain)
- ✅ Gift Card Redemption
- ✅ Balance Tracking
- ✅ Transaction History
- ✅ NFT Integration
- ✅ Multi-currency Support

### 4. **Blockchain Integration**

#### Smart Contracts:
- ✅ GiftyCard Main Contract
- ✅ VoucherNFT Contract
- ✅ TradingPlatform Contract
- ✅ Chainlink Price Feed

#### Blockchain Features:
- ✅ Transaction Tracking
- ✅ Event Monitoring
- ✅ NFT Metadata Storage
- ✅ Wallet Integration

### 5. **DevOps Infrastructure**

#### Docker Services:
```yaml
- blockchain (Anvil)
- api (Node.js Backend)
- crm-frontend (React CRM)
- erp-frontend (React ERP)
- main-frontend (React Main App)
- postgres (Database)
- redis (Cache)
- prometheus (Metrics)
- grafana (Dashboards)
- elasticsearch (Logs)
- kibana (Log Visualization)
- nginx (Reverse Proxy)
```

#### CI/CD Pipeline:
- ✅ Automated Testing (GitHub Actions)
- ✅ Security Analysis (Slither)
- ✅ Docker Build & Push
- ✅ Automated Deployment

#### Monitoring:
- ✅ Prometheus Metrics
- ✅ Grafana Dashboards
- ✅ Elasticsearch Logs
- ✅ Kibana Visualization

---

## 🚀 Quick Start

### Option 1: Docker (Recommended)

```bash
# Start all services
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

### Option 2: Local Development

#### 1. Start Blockchain

```bash
# Using Anvil (Foundry)
anvil --port 8545 --chain-id 31337
```

#### 2. Start Backend API

```bash
cd backend
npm install
npm start
```

#### 3. Start Main Frontend

```bash
cd frontend
npm install
npm start
```

#### 4. Start CRM

```bash
cd crm
npm install
npm start
```

#### 5. Start ERP

```bash
cd erp
npm install
npm start
```

---

## 🌐 Service URLs

| Service | URL | Description |
|---------|-----|-------------|
| **Main App** | http://localhost:3000 | GiftyCard main application |
| **CRM** | http://localhost:3002 | Customer Relationship Management |
| **ERP** | http://localhost:3003 | Enterprise Resource Planning |
| **Backend API** | http://localhost:3001 | REST API |
| **Blockchain** | http://localhost:8545 | Local blockchain (Anvil) |
| **PostgreSQL** | localhost:5432 | Database |
| **Redis** | localhost:6379 | Cache |
| **Prometheus** | http://localhost:9090 | Metrics |
| **Grafana** | http://localhost:3004 | Dashboards (admin/admin) |
| **Kibana** | http://localhost:5601 | Log visualization |

---

## 📁 Project Structure

```
GIFTYCARD-SMARTCONTRACTS/
├── backend/                    # Backend API (Node.js)
│   ├── src/
│   │   ├── routes/            # API routes
│   │   │   ├── crm/           # CRM endpoints
│   │   │   ├── erp/           # ERP endpoints
│   │   │   ├── finance/       # Finance endpoints
│   │   │   ├── blockchain/    # Blockchain endpoints
│   │   │   └── giftcards.js   # Gift card operations
│   │   └── server.js          # Main server file
│   ├── package.json
│   └── Dockerfile
│
├── crm/                        # CRM Frontend (React)
│   ├── src/
│   │   ├── pages/             # Page components
│   │   │   ├── Dashboard.js
│   │   │   ├── Customers.js
│   │   │   ├── CustomerDetail.js
│   │   │   ├── Interactions.js
│   │   │   └── Segments.js
│   │   └── styles/            # CSS files
│   ├── package.json
│   └── Dockerfile
│
├── erp/                        # ERP Frontend (React)
│   ├── src/
│   │   ├── pages/             # Page components
│   │   │   ├── Dashboard.js
│   │   │   ├── Inventory.js
│   │   │   ├── Orders.js
│   │   │   ├── Suppliers.js
│   │   │   └── Finance.js
│   │   └── styles/            # CSS files
│   ├── package.json
│   └── Dockerfile
│
├── frontend/                   # Main Frontend (React)
│   ├── src/
│   │   ├── components/
│   │   └── styles/
│   ├── package.json
│   └── Dockerfile
│
├── database/
│   └── init.sql               # Database schema & seed
│
├── monitoring/
│   ├── prometheus.yml         # Prometheus config
│   └── grafana/               # Grafana dashboards
│
├── nginx/
│   └── nginx.conf             # Reverse proxy config
│
├── .github/workflows/
│   └── ci-cd.yml              # CI/CD pipeline
│
├── docker-compose.yml         # Docker orchestration
└── README.md                  # This file
```

---

## 🔧 Configuration

### Environment Variables

Create `.env` file in backend directory:

```env
# Server
NODE_ENV=development
PORT=3001

# Database
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/giftycard

# Redis
REDIS_URL=redis://localhost:6379

# Blockchain
BLOCKCHAIN_URL=http://localhost:8545
PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# JWT
JWT_SECRET=your-secret-key-change-in-production
```

---

## 📊 API Endpoints

### CRM Endpoints

```
GET    /api/crm/customers              # List customers
POST   /api/crm/customers              # Create customer
GET    /api/crm/customers/:id          # Get customer details
PUT    /api/crm/customers/:id          # Update customer
DELETE /api/crm/customers/:id          # Delete customer
GET    /api/crm/customers/:id/analytics # Customer analytics
```

### Gift Card Endpoints

```
GET    /api/giftcards                  # List gift cards
POST   /api/giftcards                  # Create gift card
POST   /api/giftcards/:id/redeem       # Redeem gift card
POST   /api/giftcards/:id/topup        # Top up gift card
GET    /api/giftcards/:id/transactions # Transaction history
GET    /api/giftcards/stats/summary    # Gift card statistics
```

### Analytics Endpoints

```
GET    /api/analytics/dashboard        # Dashboard overview
GET    /api/analytics/sales            # Sales analytics
GET    /api/analytics/giftcards        # Gift card analytics
GET    /api/analytics/customers        # Customer analytics
GET    /api/analytics/inventory        # Inventory analytics
GET    /api/analytics/blockchain       # Blockchain analytics
GET    /api/analytics/financial        # Financial reports
```

---

## 🎨 Screenshots

### CRM Dashboard
- Customer overview
- Sales metrics
- Gift card statistics
- Recent activity feed

### ERP Dashboard
- Inventory status
- Order tracking
- Stock alerts
- Purchase orders

### Gift Card Management
- Create new cards
- Redeem cards
- View transaction history
- Check balances

---

## 🔒 Security

### Implemented:
- ✅ Helmet.js security headers
- ✅ CORS protection
- ✅ Rate limiting
- ✅ Input validation (express-validator)
- ✅ SQL injection prevention (parameterized queries)
- ✅ JWT authentication
- ✅ Password hashing (bcrypt)

### Blockchain Security:
- ✅ Smart contract auditing (Slither)
- ✅ Transaction validation
- ✅ Access control
- ✅ Event logging

---

## 📈 Monitoring

### Prometheus Metrics
- HTTP request duration
- Request rate
- Error rate
- Database query time
- Blockchain transactions

### Grafana Dashboards
- System overview
- API performance
- Database metrics
- Blockchain activity
- Business KPIs

### ELK Stack
- Elasticsearch: Log storage
- Kibana: Log visualization
- Winlogbeat: Log shipping

---

## 🧪 Testing

```bash
# Backend tests
cd backend
npm test

# Frontend tests
cd crm
npm test

# ERP tests
cd erp
npm test

# Smart contract tests
npx hardhat test
forge test
```

---

## 🚢 Deployment

### Docker Production

```bash
# Build and start
docker-compose -f docker-compose.yml up -d

# Scale services
docker-compose up -d --scale api=3

# Update
docker-compose pull
docker-compose up -d
```

### Manual Deployment

```bash
# Install dependencies
npm install --legacy-peer-deps

# Build frontend
cd frontend && npm run build

# Build CRM
cd ../crm && npm run build

# Build ERP
cd ../erp && npm run build

# Start backend
cd ../backend
NODE_ENV=production npm start
```

---

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

---

## 📄 License

This project is licensed under the MIT License.

---

## 🎯 Roadmap

- [ ] Mobile App (React Native)
- [ ] Multi-chain Support
- [ ] Advanced Analytics (ML)
- [ ] Email Marketing Integration
- [ ] Payment Gateway Integration
- [ ] Multi-language Support
- [ ] Advanced Reporting
- [ ] API Gateway (Kong)
- [ ] Service Mesh (Istio)
- [ ] Kubernetes Deployment

---

## 📞 Support

For support, email support@giftycard.com or open an issue in the repository.

---

## 🙏 Acknowledgments

- **Chainlink** for oracle services
- **Foundry** for smart contract development
- **OpenZeppelin** for secure contract templates
- **React** for frontend framework
- **Node.js** for backend runtime
- **PostgreSQL** for database
- **Docker** for containerization

---

**Built with ❤️ by GiftyCard Team**

*Last Updated: April 2026*
