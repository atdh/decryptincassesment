# TokenVault Backend API

Prebuilt Node.js backend API for interacting with the TokenVault smart contract.

## Setup Instructions
> Note: The provided backend did not include a `.env.example` file.  
> Environment variables are configured manually using a `.env` file.
### Prerequisites

- Node.js (v18+ recommended)
- npm or yarn
- Deployed TokenVault contract address

### Installation

1. Install dependencies:
```bash
npm install
```

2. Configure the backend:

   Create a `.env` file in the `backend/` directory with the following values:
   ```env
   PORT=4000
   RPC_URL=http://127.0.0.1:8545
   CONTRACT_ADDRESS=0x... # Your deployed TokenVault contract address
   ```

  Update contract ABI in `src/config/blockchain.js`:
   - After compiling your contract, copy the ABI from `artifacts/contracts/TokenVault.sol/TokenVault.json`
   - Replace the `CONTRACT_ABI` array in `src/config/blockchain.js`

3. Run the backend:
```bash
# Development mode
npm run dev

# Or start directly
npm start
```

The API will be available at `http://localhost:4000`

## API Endpoints

### Health Check
- `GET /api/health` - Check if API is running

### Vault Operations
- `GET /api/vault/balance/:userAddress/:tokenAddress` - Get user's token balance in vault
- `GET /api/vault/total/:tokenAddress` - Get total deposits for a token
- `GET /api/vault/status` - Get contract status (paused/unpaused)
- `POST /api/vault/estimate-deposit` - Estimate gas for deposit transaction
- `POST /api/vault/estimate-withdraw` - Estimate gas for withdraw transaction

### Example Requests

```bash
# Get balance
curl http://localhost:4000/api/vault/balance/0x123.../0x456...

# Get total deposits
curl http://localhost:4000/api/vault/total/0x456...

# Get status
curl http://localhost:4000/api/vault/status

# Estimate deposit gas
curl -X POST http://localhost:4000/api/vault/estimate-deposit \
  -H "Content-Type: application/json" \
  -d '{"tokenAddress": "0x456...", "amount": "1.0"}'
```

## Configuration Tasks

### 1. Contract Address
Update `CONTRACT_ADDRESS` in `.env` with your deployed contract address.

### 2. RPC URL
Update `RPC_URL` in `.env` to point to your blockchain network:
- Local: `http://localhost:8545`
- Sepolia: `https://sepolia.infura.io/v3/YOUR_API_KEY`
- Mainnet: `https://mainnet.infura.io/v3/YOUR_API_KEY`

### 3. Contract ABI
After compiling your contract, update `src/config/blockchain.js`:
- Copy the ABI from your compiled contract JSON file
- Replace the `CONTRACT_ABI` array

## Project Structure

```
backend/
├── src/
│   ├── config/
│   │   └── blockchain.js    # Blockchain provider and contract configuration
│   ├── controllers/
│   │   └── vaultController.js # Request handlers
│   ├── routes/
│   │   ├── vault.js         # Vault API routes
│   │   └── health.js        # Health check route
│   ├── services/
│   │   └── vaultService.js  # Business logic for vault operations
│   └── index.js             # Application entry point
├── package.json
├── .env
└── README.md
```

## Troubleshooting

### Contract Not Initialized
- Ensure `CONTRACT_ADDRESS` is set in `.env`
- Verify the contract address is valid (42 characters starting with 0x)
- Check that the contract is deployed to the network specified in `RPC_URL`

### RPC Connection Issues
- Verify `RPC_URL` is correct and accessible
- Check network connectivity
- For local development, ensure Hardhat node is running

### ABI Mismatch
- Ensure the ABI in `src/config/blockchain.js` matches your deployed contract
- Re-compile your contract and copy the latest ABI

## Notes

- This is a prebuilt backend - focus on configuration and integration
- The backend uses JavaScript (Node.js)
- All endpoints return JSON responses with `success` and `data`/`error` fields
- The backend requires the TokenVault contract to be deployed before it can function

## Task 2 – Configuration & Testing Summary

### Environment Configuration
- Created a `.env` file manually (no `.env.example` was provided in the base project)
- Configured the following environment variables:
  - `PORT`
  - `RPC_URL` (local Hardhat network)
  - `CONTRACT_ADDRESS` (TokenVault deployed locally)

### Contract Integration
- Compiled the TokenVault smart contract
- Copied the generated ABI (`abi` array only) from:
  `artifacts/contracts/TokenVault.sol/TokenVault.json`
- Updated the ABI in `src/config/blockchain.js`
- Verified backend connectivity to the deployed contract using ethers.js

### API Endpoint Testing
All backend endpoints were tested against a local Hardhat node:

- `GET /api/health` – confirmed API is running
- `GET /api/vault/status` – confirmed contract paused state is read correctly
- `GET /api/vault/balance/:user/:token` – validated input and error handling
- `GET /api/vault/total/:token` – validated input and error handling
- `POST /api/vault/estimate-deposit` – validated request handling and errors
- `POST /api/vault/estimate-withdraw` – validated request handling and errors

Invalid inputs were intentionally tested to verify validation and error handling behavior.

Note: Gas estimation endpoints are wired but require signer-based execution context to return meaningful values. Validation and routing have been verified.
Some configuration-related logic is inherited from the provided scaffold and was not modified as part of this assessment.