'use client';

import { useState } from 'react';
import { connectWallet } from '@/lib/web3';

const causes = [
  'Clean Water Initiative',
  'Rural Education Fund',
  'Emergency Medical Relief',
  'Reforestation & Climate Action',
];

export default function Home() {
  const [account, setAccount] = useState<string | null>(null);
  const [selectedCause, setSelectedCause] = useState(causes[0]);
  const [amount, setAmount] = useState('');
  const [isDonating, setIsDonating] = useState(false);
  const [message, setMessage] = useState('');

  async function handleConnect() {
    try {
      const wallet = await connectWallet();
      setAccount(
        typeof wallet === 'string'
          ? wallet
          : (wallet as any)?.address ?? null
      );
    } catch {
      setMessage('Could not connect wallet. Please try again.');
    }
  }

  function handleDonate() {
    if (!account) {
      setMessage('Please connect your wallet first.');
      return;
    }

    if (!amount || Number(amount) <= 0) {
      setMessage('Please enter a valid donation amount.');
      return;
    }

    setIsDonating(true);
    setMessage(
      'Donation form ready. Connect your smart contract to complete an on-chain donation.'
    );
    setIsDonating(false);
  }

  return (
    <main style={styles.page}>
<nav style={styles.nav}>
  <h2 style={styles.logo}>Charity Donation Tracker</h2>
  <button style={styles.walletButton} onClick={handleConnect}>
    {account
      ? `${account.slice(0, 6)}...${account.slice(-4)}`
      : 'Connect Wallet'}
  </button>
</nav>


      <section style={styles.hero}>
        <p style={styles.tag}>TRANSPARENT GIVING</p>
        <h1 style={styles.title}>
          Make a difference.
          <br />
          One donation at a time.
        </h1>
        <p style={styles.description}>
          Support meaningful causes and help create a better world
          through transparent blockchain donations.
        </p>
      </section>

      <section style={styles.stats}>
        <div style={styles.statCard}>
          <h2>4</h2>
          <p>Available Causes</p>
        </div>
        <div style={styles.statCard}>
          <h2>100%</h2>
          <p>Donation Transparency</p>
        </div>
        <div style={styles.statCard}>
          <h2>ETH</h2>
          <p>Blockchain Donations</p>
        </div>
      </section>

      <section style={styles.content}>
        <div style={styles.formCard}>
          <h2>Make a Donation</h2>
          <p style={styles.muted}>
            Choose a cause you would like to support.
          </p>

          <label style={styles.label}>Select Cause</label>
          <select
            value={selectedCause}
            onChange={(e) => setSelectedCause(e.target.value)}
            style={styles.input}
          >
            {causes.map((cause) => (
              <option key={cause} value={cause}>
                {cause}
              </option>
            ))}
          </select>

          <label style={styles.label}>Donation Amount (ETH)</label>
          <input
            type="number"
            min="0"
            step="0.01"
            placeholder="Enter amount"
            value={amount}
            onChange={(e) => setAmount(e.target.value)}
            style={styles.input}
          />

          <button
            onClick={handleDonate}
            disabled={isDonating}
            style={styles.donateButton}
          >
            {isDonating ? 'Processing...' : 'Donate Now'}
          </button>

          {message && <p style={styles.message}>{message}</p>}
        </div>

        <div style={styles.infoCard}>
          <h2>Why Donate With Us?</h2>

          <div style={styles.infoItem}>
            <span style={styles.icon}>✓</span>
            <div>
              <h3>Transparent Donations</h3>
              <p>Track donations using blockchain records.</p>
            </div>
          </div>

          <div style={styles.infoItem}>
            <span style={styles.icon}>✓</span>
            <div>
              <h3>Support Real Causes</h3>
              <p>Help communities through meaningful projects.</p>
            </div>
          </div>

          <div style={styles.infoItem}>
            <span style={styles.icon}>✓</span>
            <div>
              <h3>Secure Transactions</h3>
              <p>Connect your wallet to participate.</p>
            </div>
          </div>
        </div>
      </section>

      <footer style={styles.footer}>
        CharityChain © 2026 — Giving with transparency.
      </footer>
    </main>
  );
}

const styles: Record<string, React.CSSProperties> = {
  page: {
    minHeight: '100vh',
    background: '#f5f8f6',
    color: '#173b2d',
    fontFamily: 'Arial, sans-serif',
    padding: '20px',
  },
  nav: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
    maxWidth: '1100px',
    margin: '0 auto',
    gap: '12px',
  },
  logo: {
    color: '#176b45',
    fontSize: '23px',
  },
  walletButton: {
    background: '#176b45',
    color: 'white',
    border: 'none',
    borderRadius: '10px',
    padding: '12px 18px',
    fontWeight: 'bold',
  },
  hero: {
    textAlign: 'center',
    padding: '55px 10px 35px',
  },
  tag: {
    color: '#208653',
    fontWeight: 'bold',
    letterSpacing: '3px',
    fontSize: '12px',
  },
  title: {
    fontSize: 'clamp(32px, 7vw, 55px)',
    lineHeight: 1.15,
    margin: '20px 0',
  },
  description: {
    maxWidth: '550px',
    margin: '0 auto',
    color: '#65766c',
    lineHeight: 1.7,
  },
  stats: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(140px, 1fr))',
    gap: '15px',
    maxWidth: '900px',
    margin: '0 auto 35px',
  },
  statCard: {
    background: 'white',
    borderRadius: '15px',
    padding: '20px',
    textAlign: 'center',
    boxShadow: '0 4px 15px #00000008',
  },
  content: {
    display: 'grid',
    gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
    gap: '20px',
    maxWidth: '900px',
    margin: '0 auto',
  },
  formCard: {
    background: 'white',
    borderRadius: '18px',
    padding: '25px',
    boxShadow: '0 4px 20px #00000008',
  },
  muted: {
    color: '#718078',
    lineHeight: 1.5,
  },
  label: {
    display: 'block',
    marginTop: '20px',
    marginBottom: '8px',
    fontWeight: 'bold',
    fontSize: '14px',
  },
  input: {
    width: '100%',
    boxSizing: 'border-box',
    padding: '14px',
    border: '1px solid #dce5df',
    borderRadius: '10px',
    background: '#fbfdfb',
    fontSize: '15px',
  },
  donateButton: {
    width: '100%',
    padding: '15px',
    marginTop: '22px',
    background: '#176b45',
    color: 'white',
    border: 'none',
    borderRadius: '10px',
    fontWeight: 'bold',
    fontSize: '16px',
  },
  message: {
    color: '#176b45',
    fontSize: '14px',
    lineHeight: 1.5,
  },
  infoCard: {
    background: '#e8f3ec',
    borderRadius: '18px',
    padding: '25px',
  },
  infoItem: {
    display: 'flex',
    gap: '12px',
    alignItems: 'flex-start',
    marginTop: '25px',
  },
  icon: {
    background: '#176b45',
    color: 'white',
    borderRadius: '50%',
    padding: '5px 9px',
    fontWeight: 'bold',
  },
  footer: {
    textAlign: 'center',
    padding: '40px 10px 20px',
    color: '#718078',
    fontSize: '13px',
  },
};
