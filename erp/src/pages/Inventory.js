import React from 'react';

const Inventory = () => {
  return (
    <div className="inventory-page">
      <div className="page-header">
        <h1>📦 Inventory Management</h1>
        <button className="btn btn-primary">+ Add Product</button>
      </div>
      <div className="placeholder-content">
        <p>Inventory tracking, stock management, and product information will be displayed here.</p>
      </div>
    </div>
  );
};

export default Inventory;
