module socialfi::platform {
    use std::signer;
    use std::string::String;
    use std::vector;
    use aptos_framework::timestamp;
    use aptos_framework::account;
    use aptos_framework::event::{Self, EventHandle};
    use aptos_std::table::{Self, Table};

    // Errors
    const E_NOT_INITIALIZED: u64 = 1;
    const E_ALREADY_INITIALIZED: u64 = 2;
    const E_INSUFFICIENT_BALANCE: u64 = 3;
    const E_POST_NOT_FOUND: u64 = 4;
    const E_UNAUTHORIZED: u64 = 5;
    const E_INVALID_AMOUNT: u64 = 6;

    // Reward amounts (in tokens)
    const POST_REWARD: u64 = 10;
    const LIKE_REWARD: u64 = 1;
    const SHARE_REWARD: u64 = 5;
    const COMMENT_REWARD: u64 = 2;

    // Platform token
    struct SocialToken has key {}

    // User profile
    struct UserProfile has key {
        username: String,
        bio: String,
        avatar_uri: String,
        reputation_score: u64,
        level: u64,
        total_posts: u64,
        total_likes_received: u64,
        followers_count: u64,
        following_count: u64,
        token_balance: u64,
        created_at: u64,
        post_events: EventHandle<PostEvent>,
        tip_events: EventHandle<TipEvent>,
    }

    // Content post
    struct Post has store, drop, copy {
        post_id: u64,
        author: address,
        content_hash: String, // IPFS/Arweave hash
        content_type: u8, // 0: text, 1: image, 2: video
        timestamp: u64,
        likes_count: u64,
        shares_count: u64,
        comments_count: u64,
        tips_received: u64,
    }

    // Platform state
    struct Platform has key {
        posts: Table<u64, Post>,
        post_likes: Table<u64, vector<address>>,
        user_posts: Table<address, vector<u64>>,
        next_post_id: u64,
        total_tokens_distributed: u64,
        admin: address,
    }

    // Events
    struct PostEvent has drop, store {
        post_id: u64,
        author: address,
        content_hash: String,
        timestamp: u64,
    }

    struct TipEvent has drop, store {
        from: address,
        to: address,
        post_id: u64,
        amount: u64,
        timestamp: u64,
    }

    // Initialize the platform
    public entry fun initialize(admin: &signer) {
        let admin_addr = signer::address_of(admin);
        assert!(!exists<Platform>(admin_addr), E_ALREADY_INITIALIZED);

        move_to(admin, Platform {
            posts: table::new(),
            post_likes: table::new(),
            user_posts: table::new(),
            next_post_id: 0,
            total_tokens_distributed: 0,
            admin: admin_addr,
        });
    }

    // Create user profile
    public entry fun create_profile(
        user: &signer,
        username: String,
        bio: String,
        avatar_uri: String
    ) {
        let user_addr = signer::address_of(user);
        assert!(!exists<UserProfile>(user_addr), E_ALREADY_INITIALIZED);

        move_to(user, UserProfile {
            username,
            bio,
            avatar_uri,
            reputation_score: 0,
            level: 1,
            total_posts: 0,
            total_likes_received: 0,
            followers_count: 0,
            following_count: 0,
            token_balance: 0,
            created_at: timestamp::now_seconds(),
            post_events: account::new_event_handle<PostEvent>(user),
            tip_events: account::new_event_handle<TipEvent>(user),
        });
    }

    // Update user profile
    public entry fun update_profile(
        user: &signer,
        username: String,
        bio: String,
        avatar_uri: String
    ) acquires UserProfile {
        let user_addr = signer::address_of(user);
        assert!(exists<UserProfile>(user_addr), E_NOT_INITIALIZED);

        let profile = borrow_global_mut<UserProfile>(user_addr);
        profile.username = username;
        profile.bio = bio;
        profile.avatar_uri = avatar_uri;
    }

