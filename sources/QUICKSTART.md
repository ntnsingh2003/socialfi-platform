# Quick Start Guide

## 🚀 Running the SocialFi Platform

### Step 1: Setup Environment Variables

Create `backend/.env`:
```env
PORT=3001
NODE_ENV=development
PINATA_API_KEY=your_key_here
PINATA_SECRET_KEY=your_secret_here
PINATA_JWT=your_jwt_here
PLATFORM_ADDRESS=0x0
```

### Step 2: Install Dependencies

```powershell
# Backend
cd backend
npm install

# Frontend
cd ../frontend
npm install
```

### Step 3: Deploy Smart Contract (Optional)

If you want blockchain integration:

```powershell
cd move

# Install Aptos CLI first: https://aptos.dev/tools/aptos-cli/
aptos init

# Compile
aptos move compile --named-addresses socialfi=default

# Deploy to testnet
aptos move publish --named-addresses socialfi=default --profile default

# Get deployed address and update backend/.env PLATFORM_ADDRESS
# Then initialize:
aptos move run --function-id <DEPLOYED_ADDRESS>::platform::initialize --profile default
```

### Step 4: Start the Application

**Terminal 1 - Backend:**
```powershell
cd backend
npm start
```

**Terminal 2 - Frontend:**
```powershell
cd frontend
npm start
```

### Step 5: Access the Application

- Frontend: http://localhost:3000
- Backend API: http://localhost:3001
- Health Check: http://localhost:3001/health

## 📝 Notes

- **Without Blockchain**: The app works with local storage. Posts are stored in memory.
- **With Blockchain**: After deploying the contract, update `PLATFORM_ADDRESS` in `backend/.env`
- **IPFS**: Pinata credentials are optional - the app will work without IPFS (uses local storage)

## ✅ Verification

1. Backend running? Check: http://localhost:3001/health
2. Frontend running? Open: http://localhost:3000
3. Connect Petra wallet and create a post!

## 🐛 Troubleshooting

**Backend won't start:**
- Check PORT 3001 is available
- Verify dependencies: `npm install` in backend folder

**Frontend won't start:**
- Check PORT 3000 is available  
- Verify dependencies: `npm install` in frontend folder

**Wallet connection issues:**
- Install Petra wallet extension
- Make sure you're on testnet

