import React from 'react';

const Finance = () => {
  return (
    <div className="finance-page">
      <div className="page-header">
        <h1>💵 Financial Management</h1>
        <button className="btn btn-primary">+ Create Invoice</button>
      </div>
      <div className="placeholder-content">
        <p>Invoices, payments, receipts, and financial reports will be displayed here.</p>
      </div>
    </div>
  );
};

export default Finance;
