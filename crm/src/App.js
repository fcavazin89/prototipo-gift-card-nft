import React, { useState, useEffect } from 'react';
import { BrowserRouter as Router, Routes, Route, Link, useLocation } from 'react-router-dom';
import axios from 'axios';
import Dashboard from './pages/Dashboard';
import Customers from './pages/Customers';
import CustomerDetail from './pages/CustomerDetail';
import Interactions from './pages/Interactions';
import Segments from './pages/Segments';
import './styles/App.css';

const API_URL = process.env.REACT_APP_API_URL || 'http://localhost:3001';

function App() {
  const [sidebarOpen, setSidebarOpen] = useState(true);
  const [stats, setStats] = useState(null);

  useEffect(() => {
    fetchDashboardStats();
  }, []);

  const fetchDashboardStats = async () => {
    try {
      const response = await axios.get(`${API_URL}/api/analytics/dashboard`);
      setStats(response.data.data);
    } catch (error) {
      console.error('Error fetching stats:', error);
    }
  };

  return (
    <Router>
      <div className="crm-app">
        <Sidebar sidebarOpen={sidebarOpen} setSidebarOpen={setSidebarOpen} stats={stats} />
        
        <div className="crm-main-content">
          <Header setSidebarOpen={setSidebarOpen} />
          
          <div className="crm-content">
            <Routes>
              <Route path="/" element={<Dashboard stats={stats} />} />
              <Route path="/customers" element={<Customers />} />
              <Route path="/customers/:id" element={<CustomerDetail />} />
              <Route path="/interactions" element={<Interactions />} />
              <Route path="/segments" element={<Segments />} />
            </Routes>
          </div>
        </div>
      </div>
    </Router>
  );
}

// Sidebar Component
function Sidebar({ sidebarOpen, setSidebarOpen, stats }) {
  const location = useLocation();

  const menuItems = [
    { path: '/', icon: '📊', label: 'Dashboard' },
    { path: '/customers', icon: '👥', label: 'Customers' },
    { path: '/interactions', icon: '💬', label: 'Interactions' },
    { path: '/segments', icon: '🎯', label: 'Segments' },
  ];

  return (
    <div className={`crm-sidebar ${sidebarOpen ? 'open' : 'closed'}`}>
      <div className="crm-sidebar-header">
        <h2>🎁 GiftyCRM</h2>
      </div>

      <nav className="crm-sidebar-nav">
        {menuItems.map(item => (
          <Link
            key={item.path}
            to={item.path}
            className={`crm-nav-item ${location.pathname === item.path ? 'active' : ''}`}
          >
            <span className="crm-nav-icon">{item.icon}</span>
            {sidebarOpen && <span className="crm-nav-label">{item.label}</span>}
          </Link>
        ))}
      </nav>

      {sidebarOpen && stats && (
        <div className="crm-sidebar-stats">
          <div className="crm-sidebar-stat">
            <div className="crm-stat-value">{stats?.customers?.total || 0}</div>
            <div className="crm-stat-label">Total Customers</div>
          </div>
          <div className="crm-sidebar-stat">
            <div className="crm-stat-value">{stats?.gift_cards?.total_cards || 0}</div>
            <div className="crm-stat-label">Gift Cards</div>
          </div>
        </div>
      )}
    </div>
  );
}

// Header Component
function Header({ setSidebarOpen }) {
  return (
    <header className="crm-header">
      <button 
        className="crm-toggle-sidebar"
        onClick={() => setSidebarOpen(prev => !prev)}
      >
        ☰
      </button>
      
      <div className="crm-header-right">
        <div className="crm-header-search">
          <input type="text" placeholder="Search customers, orders..." />
        </div>
        <div className="crm-header-notifications">
          <span className="crm-notification-icon">🔔</span>
          <span className="crm-notification-badge">3</span>
        </div>
        <div className="crm-header-user">
          <div className="crm-user-avatar">A</div>
          <span className="crm-user-name">Admin</span>
        </div>
      </div>
    </header>
  );
}

export default App;
