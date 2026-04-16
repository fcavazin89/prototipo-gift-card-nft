-- GiftyCard Database Schema
-- CRM, ERP, and Blockchain Integration

-- ==========================================
-- CRM MODULE
-- ==========================================

-- Customers Table
CREATE TABLE customers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    company VARCHAR(255),
    wallet_address VARCHAR(42),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended')),
    total_purchases DECIMAL(15, 2) DEFAULT 0,
    total_spent DECIMAL(15, 2) DEFAULT 0,
    loyalty_points INTEGER DEFAULT 0,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Customer Interactions
CREATE TABLE customer_interactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL CHECK (type IN ('email', 'call', 'meeting', 'support', 'purchase')),
    subject VARCHAR(255),
    description TEXT,
    blockchain_tx_hash VARCHAR(66),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'cancelled')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Customer Segments
CREATE TABLE customer_segments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    description TEXT,
    criteria JSONB,
    customer_count INTEGER DEFAULT 0
);

-- Customer-Segment Relationship
CREATE TABLE customer_segment_relations (
    customer_id UUID REFERENCES customers(id) ON DELETE CASCADE,
    segment_id UUID REFERENCES customer_segments(id) ON DELETE CASCADE,
    PRIMARY KEY (customer_id, segment_id)
);

-- ==========================================
-- ERP MODULE
-- ==========================================

-- Products/Inventory Table
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sku VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(100),
    price DECIMAL(15, 2) NOT NULL,
    cost DECIMAL(15, 2),
    stock_quantity INTEGER DEFAULT 0,
    reorder_level INTEGER DEFAULT 10,
    blockchain_token_id VARCHAR(100),
    nft_contract_address VARCHAR(42),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'discontinued')),
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Suppliers Table
CREATE TABLE suppliers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    contact_person VARCHAR(100),
    email VARCHAR(255),
    phone VARCHAR(20),
    address TEXT,
    wallet_address VARCHAR(42),
    payment_terms VARCHAR(100),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended')),
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Purchase Orders
CREATE TABLE purchase_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    po_number VARCHAR(50) UNIQUE NOT NULL,
    supplier_id UUID REFERENCES suppliers(id),
    order_date DATE DEFAULT CURRENT_DATE,
    expected_delivery DATE,
    total_amount DECIMAL(15, 2),
    status VARCHAR(30) DEFAULT 'draft' CHECK (status IN ('draft', 'sent', 'confirmed', 'received', 'cancelled')),
    blockchain_tx_hash VARCHAR(66),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Purchase Order Items
CREATE TABLE purchase_order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    purchase_order_id UUID REFERENCES purchase_orders(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id),
    quantity INTEGER NOT NULL,
    unit_price DECIMAL(15, 2) NOT NULL,
    total_price DECIMAL(15, 2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    received_quantity INTEGER DEFAULT 0
);

-- Sales Orders
CREATE TABLE sales_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_number VARCHAR(50) UNIQUE NOT NULL,
    customer_id UUID REFERENCES customers(id),
    order_date DATE DEFAULT CURRENT_DATE,
    total_amount DECIMAL(15, 2),
    status VARCHAR(30) DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'shipped', 'delivered', 'cancelled', 'refunded')),
    payment_status VARCHAR(20) DEFAULT 'unpaid' CHECK (payment_status IN ('unpaid', 'partial', 'paid')),
    payment_method VARCHAR(50) CHECK (payment_method IN ('crypto', 'fiat', 'gift_card', 'mixed')),
    blockchain_tx_hash VARCHAR(66),
    shipping_address TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sales Order Items
CREATE TABLE sales_order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sales_order_id UUID REFERENCES sales_orders(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id),
    quantity INTEGER NOT NULL,
    unit_price DECIMAL(15, 2) NOT NULL,
    total_price DECIMAL(15, 2) GENERATED ALWAYS AS (quantity * unit_price) STORED
);

