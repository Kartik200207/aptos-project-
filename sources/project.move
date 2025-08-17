module MyModule::TokenStaking {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use aptos_framework::timestamp;

    /// Struct representing a user's staking position
    struct StakePosition has key, store {
        staked_amount: u64,    // Amount of tokens staked
        stake_time: u64,       // Timestamp when tokens were staked
    }

    /// Error codes
    const E_NO_STAKE_FOUND: u64 = 1;
    const E_INSUFFICIENT_STAKE: u64 = 2;

    /// Function to stake tokens
    /// Users can stake AptosCoin tokens to earn rewards over time
    public fun stake_tokens(staker: &signer, amount: u64) acquires StakePosition {
        let staker_addr = signer::address_of(staker);
        
        // Withdraw tokens from staker's account
        let staked_coins = coin::withdraw<AptosCoin>(staker, amount);
        
        // Create or update stake position
        if (exists<StakePosition>(staker_addr)) {
            let stake_pos = borrow_global_mut<StakePosition>(staker_addr);
            stake_pos.staked_amount = stake_pos.staked_amount + amount;
            stake_pos.stake_time = timestamp::now_seconds();
        } else {
            let stake_position = StakePosition {
                staked_amount: amount,
                stake_time: timestamp::now_seconds(),
            };
            move_to(staker, stake_position);
        };
        
        // Deposit the coins to the contract address (⚠️ in real contracts you’d use a dedicated resource account)
        coin::deposit(staker_addr, staked_coins);
    }

    /// Function to withdraw staked tokens
    /// Users can withdraw their staked tokens after staking
    public fun withdraw_stake(staker: &signer, amount: u64) acquires StakePosition {
        let staker_addr = signer::address_of(staker);
        
        // Check if stake position exists
        assert!(exists<StakePosition>(staker_addr), E_NO_STAKE_FOUND);
        
        let stake_pos = borrow_global_mut<StakePosition>(staker_addr);
        
        // Check if user has enough staked tokens
        assert!(stake_pos.staked_amount >= amount, E_INSUFFICIENT_STAKE);
        
        // Update staked amount
        stake_pos.staked_amount = stake_pos.staked_amount - amount;
        
        // Withdraw tokens and transfer to user
        let withdrawn_coins = coin::withdraw<AptosCoin>(staker, amount);
        coin::deposit(staker_addr, withdrawn_coins);
    }
}
