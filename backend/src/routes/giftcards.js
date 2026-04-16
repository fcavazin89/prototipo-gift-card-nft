const express = require('express');
const router = express.Router();
const { pool, wallet, provider } = require('../../server');
const { ethers } = require('ethers');
const { body, validationResult } = require('express-validator');

// Get all gift cards
router.get('/', async (req, res) => {
  try {
    const { page = 1, limit = 20, status, customer_id } = req.query;
    const offset = (page - 1) * limit;

    let query = `
      SELECT gc.*, c.email, c.first_name, c.last_name
      FROM gift_cards gc
      LEFT JOIN customers c ON gc.customer_id = c.id
      WHERE 1=1
    `;
    const params = [];
    let paramCount = 0;

    if (status) {
      paramCount++;
      query += ` AND gc.status = $${paramCount}`;
      params.push(status);
    }

    if (customer_id) {
      paramCount++;
      query += ` AND gc.customer_id = $${paramCount}`;
      params.push(customer_id);
    }

    query += ` ORDER BY gc.created_at DESC LIMIT $${paramCount + 1} OFFSET $${paramCount + 2}`;
    params.push(parseInt(limit), offset);

    const result = await pool.query(query, params);
    
    const countResult = await pool.query(
      'SELECT COUNT(*) FROM gift_cards WHERE 1=1' + 
      (status ? ` AND status = '${status}'` : '') +
      (customer_id ? ` AND customer_id = '${customer_id}'` : '')
    );
    const total = parseInt(countResult.rows[0].count);

    res.json({
      success: true,
      data: result.rows,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        pages: Math.ceil(total / limit)
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Create gift card (with blockchain)
router.post('/', [
  body('customer_id').optional().isUUID(),
  body('initial_balance').isFloat({ min: 1 }),
  body('currency').optional().isString(),
  body('expiry_date').optional().isISO8601()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { customer_id, initial_balance, currency = 'USD', expiry_date, metadata = {} } = req.body;

    // Generate card number
    const card_number = 'GC' + Date.now().toString().slice(-10) + Math.random().toString(36).substr(2, 5).toUpperCase();

    // Start database transaction
    const client = await pool.connect();
    
    try {
      await client.query('BEGIN');

      // Insert gift card
      const gcResult = await client.query(
        `INSERT INTO gift_cards 
         (card_number, customer_id, initial_balance, current_balance, currency, expiry_date, metadata)
         VALUES ($1, $2, $3, $4, $5, $6, $7)
         RETURNING *`,
        [card_number, customer_id || null, initial_balance, initial_balance, currency, expiry_date || null, metadata]
      );

      // Record transaction
      await client.query(
        `INSERT INTO gift_card_transactions 
         (gift_card_id, type, amount, balance_after, description)
         VALUES ($1, 'issue', $2, $3, 'Gift card issued')`,
        [gcResult.rows[0].id, initial_balance, initial_balance]
      );

      await client.query('COMMIT');

      // TODO: Mint NFT on blockchain if you have a gift card NFT contract
      // const nftContract = new ethers.Contract(NFT_CONTRACT_ADDRESS, NFT_ABI, wallet);
      // const tx = await nftContract.mintGiftCard(card_number, initial_balance, metadata.uri || '');
      // await tx.wait();

      res.status(201).json({ 
        success: true, 
        data: {
          ...gcResult.rows[0],
          blockchain_pending: true
        }
      });
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Redeem gift card
router.post('/:id/redeem', [
  body('amount').isFloat({ min: 0.01 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { id } = req.params;
    const { amount } = req.body;

    const client = await pool.connect();
    
    try {
      await client.query('BEGIN');

      // Get gift card
      const gcResult = await client.query(
        'SELECT * FROM gift_cards WHERE id = $1 FOR UPDATE',
        [id]
      );

      if (gcResult.rows.length === 0) {
        await client.query('ROLLBACK');
        return res.status(404).json({ error: 'Gift card not found' });
      }

      const giftCard = gcResult.rows[0];

      if (giftCard.status !== 'active') {
        await client.query('ROLLBACK');
        return res.status(400).json({ error: `Gift card is ${giftCard.status}` });
      }

      if (giftCard.current_balance < amount) {
        await client.query('ROLLBACK');
        return res.status(400).json({ 
          error: 'Insufficient balance',
          available: giftCard.current_balance,
          requested: amount
        });
      }

      const newBalance = giftCard.current_balance - amount;
      const newStatus = newBalance === 0 ? 'redeemed' : 'active';

      // Update gift card
      await client.query(
        `UPDATE gift_cards 
         SET current_balance = $1, status = $2, updated_at = CURRENT_TIMESTAMP
         WHERE id = $3`,
        [newBalance, newStatus, id]
      );

      // Record transaction
      await client.query(
        `INSERT INTO gift_card_transactions 
         (gift_card_id, type, amount, balance_after, description)
         VALUES ($1, 'redeem', $2, $3, 'Gift card redeemed')`,
        [id, amount, newBalance]
      );

      await client.query('COMMIT');

      res.json({ 
        success: true, 
        data: {
          gift_card_id: id,
          redeemed_amount: amount,
          remaining_balance: newBalance,
          status: newStatus
        }
      });
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get gift card transactions
router.get('/:id/transactions', async (req, res) => {
  try {
    const { id } = req.params;

    const result = await pool.query(
      `SELECT * FROM gift_card_transactions 
       WHERE gift_card_id = $1 
       ORDER BY created_at DESC`,
      [id]
    );

    res.json({ success: true, data: result.rows });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Top up gift card
router.post('/:id/topup', [
  body('amount').isFloat({ min: 1 })
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { id } = req.params;
    const { amount } = req.body;

    const client = await pool.connect();
    
    try {
      await client.query('BEGIN');

      const gcResult = await client.query(
        'SELECT * FROM gift_cards WHERE id = $1 FOR UPDATE',
        [id]
      );

      if (gcResult.rows.length === 0) {
        await client.query('ROLLBACK');
        return res.status(404).json({ error: 'Gift card not found' });
      }

      const giftCard = gcResult.rows[0];
      const newBalance = giftCard.current_balance + amount;

      await client.query(
        `UPDATE gift_cards 
         SET current_balance = $1, updated_at = CURRENT_TIMESTAMP
         WHERE id = $2`,
        [newBalance, id]
      );

      await client.query(
        `INSERT INTO gift_card_transactions 
         (gift_card_id, type, amount, balance_after, description)
         VALUES ($1, 'topup', $2, $3, 'Gift card top-up')`,
        [id, amount, newBalance]
      );

      await client.query('COMMIT');

      res.json({ 
        success: true, 
        data: {
          gift_card_id: id,
          topup_amount: amount,
          new_balance: newBalance
        }
      });
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get gift card statistics
router.get('/stats/summary', async (req, res) => {
  try {
    const stats = await pool.query(`
      SELECT 
        COUNT(*) as total_cards,
        COUNT(CASE WHEN status = 'active' THEN 1 END) as active_cards,
        COUNT(CASE WHEN status = 'redeemed' THEN 1 END) as redeemed_cards,
        COUNT(CASE WHEN status = 'expired' THEN 1 END) as expired_cards,
        SUM(initial_balance) as total_issued,
        SUM(current_balance) as total_remaining,
        SUM(initial_balance) - SUM(current_balance) as total_redeemed,
        AVG(initial_balance) as avg_card_value
      FROM gift_cards
    `);

    res.json({ success: true, data: stats.rows[0] });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
