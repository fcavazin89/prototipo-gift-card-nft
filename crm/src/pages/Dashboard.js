import React from 'react';
import { LineChart, Line, BarChart, Bar, PieChart, Pie, Cell, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from 'recharts';

const Dashboard = ({ stats }) => {
  const mockChartData = [
    { name: 'Jan', value: 4000 },
    { name: 'Feb', value: 3000 },
    { name: 'Mar', value: 5000 },
    { name: 'Apr', value: 4500 },
    { name: 'May', value: 6000 },
    { name: 'Jun', value: 5500 },
  ];

  const paymentData = [
    { name: 'Crypto', value: 45 },
    { name: 'Gift Card', value: 30 },
    { name: 'Bank Transfer', value: 25 },
  ];

  const COLORS = ['#667eea', '#764ba2', '#f093fb'];

  const statCards = [
    {
      title: 'Total Customers',
      value: stats?.customers?.total || 0,
      change: '+12%',
      icon: '👥',
      color: '#667eea'
    },
    {
      title: 'Total Sales',
      value: `$${(stats?.sales?.total_sales || 0).toFixed(2)}`,
      change: '+8%',
      icon: '💰',
      color: '#764ba2'
    },
    {
      title: 'Gift Cards Issued',
      value: stats?.gift_cards?.total_cards || 0,
      change: '+15%',
      icon: '🎁',
      color: '#f093fb'
    },
    {
      title: 'Total Revenue',
      value: `$${(stats?.revenue?.total_revenue || 0).toFixed(2)}`,
      change: '+18%',
      icon: '📈',
      color: '#4ade80'
    },
  ];

  return (
    <div className="dashboard">
      <div className="dashboard-header">
        <h1>CRM Dashboard</h1>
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
              <div className="stat-change positive">{card.change}</div>
            </div>
            <div className="stat-value">{card.value}</div>
            <div className="stat-label">{card.title}</div>
          </div>
        ))}
      </div>

      <div className="dashboard-grid">
        <div className="dashboard-chart-card wide">
          <h3>Sales Trend</h3>
          <ResponsiveContainer width="100%" height={300}>
            <LineChart data={mockChartData}>
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis dataKey="name" />
              <YAxis />
              <Tooltip />
              <Legend />
              <Line 
                type="monotone" 
                dataKey="value" 
                stroke="#667eea" 
                strokeWidth={2}
                dot={{ fill: '#667eea' }}
              />
            </LineChart>
          </ResponsiveContainer>
        </div>

        <div className="dashboard-chart-card">
          <h3>Payment Methods</h3>
          <ResponsiveContainer width="100%" height={300}>
            <PieChart>
              <Pie
                data={paymentData}
                cx="50%"
                cy="50%"
                labelLine={false}
                label={({ name, percent }) => `${name} ${(percent * 100).toFixed(0)}%`}
                outerRadius={80}
                fill="#8884d8"
                dataKey="value"
              >
                {paymentData.map((entry, index) => (
                  <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                ))}
              </Pie>
              <Tooltip />
            </PieChart>
          </ResponsiveContainer>
        </div>

        <div className="dashboard-chart-card">
          <h3>Recent Activity</h3>
          <div className="activity-list">
            <div className="activity-item">
              <div className="activity-icon">🎁</div>
              <div className="activity-content">
                <div className="activity-title">New Gift Card Issued</div>
                <div className="activity-subtitle">GC1234567890 - $100.00</div>
              </div>
              <div className="activity-time">2m ago</div>
            </div>
            <div className="activity-item">
              <div className="activity-icon">👤</div>
              <div className="activity-content">
                <div className="activity-title">New Customer Registered</div>
                <div className="activity-subtitle">john.doe@example.com</div>
              </div>
              <div className="activity-time">15m ago</div>
            </div>
            <div className="activity-item">
              <div className="activity-icon">💳</div>
              <div className="activity-content">
                <div className="activity-title">Gift Card Redeemed</div>
                <div className="activity-subtitle">GC0987654321 - $50.00</div>
              </div>
              <div className="activity-time">1h ago</div>
            </div>
            <div className="activity-item">
              <div className="activity-icon">📦</div>
              <div className="activity-content">
                <div className="activity-title">Order Completed</div>
                <div className="activity-subtitle">Order #1234 - $250.00</div>
              </div>
              <div className="activity-time">2h ago</div>
            </div>
          </div>
        </div>

        <div className="dashboard-chart-card wide">
          <h3>Top Customers</h3>
          <table className="simple-table">
            <thead>
              <tr>
                <th>Customer</th>
                <th>Email</th>
                <th>Total Spent</th>
                <th>Orders</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              <tr>
                <td>John Doe</td>
                <td>john@example.com</td>
                <td>$1,250.00</td>
                <td>12</td>
                <td><span className="badge badge-success">Active</span></td>
              </tr>
              <tr>
                <td>Jane Smith</td>
                <td>jane@example.com</td>
                <td>$980.00</td>
                <td>8</td>
                <td><span className="badge badge-success">Active</span></td>
              </tr>
              <tr>
                <td>Bob Johnson</td>
                <td>bob@example.com</td>
                <td>$750.00</td>
                <td>6</td>
                <td><span className="badge badge-warning">Inactive</span></td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
};

export default Dashboard;
