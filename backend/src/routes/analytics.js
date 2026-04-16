const express = require('express');
const router = express.Router();
const { pool } = require('../server');

// Dashboard overview
router.get('/dashboard', async (req, res) => {
  try {
    const [
      customers,
      sales,
      giftCards,
      revenue,
      inventory
    ] = await Promise.all([
      pool.query(`SELECT COUNT(*) as total, 
        COUNT(CASE WHEN status = 'active' THEN 1 END) as active
        FROM customers`),
      
      pool.query(`SELECT 
        COUNT(*) as total_orders,
        COALESCE(SUM(total_amount), 0) as total_sales,
        COALESCE(AVG(total_amount), 0) as avg_order_value
        FROM sales_orders 
        WHERE status != 'cancelled'`),
      
      pool.query(`SELECT 
        COUNT(*) as total_cards,
        COALESCE(SUM(initial_balance), 0) as total_issued,
        COALESCE(SUM(current_balance), 0) as total_outstanding
        FROM gift_cards`),
      
      pool.query(`SELECT 
        COALESCE(SUM(amount_paid), 0) as total_revenue,
        COUNT(CASE WHEN status = 'paid' THEN 1 END) as paid_invoices
        FROM payments 
        WHERE status = 'completed'`),
      
      pool.query(`SELECT 
        COUNT(*) as total_products,
        SUM(stock_quantity) as total_stock,
        COUNT(CASE WHEN stock_quantity <= reorder_level THEN 1 END) as low_stock
        FROM products`)
    ]);

    res.json({
      success: true,
      data: {
        customers: customers.rows[0],
        sales: sales.rows[0],
        gift_cards: giftCards.rows[0],
        revenue: revenue.rows[0],
        inventory: inventory.rows[0]
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Sales analytics
router.get('/sales', async (req, res) => {
  try {
    const { period = '30' } = req.query;

    const dailySales = await pool.query(`
      SELECT 
        DATE(created_at) as date,
        COUNT(*) as orders,
        SUM(total_amount) as revenue,
        AVG(total_amount) as avg_value
      FROM sales_orders
      WHERE created_at >= NOW() - INTERVAL '${period} days'
        AND status != 'cancelled'
      GROUP BY DATE(created_at)
      ORDER BY date DESC
    `);

    const paymentMethods = await pool.query(`
      SELECT 
        payment_method,
        COUNT(*) as count,
        SUM(total_amount) as total,
        ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
      FROM sales_orders
      WHERE status != 'cancelled'
        AND created_at >= NOW() - INTERVAL '${period} days'
      GROUP BY payment_method
    `);

    const topCustomers = await pool.query(`
      SELECT 
        c.id,
        c.first_name || ' ' || c.last_name as name,
        COUNT(so.id) as orders,
        SUM(so.total_amount) as total_spent,
        c.email
      FROM sales_orders so
      JOIN customers c ON so.customer_id = c.id
      WHERE so.created_at >= NOW() - INTERVAL '${period} days'
        AND so.status != 'cancelled'
      GROUP BY c.id, c.first_name, c.last_name, c.email
      ORDER BY total_spent DESC
      LIMIT 10
    `);

    res.json({
      success: true,
      data: {
        daily_sales: dailySales.rows,
        payment_methods: paymentMethods.rows,
        top_customers: topCustomers.rows
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Gift card analytics
router.get('/giftcards', async (req, res) => {
  try {
    const { period = '30' } = req.query;

    const issuanceTrend = await pool.query(`
      SELECT 
        DATE(created_at) as date,
        COUNT(*) as issued,
        SUM(initial_balance) as total_value
      FROM gift_cards
      WHERE created_at >= NOW() - INTERVAL '${period} days'
      GROUP BY DATE(created_at)
      ORDER BY date DESC
    `);

    const redemptionStats = await pool.query(`
      SELECT 
        DATE(gct.created_at) as date,
        COUNT(*) as redemptions,
        SUM(gct.amount) as total_redeemed
      FROM gift_card_transactions gct
      JOIN gift_cards gc ON gct.gift_card_id = gc.id
      WHERE gct.type = 'redeem'
        AND gct.created_at >= NOW() - INTERVAL '${period} days'
      GROUP BY DATE(gct.created_at)
      ORDER BY date DESC
    `);

    const balanceDistribution = await pool.query(`
      SELECT 
        CASE 
          WHEN current_balance = 0 THEN 'Empty'
          WHEN current_balance < 25 THEN 'Low ($0-$25)'
          WHEN current_balance < 100 THEN 'Medium ($25-$100)'
          ELSE 'High ($100+)'
        END as range,
        COUNT(*) as count,
        SUM(current_balance) as total
      FROM gift_cards
      WHERE status = 'active'
      GROUP BY range
    `);

    res.json({
      success: true,
      data: {
        issuance_trend: issuanceTrend.rows,
        redemption_stats: redemptionStats.rows,
        balance_distribution: balanceDistribution.rows
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Customer analytics
router.get('/customers', async (req, res) => {
  try {
    const { period = '30' } = req.query;

    const customerGrowth = await pool.query(`
      SELECT 
        DATE(created_at) as date,
        COUNT(*) as new_customers,
        SUM(COUNT(*)) OVER (ORDER BY DATE(created_at)) as cumulative_customers
      FROM customers
      WHERE created_at >= NOW() - INTERVAL '${period} days'
      GROUP BY DATE(created_at)
      ORDER BY date DESC
    `);

    const customerSegments = await pool.query(`
      SELECT 
        CASE 
          WHEN total_spent < 100 THEN 'Bronze'
          WHEN total_spent < 500 THEN 'Silver'
          WHEN total_spent < 1000 THEN 'Gold'
          ELSE 'Platinum'
        END as segment,
        COUNT(*) as count,
        AVG(total_spent) as avg_spent
      FROM customer_summary
      GROUP BY segment
    `);

    const retentionRate = await pool.query(`
      WITH monthly_customers AS (
        SELECT 
          DATE_TRUNC('month', created_at) as month,
          COUNT(DISTINCT id) as customers
        FROM customers
        GROUP BY DATE_TRUNC('month')
      )
      SELECT 
        month,
        customers,
        LAG(customers) OVER (ORDER BY month) as prev_month_customers,
        ROUND(
          (customers - LAG(customers) OVER (ORDER BY month)) * 100.0 / 
          NULLIF(LAG(customers) OVER (ORDER BY month), 0), 2
        ) as growth_rate
      FROM monthly_customers
      ORDER BY month DESC
      LIMIT 12
    `);

    res.json({
      success: true,
      data: {
        customer_growth: customerGrowth.rows,
        customer_segments: customerSegments.rows,
        retention_rate: retentionRate.rows
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Inventory analytics
router.get('/inventory', async (req, res) => {
  try {
    const inventoryStatus = await pool.query(`
      SELECT 
        category,
        COUNT(*) as products,
        SUM(stock_quantity) as total_stock,
        SUM(stock_quantity * cost) as inventory_value,
        COUNT(CASE WHEN stock_quantity = 0 THEN 1 END) as out_of_stock,
        COUNT(CASE WHEN stock_quantity <= reorder_level AND stock_quantity > 0 THEN 1 END) as low_stock
      FROM products
      GROUP BY category
    `);

    const topProducts = await pool.query(`
      SELECT 
        p.name,
        p.sku,
        p.category,
        SUM(soi.quantity) as total_sold,
        SUM(soi.total_price) as total_revenue
      FROM sales_order_items soi
      JOIN products p ON soi.product_id = p.id
      JOIN sales_orders so ON soi.sales_order_id = so.id
      WHERE so.status != 'cancelled'
      GROUP BY p.id, p.name, p.sku, p.category
      ORDER BY total_sold DESC
      LIMIT 10
    `);

    res.json({
      success: true,
      data: {
        inventory_status: inventoryStatus.rows,
        top_products: topProducts.rows
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Blockchain analytics
router.get('/blockchain', async (req, res) => {
  try {
    const { period = '30' } = req.query;

    const txVolume = await pool.query(`
      SELECT 
        DATE(created_at) as date,
        COUNT(*) as transactions,
        COUNT(CASE WHEN status = 'confirmed' THEN 1 END) as confirmed,
        COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending,
        COUNT(CASE WHEN status = 'failed' THEN 1 END) as failed
      FROM blockchain_transactions
      WHERE created_at >= NOW() - INTERVAL '${period} days'
      GROUP BY DATE(created_at)
      ORDER BY date DESC
    `);

    const txTypes = await pool.query(`
      SELECT 
        transaction_type,
        COUNT(*) as count,
        ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
      FROM blockchain_transactions
      WHERE created_at >= NOW() - INTERVAL '${period} days'
      GROUP BY transaction_type
    `);

    const contractEvents = await pool.query(`
      SELECT 
        contract_address,
        event_name,
        COUNT(*) as occurrences,
        MAX(created_at) as last_occurrence
      FROM smart_contract_events
      WHERE created_at >= NOW() - INTERVAL '${period} days'
      GROUP BY contract_address, event_name
      ORDER BY occurrences DESC
      LIMIT 10
    `);

    res.json({
      success: true,
      data: {
        transaction_volume: txVolume.rows,
        transaction_types: txTypes.rows,
        contract_events: contractEvents.rows
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Financial reports
router.get('/financial', async (req, res) => {
  try {
    const { period = '30' } = req.query;

    const revenueByDay = await pool.query(`
      SELECT 
        DATE(payment_date) as date,
        SUM(amount) as revenue,
        COUNT(*) as transactions
      FROM payments
      WHERE status = 'completed'
        AND payment_date >= NOW() - INTERVAL '${period} days'
      GROUP BY DATE(payment_date)
      ORDER BY date DESC
    `);

    const outstandingInvoices = await pool.query(`
      SELECT 
        COUNT(*) as count,
        COALESCE(SUM(total_amount - amount_paid), 0) as total_outstanding
      FROM invoices
      WHERE status IN ('sent', 'overdue')
        AND amount_paid < total_amount
    `);

    const cashFlow = await pool.query(`
      SELECT 
        'inflow' as type,
        SUM(amount) as amount
      FROM payments
      WHERE status = 'completed'
        AND payment_date >= NOW() - INTERVAL '${period} days'
      
      UNION ALL
      
      SELECT 
        'outflow' as type,
        COALESCE(SUM(total_amount), 0) as amount
      FROM purchase_orders
      WHERE status IN ('confirmed', 'received')
        AND order_date >= NOW() - INTERVAL '${period} days'
    `);

    res.json({
      success: true,
      data: {
        revenue_by_day: revenueByDay.rows,
        outstanding_invoices: outstandingInvoices.rows[0],
        cash_flow: cashFlow.rows
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
