import React, { useState, useEffect } from 'react';
import { useParams } from 'react-router-dom';
import axios from 'axios';

const API_URL = process.env.REACT_APP_API_URL || 'http://localhost:3001';

const CustomerDetail = () => {
  const { id } = useParams();
  const [customer, setCustomer] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchCustomer();
  }, [id]);

  const fetchCustomer = async () => {
    try {
      const response = await axios.get(`${API_URL}/api/crm/customers/${id}`);
      setCustomer(response.data.data);
    } catch (error) {
      console.error('Error fetching customer:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <div className="loading">Loading customer details...</div>;
  if (!customer) return <div className="error">Customer not found</div>;

  return (
    <div className="customer-detail">
      <div className="detail-header">
        <h1>{customer.full_name}</h1>
        <span className={`badge badge-${customer.status === 'active' ? 'success' : 'warning'}`}>
          {customer.status}
        </span>
      </div>

      <div className="detail-grid">
        <div className="detail-card">
          <h3>Contact Information</h3>
          <div className="detail-row">
            <label>Email:</label>
            <value>{customer.email}</value>
          </div>
          <div className="detail-row">
            <label>Wallet:</label>
            <value className="wallet-address">{customer.wallet_address}</value>
          </div>
        </div>

        <div className="detail-stats">
          <div className="stat-box">
            <div className="stat-box-value">{customer.total_purchases || 0}</div>
            <div className="stat-box-label">Purchases</div>
          </div>
          <div className="stat-box">
            <div className="stat-box-value">${(customer.total_spent || 0).toFixed(2)}</div>
            <div className="stat-box-label">Total Spent</div>
          </div>
          <div className="stat-box">
            <div className="stat-box-value">{customer.loyalty_points || 0}</div>
            <div className="stat-box-label">Loyalty Points</div>
          </div>
          <div className="stat-box">
            <div className="stat-box-value">${(customer.total_gift_card_balance || 0).toFixed(2)}</div>
            <div className="stat-box-label">Gift Card Balance</div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default CustomerDetail;