    // Create a post
    public entry fun create_post(
        user: &signer,
        content_hash: String,
        content_type: u8,
        platform_addr: address
    ) acquires Platform, UserProfile {
        let user_addr = signer::address_of(user);
        assert!(exists<UserProfile>(user_addr), E_NOT_INITIALIZED);
        assert!(exists<Platform>(platform_addr), E_NOT_INITIALIZED);

        let platform = borrow_global_mut<Platform>(platform_addr);
        let post_id = platform.next_post_id;
        platform.next_post_id = post_id + 1;

        let post = Post {
            post_id,
            author: user_addr,
            content_hash,
            content_type,
            timestamp: timestamp::now_seconds(),
            likes_count: 0,
            shares_count: 0,
            comments_count: 0,
            tips_received: 0,
        };

        table::add(&mut platform.posts, post_id, post);
        table::add(&mut platform.post_likes, post_id, vector::empty<address>());
        
        // Add to user's posts
        if (!table::contains(&platform.user_posts, user_addr)) {
            table::add(&mut platform.user_posts, user_addr, vector::empty<u64>());
        };
        let user_posts = table::borrow_mut(&mut platform.user_posts, user_addr);
        vector::push_back(user_posts, post_id);

        // Update user profile and reward
        let profile = borrow_global_mut<UserProfile>(user_addr);
        profile.total_posts = profile.total_posts + 1;
        profile.token_balance = profile.token_balance + POST_REWARD;
        profile.reputation_score = profile.reputation_score + 10;
        update_level(profile);

        platform.total_tokens_distributed = platform.total_tokens_distributed + POST_REWARD;

        // Emit event
        event::emit_event(&mut profile.post_events, PostEvent {
            post_id,
            author: user_addr,
            content_hash,
            timestamp: timestamp::now_seconds(),
        });
    }

    // Like a post
    public entry fun like_post(
        user: &signer,
        post_id: u64,
        platform_addr: address
    ) acquires Platform, UserProfile {
        let user_addr = signer::address_of(user);
        assert!(exists<UserProfile>(user_addr), E_NOT_INITIALIZED);
        assert!(exists<Platform>(platform_addr), E_NOT_INITIALIZED);

        let platform = borrow_global_mut<Platform>(platform_addr);
        assert!(table::contains(&platform.posts, post_id), E_POST_NOT_FOUND);

        let likes = table::borrow_mut(&mut platform.post_likes, post_id);
        
        // Check if already liked
        if (!vector::contains(likes, &user_addr)) {
            vector::push_back(likes, user_addr);
            
            let post = table::borrow_mut(&mut platform.posts, post_id);
            post.likes_count = post.likes_count + 1;

            // Reward the liker
            let profile = borrow_global_mut<UserProfile>(user_addr);
            profile.token_balance = profile.token_balance + LIKE_REWARD;
            profile.reputation_score = profile.reputation_score + 1;

            // Reward the author
            let author_profile = borrow_global_mut<UserProfile>(post.author);
            author_profile.total_likes_received = author_profile.total_likes_received + 1;
            author_profile.token_balance = author_profile.token_balance + (LIKE_REWARD * 2);
            author_profile.reputation_score = author_profile.reputation_score + 2;
            update_level(author_profile);

            platform.total_tokens_distributed = platform.total_tokens_distributed + (LIKE_REWARD * 3);
        };
    }

