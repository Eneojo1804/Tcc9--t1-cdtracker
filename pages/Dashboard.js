import React from 'react';

export default function Dashboard() {
  return (
    <div style={{ padding: '20px', fontFamily: 'sans-serif' }}>
      <h1>My Web3 Dashboard</h1>
      <p>Welcome to your custom dashboard frontend!</p>
      <div style={{ background: '#f0f0f0', padding: '15px', borderRadius: '8px', marginTop: '10px' }}>
        <h3>Wallet Status</h3>
        <p>Connected: Not connected yet</p>
      </div>
    </div>
  );
}

