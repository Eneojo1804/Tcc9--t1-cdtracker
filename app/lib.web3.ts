import { ethers } from "ethers";

export const connectWallet = async () => {
  if (typeof window === "undefined" || !(window as any).ethereum) {
    alert("MetaMask is not installed. Please install MetaMask to use this feature.");
    throw new Error("MetaMask is not installed");
  }

  const provider = new ethers.BrowserProvider((window as any).ethereum);
  await provider.send("eth_requestAccounts", []);
  return provider;
};
