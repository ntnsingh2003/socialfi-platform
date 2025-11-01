# SocialFi Platform - Move Smart Contract

This is the Move smart contract for the SocialFi Platform on Aptos blockchain.

## Prerequisites

1. Install Aptos CLI: https://aptos.dev/tools/aptos-cli/
2. Initialize Aptos profile: `aptos init`

## Deployment

### 1. Compile the Contract

```bash
aptos move compile --named-addresses socialfi=default
```

### 2. Deploy to Testnet

```bash
aptos move publish --named-addresses socialfi=default --profile default
```

Or use the deployment script:

```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh [profile_name]
```

### 3. Initialize the Platform

After deployment, initialize the platform:

```bash
aptos move run --function-id <DEPLOYED_ADDRESS>::platform::initialize --profile default
```

Or use the script:

```bash
chmod +x scripts/initialize.sh
./scripts/initialize.sh [profile_name] [platform_address]
```

### 4. Create User Profile

Users need to create their profile before posting:

```bash
aptos move run \
  --function-id <PLATFORM_ADDRESS>::platform::create_profile \
  --args string:"username" \
  --args string:"Bio here" \
  --args string:"https://avatar.url" \
  --profile default
```

## Contract Functions

### Entry Functions (Transactions)

- `initialize(admin: &signer)` - Initialize platform (admin only)
- `create_profile(user: &signer, username, bio, avatar_uri)` - Create user profile
- `update_profile(user: &signer, username, bio, avatar_uri)` - Update profile
- `create_post(user: &signer, content_hash, content_type, platform_addr)` - Create post
- `like_post(user: &signer, post_id, platform_addr)` - Like a post
- `share_post(user: &signer, post_id, platform_addr)` - Share a post
- `tip_post(tipper: &signer, post_id, amount, platform_addr)` - Tip a post

### View Functions (Read-only)

- `get_user_profile(user_addr)` - Get user profile
- `get_post(post_id, platform_addr)` - Get post details
- `get_platform_stats(platform_addr)` - Get platform statistics

## Environment Variables

After deployment, update your `.env` file in the backend:

```
PLATFORM_ADDRESS=<deployed_address>
```

## Testing

```bash
aptos move test
```

