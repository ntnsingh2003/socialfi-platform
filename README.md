# SocialFi Platform

A decentralized social media platform built on Aptos blockchain with token rewards, IPFS storage, and Web3 integration.

## 🚀 Features

- **Decentralized Posts**: Create posts stored on blockchain with IPFS metadata
- **Token Rewards**: Earn tokens for creating content, liking, sharing, and commenting
- **Web3 Integration**: Connect with Petra wallet for Aptos
- **Media Support**: Upload images and videos via IPFS
- **User Profiles**: Reputation system with levels and follower counts
- **Tipping**: Tip creators directly with tokens
- **Real-time Feed**: Live updates of posts and engagement

## 📋 Prerequisites

1. **Node.js** (v16 or higher)
2. **Aptos CLI** - [Install here](https://aptos.dev/tools/aptos-cli/)
3. **Petra Wallet** browser extension - [Get it here](https://petra.app/)
4. **Pinata Account** (for IPFS) - [Sign up here](https://www.pinata.cloud/)

## 🛠️ Setup

### 1. Clone and Install

```bash
# Install backend dependencies
cd backend
npm install

# Install frontend dependencies
cd ../frontend
npm install
```

### 2. Backend Configuration

Create a `.env` file in the `backend` directory:

```env
PORT=3001
NODE_ENV=development

# Pinata IPFS Configuration (get from pinata.cloud)
PINATA_API_KEY=your_pinata_api_key
PINATA_SECRET_KEY=your_pinata_secret_key
PINATA_JWT=your_pinata_jwt

# Aptos Platform Address (after deployment)
PLATFORM_ADDRESS=0x0
```

### 3. Deploy Smart Contract

```bash
cd move

# Initialize Aptos profile (if not done)
aptos init

# Compile the contract
aptos move compile --named-addresses socialfi=default

# Deploy to testnet
aptos move publish --named-addresses socialfi=default --profile default

# Note the deployed address and initialize
aptos move run --function-id <DEPLOYED_ADDRESS>::platform::initialize --profile default
```

Or use the deployment scripts:

```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh default

# After deployment, update PLATFORM_ADDRESS in backend/.env
# Then initialize:
chmod +x scripts/initialize.sh
./scripts/initialize.sh default <DEPLOYED_ADDRESS>
```

Update `backend/.env` with the deployed `PLATFORM_ADDRESS`.

## 🚀 Running the Project

### Start Backend Server

```bash
cd backend
npm start
```

The backend will run on `http://localhost:3001`

### Start Frontend

```bash
cd frontend
npm start
```

The frontend will run on `http://localhost:3000`

## 📱 Usage

1. **Connect Wallet**: Click "Connect Wallet" and connect your Petra wallet
2. **Create Profile**: First-time users need to create a profile (optional - will be created automatically)
3. **Create Posts**: Click "Create Post" to add text and/or media
4. **Engage**: Like, comment, share, and tip posts
5. **Earn Tokens**: Get rewarded for creating content and engaging

## 🏗️ Project Structure

```
socialfi-platform/
├── backend/           # Express.js backend server
│   ├── server.js     # Main server file
│   └── package.json
├── frontend/         # React frontend application
│   ├── src/
│   │   └── App.js    # Main app component
│   └── package.json
└── move/             # Move smart contracts
    ├── sources/
    │   └── socialfi-platform.move
    ├── scripts/       # Deployment scripts
    └── Move.toml
```

## 🔗 API Endpoints

### Posts
- `GET /api/posts` - Get all posts
- `POST /api/posts/create` - Create a post
- `POST /api/posts/:postId/like` - Like a post
- `POST /api/posts/:postId/share` - Share a post
- `POST /api/posts/:postId/tip` - Tip a post
- `POST /api/posts/:postId/comment` - Comment on a post
- `GET /api/posts/:postId/comments` - Get post comments

### Users
- `GET /api/users/:address` - Get user profile

### Platform
- `GET /api/platform/stats` - Get platform statistics
- `GET /api/trending` - Get trending content

### Blockchain
- `POST /api/blockchain/create-post` - Get transaction payload for creating post
- `POST /api/blockchain/like-post` - Get transaction payload for liking
- `POST /api/blockchain/share-post` - Get transaction payload for sharing
- `POST /api/blockchain/tip-post` - Get transaction payload for tipping
- `POST /api/blockchain/create-profile` - Get transaction payload for profile creation

## 🔐 Smart Contract Functions

### Entry Functions
- `initialize(admin: &signer)` - Initialize platform
- `create_profile(user: &signer, username, bio, avatar_uri)` - Create user profile
- `create_post(user: &signer, content_hash, content_type, platform_addr)` - Create post
- `like_post(user: &signer, post_id, platform_addr)` - Like a post
- `share_post(user: &signer, post_id, platform_addr)` - Share a post
- `tip_post(tipper: &signer, post_id, amount, platform_addr)` - Tip a post

### View Functions
- `get_user_profile(user_addr)` - Get user profile
- `get_post(post_id, platform_addr)` - Get post details
- `get_platform_stats(platform_addr)` - Get platform statistics

## 🛡️ Security Notes

- **Testnet Only**: This is currently configured for Aptos testnet
- **Environment Variables**: Never commit `.env` files
- **Private Keys**: Never expose private keys or mnemonics

## 🐛 Troubleshooting

1. **Wallet Connection Issues**: Make sure Petra wallet is installed
2. **Backend Errors**: Check that `PORT=3001` is available
3. **IPFS Upload Fails**: Verify Pinata credentials in `.env`
4. **Blockchain Errors**: Ensure smart contract is deployed and `PLATFORM_ADDRESS` is correct

## 📝 License

MIT License

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.


<img width="1884" height="868" alt="image" src="https://github.com/user-attachments/assets/31b0e84a-34b7-4a9d-bbd3-9f80188ac54f" />
