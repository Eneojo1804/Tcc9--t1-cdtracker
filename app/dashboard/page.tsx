"use client";
import { useState, useEffect } from "react";

declare global {
  interface Window {
    ethereum?: {
      request: (args: { method: string; params?: unknown[] }) => Promise<string[]>;
    };
  }
}

export default function Dashboard() {
  const [account, setAccount] = useState<string>("");
  const [isSupported, setIsSupported] = useState<boolean>(true);

  useEffect(() => {
    if (typeof window.ethereum === "undefined") {
      setIsSupported(false);
    }
  }, []);

  const connectWallet = async () => {
    if (!window.ethereum) return;
    try {
      const accounts = await window.ethereum.request({
        method: "eth_requestAccounts",
      });
      if (accounts.length > 0) {
        setAccount(accounts[0]);
      }
    } catch (error) {
      console.error("User rejected connection", error);
    }
  };

  return (
    <div style={{ padding: "20px", fontFamily: "sans-serif" }}>
      <h1>My Web3 Dashboard</h1>
      <p>Welcome to your custom dashboard frontend!</p>

      <div
        style={{
          border: "1px solid #ccc",
          padding: "15px",
          borderRadius: "8px",
          maxWidth: "300px",
        }}
      >
        <h2>Wallet Status</h2>
        {!isSupported ? (
          <p style={{ color: "red" }}>
            Please install MetaMask or open this in a wallet browser.
          </p>
        ) : account ? (
          <p style={{ color: "green" }}>Connected: {account}</p>
        ) : (
          <button
            onClick={connectWallet}
            style={{
              padding: "10px 20px",
              backgroundColor: "#0070f3",
              color: "white",
              border: "none",
              borderRadius: "5px",
              cursor: "pointer",
              fontSize: "16px",
            }}
          >
            Connect Wallet
          </button>
        )}
      </div>
    </div>
  );
}
