import React, { useState, useEffect } from 'react';
import { BrowserRouter as Router, Routes, Route, Link, useLocation } from 'react-router-dom';
import axios from 'axios';
import Dashboard from './pages/Dashboard';
import Inventory from './pages/Inventory';
import Orders from './pages/Orders';
import Suppliers from './pages/Suppliers';
import Finance from './pages/Finance';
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
      <div className="erp-app">
        <Sidebar sidebarOpen={sidebarOpen} setSidebarOpen={setSidebarOpen} />
        
        <div className="erp-main-content">
          <Header setSidebarOpen={setSidebarOpen} />
          
          <div className="erp-content">
            <Routes>
              <Route path="/" element={<Dashboard stats={stats} />} />
              <Route path="/inventory" element={<Inventory />} />
              <Route path="/orders" element={<Orders />} />
              <Route path="/suppliers" element={<Suppliers />} />
              <Route path="/finance" element={<Finance />} />
            </Routes>
          </div>
        </div>
      </div>
    </Router>
  );
}

function Sidebar({ sidebarOpen, setSidebarOpen }) {
  const location = useLocation();

  const menuItems = [
    { path: '/', icon: '📊', label: 'Dashboard' },
    { path: '/inventory', icon: '📦', label: 'Inventory' },
    { path: '/orders', icon: '🛒', label: 'Orders' },
    { path: '/suppliers', icon: '🏭', label: 'Suppliers' },
    { path: '/finance', icon: '💵', label: 'Finance' },
  ];

  return (
    <div className={`erp-sidebar ${sidebarOpen ? 'open' : 'closed'}`}>
      <div className="erp-sidebar-header">
        <h2>🎁 GiftyERP</h2>
      </div>

      <nav className="erp-sidebar-nav">
        {menuItems.map(item => (
          <Link
            key={item.path}
            to={item.path}
            className={`erp-nav-item ${location.pathname === item.path ? 'active' : ''}`}
          >
            <span className="erp-nav-icon">{item.icon}</span>
            {sidebarOpen && <span className="erp-nav-label">{item.label}</span>}
          </Link>
        ))}
      </nav>
    </div>
  );
}

function Header({ setSidebarOpen }) {
  return (
    <header className="erp-header">
      <button 
        className="erp-toggle-sidebar"
        onClick={() => setSidebarOpen(prev => !prev)}
      >
        ☰
      </button>
      <div className="erp-header-right">
        <div className="erp-header-user">
          <div className="erp-user-avatar">A</div>
          <span className="erp-user-name">Admin</span>
        </div>
      </div>
    </header>
  );
}

export default App;