 // Tip a post
public entry fun tip_post(
    tipper: &signer,
    post_id: u64,
    amount: u64,
    platform_addr: address
) acquires Platform, UserProfile {
    let tipper_addr = signer::address_of(tipper);
    assert!(exists<UserProfile>(tipper_addr), E_NOT_INITIALIZED);
    assert!(exists<Platform>(platform_addr), E_NOT_INITIALIZED);
    assert!(amount > 0, E_INVALID_AMOUNT);

    let platform = borrow_global_mut<Platform>(platform_addr);
    assert!(table::contains(&platform.posts, post_id), E_POST_NOT_FOUND);

    let post = table::borrow_mut(&mut platform.posts, post_id);
    post.tips_received = post.tips_received + amount;

    // Update tipper profile in a separate scope
    {
        let tipper_profile = borrow_global_mut<UserProfile>(tipper_addr);
        assert!(tipper_profile.token_balance >= amount, E_INSUFFICIENT_BALANCE);
        tipper_profile.token_balance = tipper_profile.token_balance - amount;

        // Emit tip event
        event::emit_event(&mut tipper_profile.tip_events, TipEvent {
            from: tipper_addr,
            to: post.author,
            post_id,
            amount,
            timestamp: timestamp::now_seconds(),
        });
    };

    // Update author profile in a new borrow (no conflict)
    {
        let author_profile = borrow_global_mut<UserProfile>(post.author);
        author_profile.token_balance = author_profile.token_balance + amount;
        author_profile.reputation_score = author_profile.reputation_score + (amount / 10);
        update_level(author_profile);
    };
}

    // Share a post
    public entry fun share_post(
        user: &signer,
        post_id: u64,
        platform_addr: address
    ) acquires Platform, UserProfile {
        let user_addr = signer::address_of(user);
        assert!(exists<UserProfile>(user_addr), E_NOT_INITIALIZED);
        assert!(exists<Platform>(platform_addr), E_NOT_INITIALIZED);

        let platform = borrow_global_mut<Platform>(platform_addr);
        assert!(table::contains(&platform.posts, post_id), E_POST_NOT_FOUND);

        let post = table::borrow_mut(&mut platform.posts, post_id);
        post.shares_count = post.shares_count + 1;

        // Reward sharer
        let profile = borrow_global_mut<UserProfile>(user_addr);
        profile.token_balance = profile.token_balance + SHARE_REWARD;
        profile.reputation_score = profile.reputation_score + 5;

        // Reward author
        let author_profile = borrow_global_mut<UserProfile>(post.author);
        author_profile.token_balance = author_profile.token_balance + (SHARE_REWARD * 2);
        author_profile.reputation_score = author_profile.reputation_score + 5;
        update_level(author_profile);

        platform.total_tokens_distributed = platform.total_tokens_distributed + (SHARE_REWARD * 3);
    }

    // Helper function to update user level based on reputation
    fun update_level(profile: &mut UserProfile) {
        let new_level = (profile.reputation_score / 100) + 1;
        if (new_level > profile.level) {
            profile.level = new_level;
        };
    }

    // View functions
    #[view]
    public fun get_user_profile(user_addr: address): (String, String, String, u64, u64, u64, u64, u64, u64, u64) acquires UserProfile {
        assert!(exists<UserProfile>(user_addr), E_NOT_INITIALIZED);
        let profile = borrow_global<UserProfile>(user_addr);
        (
            profile.username,
            profile.bio,
            profile.avatar_uri,
            profile.reputation_score,
            profile.level,
            profile.total_posts,
            profile.total_likes_received,
            profile.followers_count,
            profile.following_count,
            profile.token_balance
        )
    }

    #[view]
    public fun get_post(post_id: u64, platform_addr: address): (address, String, u8, u64, u64, u64, u64, u64) acquires Platform {
        assert!(exists<Platform>(platform_addr), E_NOT_INITIALIZED);
        let platform = borrow_global<Platform>(platform_addr);
        assert!(table::contains(&platform.posts, post_id), E_POST_NOT_FOUND);
        
        let post = table::borrow(&platform.posts, post_id);
        (
            post.author,
            post.content_hash,
            post.content_type,
            post.timestamp,
            post.likes_count,
            post.shares_count,
            post.comments_count,
            post.tips_received
        )
    }

    #[view]
    public fun get_platform_stats(platform_addr: address): (u64, u64) acquires Platform {
        assert!(exists<Platform>(platform_addr), E_NOT_INITIALIZED);
        let platform = borrow_global<Platform>(platform_addr);
        (platform.next_post_id, platform.total_tokens_distributed)
    }
}