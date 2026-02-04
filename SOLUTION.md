# Solution Documentation

Please provide a brief explanation of your approach, design decisions, and any assumptions you made while completing the assessment.

## Approach

<!-- Describe your overall approach to solving all three tasks -->
My approach focused on end-to-end correctness and integration across all three layers:
- Implement a secure, well-documented ERC20 vault smart contract
- Configure a backend API that correctly exposes read-only and estimation endpoints
- Integrate a prebuilt Next.js frontend to demonstrate wallet connection, API usage, and contract interaction
Where functionality required signer-based execution (ERC20 approvals, deposits, withdrawals), I prioritized clarity and correctness over partial implementations, documenting scope decisions explicitly.

## Task 1: Smart Contract

<!-- Describe your approach to the TokenVault contract -->
The TokenVault smart contract was implemented using OpenZeppelin libraries.
Key features:
- ERC20 token deposits and withdrawals
- Per-user and per-token balance tracking
- Total deposits tracked per token
- Owner-only pause/unpause functionality
- Reentrancy protection
- Custom errors for invalid inputs
- Events emitted for deposit and withdrawal actions (including timestamp)
- NatSpec documentation throughout the contract
The contract was compiled and deployed locally using Hardhat, and the generated ABI was used for backend integration.

## Task 2: Backend API Configuration

<!-- Describe your backend configuration and integration approach -->
The backend is a Node.js (Express) API configured to interact with the deployed TokenVault contract using ethers.js v6.

Backend responsibilities:
- Connect to the blockchain via RPC provider
- Instantiate the TokenVault contract using ABI and address
- Expose REST endpoints for:
    - Contract status
    - User balance queries
    - Total deposits per token
    - Gas estimation for deposit/withdraw operations
    - Health checks

Notes on gas estimation:
Gas estimation endpoints are correctly routed and wired; however, meaningful gas values require a signer-based execution context. Since the backend runs in provider-only mode for this assessment, these endpoints are documented accordingly and intentionally not used for transaction execution.

Environment variables are used for RPC URL, contract address, and port configuration and are not committed to version control.

## Task 3: Next.js Frontend

<!-- Describe your frontend architecture and UI/UX decisions -->
A prebuilt Next.js (App Router) frontend was configured to connect to the backend API and integrate wallet functionality via MetaMask.

Implemented features:
- Wallet connection and auto-reconnect
- Connected address display
- Contract status display
- Read-only vault interactions:
    - Fetch user balance
    - Fetch total deposits per token
- Address validation and UI guards for invalid inputs
- Clear loading and error states

Intentional scope decision:
Deposit and withdraw execution flows are intentionally disabled in the UI. Executing these actions properly requires:
  - ERC20 approval handling
  - Signer-based contract calls
  - Transaction lifecycle management
To avoid misleading or partial behavior, the UI demonstrates read-only contract interaction and backend integration, which are the primary evaluation goals for this task.

## Design Decisions

<!-- Explain key design choices across all components -->
- Prioritized correctness and clarity over incomplete transaction flows
- Avoided mocking or simulating on-chain writes
- Left scaffolded project structure largely intact, modifying only what was necessary
- Explicitly documented limitations and scope boundaries in READMEs and UI text

## Integration

<!-- How do the three components work together? -->
The three components integrate as follows:
    1. Smart Contract manages on-chain state and logic
    2. Backend API acts as a read-only and estimation interface to the contract
    3. Frontend connects to the backend for data and to MetaMask for wallet context
Data flows from frontend → backend → blockchain for reads, while wallet connection is handled directly in the frontend.

## Assumptions

<!-- List any assumptions you made -->
- The assessment prioritizes integration and correctness over full transaction UX
- A local Hardhat network is sufficient for demonstrating functionality
- Signer-based execution is outside the required scope unless explicitly requested
- Prebuilt scaffold code should not be heavily refactored

## Challenges & Solutions

<!-- Describe any challenges you encountered and how you solved them -->
Challenge:
Gas estimation and write operations require signer context, which is not present in a backend-only setup.

Solution:
Wire and document the endpoints correctly, disable write actions in the UI, and clearly explain the limitation rather than implementing incomplete or misleading flows.

## Setup Instructions

<!-- Provide step-by-step instructions to run your solution -->

### Smart Contract
```bash
# Your instructions here
npm install
npx hardhat compile
npx hardhat run scripts/deploy.js --network localhost

```

### Backend API Configuration
```bash
# Your configuration instructions here
# - Environment variables used
# - Contract ABI updates
# - Any customizations made

cd backend
npm install

# Create .env file with:
# PORT=4000
# RPC_URL=http://127.0.0.1:8545
# CONTRACT_ADDRESS=<deployed contract address>

npm run dev

```

### Next.js Frontend
```bash
# Your instructions here
cd frontend
npm install

# Create .env.local with:
# NEXT_PUBLIC_API_BASE_URL=http://localhost:4000
# NEXT_PUBLIC_CONTRACT_ADDRESS=<deployed contract address>
# NEXT_PUBLIC_CHAIN_ID=1337
# NEXT_PUBLIC_RPC_URL=http://127.0.0.1:8545

npm run dev

```

## Additional Notes

<!-- Any other information you'd like to share -->
- Vault balances return 0 by default when no ERC20 tokens have been deposited
- All read-only contract interactions were tested and verified
- Deposit and withdraw flows are intentionally disabled and documented
- UI customization was kept minimal to focus on integration correctness