-- Gift Cards
CREATE TABLE gift_cards (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    card_number VARCHAR(50) UNIQUE NOT NULL,
    customer_id UUID REFERENCES customers(id),
    initial_balance DECIMAL(15, 2) NOT NULL,
    current_balance DECIMAL(15, 2) NOT NULL,
    currency VARCHAR(10) DEFAULT 'USD',
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'redeemed', 'expired', 'cancelled')),
    issued_date DATE DEFAULT CURRENT_DATE,
    expiry_date DATE,
    blockchain_contract_address VARCHAR(42),
    blockchain_token_id VARCHAR(100),
    blockchain_tx_hash VARCHAR(66),
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Gift Card Transactions
CREATE TABLE gift_card_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gift_card_id UUID REFERENCES gift_cards(id),
    type VARCHAR(30) NOT NULL CHECK (type IN ('issue', 'redeem', 'topup', 'refund', 'transfer')),
    amount DECIMAL(15, 2) NOT NULL,
    balance_after DECIMAL(15, 2) NOT NULL,
    reference_id UUID,
    blockchain_tx_hash VARCHAR(66),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- FINANCE MODULE
-- ==========================================

-- Invoices
CREATE TABLE invoices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    invoice_number VARCHAR(50) UNIQUE NOT NULL,
    sales_order_id UUID REFERENCES sales_orders(id),
    customer_id UUID REFERENCES customers(id),
    issue_date DATE DEFAULT CURRENT_DATE,
    due_date DATE,
    subtotal DECIMAL(15, 2),
    tax_amount DECIMAL(15, 2),
    total_amount DECIMAL(15, 2),
    amount_paid DECIMAL(15, 2) DEFAULT 0,
    status VARCHAR(20) DEFAULT 'draft' CHECK (status IN ('draft', 'sent', 'paid', 'overdue', 'cancelled')),
    blockchain_tx_hash VARCHAR(66),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Payments
CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payment_number VARCHAR(50) UNIQUE NOT NULL,
    invoice_id UUID REFERENCES invoices(id),
    customer_id UUID REFERENCES customers(id),
    amount DECIMAL(15, 2) NOT NULL,
    payment_method VARCHAR(50) CHECK (payment_method IN ('crypto', 'bank_transfer', 'gift_card', 'cash')),
    payment_date DATE DEFAULT CURRENT_DATE,
    blockchain_tx_hash VARCHAR(66),
    status VARCHAR(20) DEFAULT 'completed' CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- BLOCKCHAIN MODULE
-- ==========================================

-- Blockchain Transactions
CREATE TABLE blockchain_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tx_hash VARCHAR(66) UNIQUE NOT NULL,
    block_number BIGINT,
    from_address VARCHAR(42),
    to_address VARCHAR(42),
    value DECIMAL(30, 18),
    gas_used BIGINT,
    gas_price DECIMAL(30, 18),
    transaction_type VARCHAR(50) CHECK (transaction_type IN ('gift_card_issue', 'gift_card_redeem', 'nft_mint', 'nft_transfer', 'payment', 'contract_call')),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'failed')),
    confirmations INTEGER DEFAULT 0,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Smart Contract Events
CREATE TABLE smart_contract_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    contract_address VARCHAR(42) NOT NULL,
    event_name VARCHAR(100) NOT NULL,
    tx_hash VARCHAR(66) REFERENCES blockchain_transactions(tx_hash),
    block_number BIGINT,
    log_index INTEGER,
    event_data JSONB,
    parsed_data JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- NFT Metadata
CREATE TABLE nft_metadata (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    token_id VARCHAR(100) NOT NULL,
    contract_address VARCHAR(42) NOT NULL,
    owner_address VARCHAR(42),
    name VARCHAR(255),
    description TEXT,
    image_url VARCHAR(500),
    attributes JSONB,
    token_uri VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(token_id, contract_address)
);

-- ==========================================
-- ANALYTICS & REPORTING
-- ==========================================

-- Dashboard Metrics
CREATE TABLE dashboard_metrics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    metric_name VARCHAR(100) NOT NULL,
    metric_value DECIMAL(15, 2),
    metric_type VARCHAR(50) CHECK (metric_type IN ('daily', 'weekly', 'monthly', 'yearly')),
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Activity Logs
CREATE TABLE activity_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50),
    entity_id UUID,
    details JSONB,
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- INDEXES
-- ==========================================

CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_customers_wallet ON customers(wallet_address);
CREATE INDEX idx_customers_status ON customers(status);
CREATE INDEX idx_products_sku ON products(sku);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_gift_cards_number ON gift_cards(card_number);
CREATE INDEX idx_gift_cards_customer ON gift_cards(customer_id);
CREATE INDEX idx_gift_cards_status ON gift_cards(status);
CREATE INDEX idx_sales_orders_customer ON sales_orders(customer_id);
CREATE INDEX idx_sales_orders_status ON sales_orders(status);
CREATE INDEX idx_blockchain_tx_hash ON blockchain_transactions(tx_hash);
CREATE INDEX idx_blockchain_from ON blockchain_transactions(from_address);
CREATE INDEX idx_blockchain_to ON blockchain_transactions(to_address);
CREATE INDEX idx_smart_contract_events ON smart_contract_events(contract_address);
CREATE INDEX idx_nft_metadata_contract ON nft_metadata(contract_address);
CREATE INDEX idx_nft_metadata_owner ON nft_metadata(owner_address);

-- ==========================================
-- VIEWS
-- ==========================================

-- Customer Summary View
CREATE VIEW customer_summary AS
SELECT 
    c.id,
    c.email,
    c.first_name || ' ' || c.last_name as full_name,
    c.wallet_address,
    c.status,
    c.total_purchases,
    c.total_spent,
    c.loyalty_points,
    COUNT(DISTINCT gc.id) as gift_cards_count,
    COALESCE(SUM(gc.current_balance), 0) as total_gift_card_balance,
    COUNT(DISTINCT so.id) as orders_count,
    MAX(so.created_at) as last_order_date
FROM customers c
LEFT JOIN gift_cards gc ON c.id = gc.customer_id AND gc.status = 'active'
LEFT JOIN sales_orders so ON c.id = so.customer_id AND so.status != 'cancelled'
GROUP BY c.id;

-- Sales Analytics View
CREATE VIEW sales_analytics AS
SELECT 
    DATE_TRUNC('day', so.created_at) as sale_date,
    COUNT(DISTINCT so.id) as total_orders,
    COUNT(DISTINCT so.customer_id) as unique_customers,
    SUM(so.total_amount) as total_revenue,
    AVG(so.total_amount) as avg_order_value,
    so.payment_method,
    so.status
FROM sales_orders so
WHERE so.status != 'cancelled'
GROUP BY DATE_TRUNC('day', so.created_at), so.payment_method, so.status;

-- Inventory Status View
CREATE VIEW inventory_status AS
SELECT 
    p.id,
    p.sku,
    p.name,
    p.category,
    p.stock_quantity,
    p.reorder_level,
    p.price,
    p.cost,
    CASE 
        WHEN p.stock_quantity = 0 THEN 'out_of_stock'
        WHEN p.stock_quantity <= p.reorder_level THEN 'low_stock'
        ELSE 'in_stock'
    END as stock_status,
    (p.stock_quantity * p.cost) as inventory_value
FROM products p;

-- ==========================================
-- FUNCTIONS & TRIGGERS
-- ==========================================

-- Auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sales_orders_updated_at BEFORE UPDATE ON sales_orders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_gift_cards_updated_at BEFORE UPDATE ON gift_cards
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ==========================================
-- INITIAL DATA
-- ==========================================

-- Insert default admin customer
INSERT INTO customers (email, first_name, last_name, wallet_address, status) VALUES
('admin@giftycard.com', 'Admin', 'User', '0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266', 'active');

-- Insert sample products
INSERT INTO products (sku, name, description, category, price, cost, stock_quantity) VALUES
('GC-001', 'GiftyCard Standard $50', 'Standard gift card with $50 value', 'gift_card', 50.00, 45.00, 1000),
('GC-002', 'GiftyCard Premium $100', 'Premium gift card with $100 value', 'gift_card', 100.00, 90.00, 500),
('GC-003', 'GiftyCard Elite $250', 'Elite gift card with $250 value', 'gift_card', 250.00, 225.00, 200);
