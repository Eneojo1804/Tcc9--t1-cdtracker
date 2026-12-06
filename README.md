
# CharityChain — Charity Donation Tracker

A transparent, blockchain-powered charity donation tracker built as a capstone project for the **Tech Crush Cohort 9 Bootcamp**. CharityChain enables donors to contribute ETH directly to dedicated charity funds on-chain and verify real-time balances, donation history, and fund transfers.

**Live Demo:** [https://tcc9-t1-cdtracker.vercel.app/](https://tcc9-t1-cdtracker.vercel.app/)

---

## Features
- **Web3 Wallet Integration:** Connect and disconnect Ethereum wallets seamlessly on the Sepolia Testnet.
- **Dedicated Charity Funds:** Track live on-chain balances across five targeted causes:
  - ◎ General Charity Fund
  - 💧 Clean Water Initiative
  - 📚 Rural Education Fund
  - 🏥 Hospital Building Projects
  - 🌱 Reforestation & Climate Action
- **Direct On-Chain Donations:** Send ETH contributions directly to the shared charity smart contract with instant blockchain verification.
- **Privacy Toggle & Live Accounting:** Show or hide total charity wallet balances and individual fund allocations in real time.
- **Donation History & Fund Transfers:** View transparent donation records and track charity fund transfers on-chain.

---

## Tech Stack
- **Frontend:** Next.js (App Router), TypeScript, Tailwind CSS
- **Web3 & Smart Contracts:** Solidity, Ethers.js
- **Database / ORM:** Prisma
- **Blockchain Network:** Ethereum Sepolia Testnet
- **Deployment:** Vercel

---

## Smart Contract Details
- **Network:** Ethereum Sepolia Testnet
- **Contract Address:** `[Insert your deployed 0x... contract address here]`

---

## How to Use (For Reviewers & Users)
1. **Desktop:** Open [CharityChain](https://tcc9-t1-cdtracker.vercel.app/) in a browser with a Web3 wallet extension installed (such as MetaMask).
2. **Mobile:** Open your wallet app's built-in **Browser / Explore** tab and navigate to `https://tcc9-t1-cdtracker.vercel.app/`.
3. Switch your wallet network to **Ethereum Sepolia Testnet** (ensure you have a small amount of Sepolia test ETH).
4. Click **Connect Wallet** in the top navigation bar to load the latest on-chain fund balances.
5. Navigate to **Make a Donation**, select a charity fund, enter an ETH amount, and confirm the transaction in your wallet.
6. Check **History** or **Fund Transfers** to verify recorded on-chain activity.

---

## Local Setup & Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Eneojo1804/Tcc9--t1-cdtracker.git
   cd Tcc9--t1-cdtracker
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Configure environment variables:**
   Create a `.env.local` file in the root directory and configure your contract address and database URL (if applicable):
   ```env
   NEXT_PUBLIC_CONTRACT_ADDRESS=your_sepolia_contract_address
   DATABASE_URL=your_database_url
   ```

4. **Generate Prisma client (if running locally with database):**
   ```bash
   npx prisma generate
   ```

5. **Run the development server:**
   ```bash
   npm run dev
   ```
   Open [http://localhost:3000](http://localhost:3000) in your browser.

---

## License
Built for the **Tech Crush Cohort 9 Bootcamp** Capstone Project.
