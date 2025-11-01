# SocialFi Platform - Deployment Information

## 📋 Contract Deployment Details

### Contract Address
```
0xb0a5c43ef76606164e644e3152fb68dac0e097219e21eeb035e2ddb6656f6500
```

### Network
**Aptos Devnet**

### Explorer Links

#### Main Contract Account
https://explorer.aptoslabs.com/account/0xb0a5c43ef76606164e644e3152fb68dac0e097219e21eeb035e2ddb6656f6500?network=devnet

#### Platform Module
https://explorer.aptoslabs.com/account/0xb0a5c43ef76606164e644e3152fb68dac0e097219e21eeb035e2ddb6656f6500/module/platform?network=devnet

### Module Path
```
0xb0a5c43ef76606164e644e3152fb68dac0e097219e21eeb035e2ddb6656f6500::platform
```

### Available Functions

#### Entry Functions (Transactions)
- `initialize(admin: &signer)`
- `create_profile(user: &signer, username, bio, avatar_uri)`
- `update_profile(user: &signer, username, bio, avatar_uri)`
- `create_post(user: &signer, content_hash, content_type, platform_addr)`
- `like_post(user: &signer, post_id, platform_addr)`
- `share_post(user: &signer, post_id, platform_addr)`
- `tip_post(tipper: &signer, post_id, amount, platform_addr)`

#### View Functions (Read-only)
- `get_user_profile(user_addr)`
- `get_post(post_id, platform_addr)`
- `get_platform_stats(platform_addr)`

### Current Status
✅ Contract Deployed
✅ Platform Initialized
✅ Ready for Use

### API Integration
Backend configured with:
```
PLATFORM_ADDRESS=0xb0a5c43ef76606164e644e3152fb68dac0e097219e21eeb035e2ddb6656f6500
```

