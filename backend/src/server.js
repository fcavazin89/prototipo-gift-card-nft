const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const compression = require('compression');
const dotenv = require('dotenv');
const { Pool } = require('pg');
const { ethers } = require('ethers');
const winston = require('winston');
const promClient = require('prom-client');

// Load environment variables
dotenv.config();

// Initialize Express app
const app = express();
const PORT = process.env.PORT || 3001;

// ==========================================
// Middleware
// ==========================================

// Security headers
app.use(helmet());

// CORS configuration
app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true
}));

// Body parsing
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Compression
app.use(compression());

// Logging
app.use(morgan('combined'));

// ==========================================
// Database Connection
// ==========================================

const pool = new Pool({
  connectionString: process.env.DATABASE_URL || 'postgresql://postgres:postgres@localhost:5432/giftycard',
  ssl: process.env.NODE_ENV === 'production' ? { rejectUnauthorized: false } : false
});

// Test database connection
pool.query('SELECT NOW()', (err, res) => {
  if (err) {
    console.error('Database connection error:', err);
  } else {
    console.log('✅ Database connected successfully');
  }
});

// ==========================================
// Blockchain Connection
// ==========================================

const provider = new ethers.JsonRpcProvider(
  process.env.BLOCKCHAIN_URL || 'http://localhost:8545'
);

let wallet;
try {
  wallet = new ethers.Wallet(process.env.PRIVATE_KEY || '0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80', provider);
  console.log('✅ Blockchain wallet connected:', wallet.address);
} catch (error) {
  console.error('Blockchain connection error:', error);
}

// ==========================================
// Logging Configuration
// ==========================================

const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  ),
  transports: [
    new winston.transports.File({ filename: 'logs/error.log', level: 'error' }),
    new winston.transports.File({ filename: 'logs/combined.log' })
  ]
});

if (process.env.NODE_ENV !== 'production') {
  logger.add(new winston.transports.Console({
    format: winston.format.simple()
  }));
}

// ==========================================
// Prometheus Metrics
// ==========================================

const register = new promClient.Registry();
promClient.collectDefaultMetrics({ register });

const httpRequestDuration = new promClient.Histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'route', 'status_code'],
  registers: [register]
});

app.use((req, res, next) => {
  const end = httpRequestDuration.startTimer();
  res.on('finish', () => {
    end({
      method: req.method,
      route: req.route?.path || req.path,
      status_code: res.statusCode
    });
  });
  next();
});

// Metrics endpoint
app.get('/metrics', async (req, res) => {
  res.set('Content-Type', register.contentType);
  res.end(await register.metrics());
});

// ==========================================
// Health Check
// ==========================================

app.get('/health', async (req, res) => {
  try {
    const dbCheck = await pool.query('SELECT 1');
    const blockchainCheck = await provider.getBlockNumber();
    
    res.json({
      status: 'healthy',
      timestamp: new Date().toISOString(),
      database: 'connected',
      blockchain: `Block #${blockchainCheck}`,
      uptime: process.uptime()
    });
  } catch (error) {
    res.status(503).json({
      status: 'unhealthy',
      error: error.message
    });
  }
});

// ==========================================
// Routes
// ==========================================

// CRM Routes
app.use('/api/crm/customers', require('./routes/crm/customers'));
app.use('/api/crm/interactions', require('./routes/crm/interactions'));
app.use('/api/crm/segments', require('./routes/crm/segments'));

// ERP Routes
app.use('/api/erp/products', require('./routes/erp/products'));
app.use('/api/erp/suppliers', require('./routes/erp/suppliers'));
app.use('/api/erp/purchase-orders', require('./routes/erp/purchaseOrders'));
app.use('/api/erp/sales-orders', require('./routes/erp/salesOrders'));
app.use('/api/erp/inventory', require('./routes/erp/inventory'));

// Gift Card Routes
app.use('/api/giftcards', require('./routes/giftcards'));
app.use('/api/giftcards/transactions', require('./routes/giftcardTransactions'));

// Finance Routes
app.use('/api/finance/invoices', require('./routes/finance/invoices'));
app.use('/api/finance/payments', require('./routes/finance/payments'));

// Blockchain Routes
app.use('/api/blockchain/transactions', require('./routes/blockchain/transactions'));
app.use('/api/blockchain/events', require('./routes/blockchain/events'));
app.use('/api/blockchain/nft', require('./routes/blockchain/nft'));

// Analytics Routes
app.use('/api/analytics', require('./routes/analytics'));

// ==========================================
// Error Handling
// ==========================================

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    error: 'Route not found',
    path: req.originalUrl
  });
});

// Global error handler
app.use((err, req, res, next) => {
  logger.error('Unhandled error:', {
    message: err.message,
    stack: err.stack,
    url: req.originalUrl
  });

  res.status(err.status || 500).json({
    error: process.env.NODE_ENV === 'production' ? 'Internal Server Error' : err.message,
    message: err.message
  });
});

// ==========================================
// Start Server
// ==========================================

app.listen(PORT, () => {
  console.log(`\n🚀 GiftyCard API Server`);
  console.log(`📡 Port: ${PORT}`);
  console.log(`🌍 Environment: ${process.env.NODE_ENV || 'development'}`);
  console.log(`📊 Health: http://localhost:${PORT}/health`);
  console.log(`📈 Metrics: http://localhost:${PORT}/metrics\n`);
});

// Graceful shutdown
process.on('SIGTERM', async () => {
  console.log('SIGTERM signal received: closing HTTP server');
  await pool.end();
  process.exit(0);
});

process.on('unhandledRejection', (reason, promise) => {
  logger.error('Unhandled Rejection at:', { promise, reason });
});

module.exports = { app, pool, provider, wallet, logger };
