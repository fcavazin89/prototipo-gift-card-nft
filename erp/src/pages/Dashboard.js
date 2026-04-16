import React from 'react';
import { BarChart, Bar, PieChart, Pie, Cell, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from 'recharts';

const Dashboard = ({ stats }) => {
  const inventoryData = [
    { name: 'Gift Cards', value: 1000 },
    { name: 'Premium', value: 500 },
    { name: 'Elite', value: 200 },
  ];

  const orderStatusData = [
    { name: 'Pending', value: 25 },
    { name: 'Confirmed', value: 35 },
    { name: 'Shipped', value: 20 },
    { name: 'Delivered', value: 15 },
  ];

  const COLORS = ['#667eea', '#764ba2', '#f093fb', '#4ade80'];

  const statCards = [
    {
      title: 'Total Products',
      value: stats?.inventory?.total_products || 0,
      icon: '📦',
      color: '#667eea'
    },
    {
      title: 'Total Stock',
      value: stats?.inventory?.total_stock || 0,
      icon: '📊',
      color: '#764ba2'
    },
    {
      title: 'Low Stock Items',
      value: stats?.inventory?.low_stock || 0,
      icon: '⚠️',
      color: '#ff6b6b'
    },
    {
      title: 'Inventory Value',
      value: 'Calculating...',
      icon: '💰',
      color: '#4ade80'
    },
  ];

  return (
    <div className="erp-dashboard">
      <div className="dashboard-header">
        <h1>ERP Dashboard</h1>
        <div className="dashboard-date">
          {new Date().toLocaleDateString('en-US', { 
            weekday: 'long', 
            year: 'numeric', 
            month: 'long', 
            day: 'numeric' 
          })}
        </div>
      </div>

      <div className="stat-cards">
        {statCards.map((card, index) => (
          <div key={index} className="stat-card">
            <div className="stat-card-header">
              <div className="stat-icon" style={{ background: card.color }}>
                {card.icon}
              </div>
            </div>
            <div className="stat-value">{card.value}</div>
            <div className="stat-label">{card.title}</div>
          </div>
        ))}
      </div>

      <div className="dashboard-grid">
        <div className="dashboard-chart-card">
          <h3>Inventory Distribution</h3>
          <ResponsiveContainer width="100%" height={300}>
            <PieChart>
              <Pie
                data={inventoryData}
                cx="50%"
                cy="50%"
                labelLine={false}
                label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`}
                outerRadius={80}
                fill="#8884d8"
                dataKey="value"
              >
                {inventoryData.map((entry, index) => (
                  <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                ))}
              </Pie>
              <Tooltip />
            </PieChart>
          </ResponsiveContainer>
        </div>

        <div className="dashboard-chart-card">
          <h3>Orders by Status</h3>
          <ResponsiveContainer width="100%" height={300}>
            <BarChart data={orderStatusData}>
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis dataKey="name" />
              <YAxis />
              <Tooltip />
              <Legend />
              <Bar dataKey="value" fill="#667eea" />
            </BarChart>
          </ResponsiveContainer>
        </div>

        <div className="dashboard-chart-card wide">
          <h3>Recent Purchase Orders</h3>
          <table className="simple-table">
            <thead>
              <tr>
                <th>PO Number</th>
                <th>Supplier</th>
                <th>Amount</th>
                <th>Status</th>
                <th>Date</th>
              </tr>
            </thead>
            <tbody>
              <tr>
                <td>PO-2024-001</td>
                <td>Gift Card Suppliers Ltd</td>
                <td>$5,000.00</td>
                <td><span className="badge badge-success">Received</span></td>
                <td>2024-01-15</td>
              </tr>
              <tr>
                <td>PO-2024-002</td>
                <td>Premium Cards Inc</td>
                <td>$3,500.00</td>
                <td><span className="badge badge-warning">Confirmed</span></td>
                <td>2024-01-18</td>
              </tr>
              <tr>
                <td>PO-2024-003</td>
                <td>Elite Solutions</td>
                <td>$7,200.00</td>
                <td><span className="badge badge-info">Sent</span></td>
                <td>2024-01-20</td>
              </tr>
            </tbody>
          </table>
        </div>

        <div className="dashboard-chart-card">
          <h3>Stock Alerts</h3>
          <div className="alert-list">
            <div className="alert-item alert-critical">
              <div className="alert-icon">🔴</div>
              <div className="alert-content">
                <div className="alert-title">Out of Stock</div>
                <div className="alert-detail">GiftyCard Standard $50 - 0 units</div>
              </div>
            </div>
            <div className="alert-item alert-warning">
              <div className="alert-icon">🟡</div>
              <div className="alert-content">
                <div className="alert-title">Low Stock</div>
                <div className="alert-detail">GiftyCard Premium $100 - 15 units (Reorder: 20)</div>
              </div>
            </div>
            <div className="alert-item alert-ok">
              <div className="alert-icon">🟢</div>
              <div className="alert-content">
                <div className="alert-title">Stock OK</div>
                <div className="alert-detail">GiftyCard Elite $250 - 200 units</div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Dashboard;
