#[test_only]
module sentinel_contract::sentinel_tests {
    use sui::test_scenario;
    use sui::coin::{Self, Coin};
    use sui::sui::SUI;
    use sentinel_contract::vault::{Self, Vault, AdminCap};

    // Test addresses
    const ADMIN: address = @0xA;
    const USER1: address = @0xB;
    const ATTACKER: address = @0xC;

    #[test]
    fun test_deposit_and_withdraw() {
        let mut scenario = test_scenario::begin(ADMIN);
        
        // 1. Init
        {
            vault::init_for_testing(test_scenario::ctx(&mut scenario));
        };

        // 2. User1 Deposits
        test_scenario::next_tx(&mut scenario, USER1);
        {
            let mut vault_val = test_scenario::take_shared<Vault>(&scenario);
            let vault = &mut vault_val;
            
            let coin = coin::mint_for_testing<SUI>(100, test_scenario::ctx(&mut scenario));
            vault::deposit(vault, coin, test_scenario::ctx(&mut scenario));
            
            test_scenario::return_shared(vault_val);
        };

        // 3. User1 Withdraws
        test_scenario::next_tx(&mut scenario, USER1);
        {
            let mut vault_val = test_scenario::take_shared<Vault>(&scenario);
            let vault = &mut vault_val;

            vault::withdraw(vault, 50, test_scenario::ctx(&mut scenario));
            
            test_scenario::return_shared(vault_val);
        };

        test_scenario::end(scenario);
    }

    #[test]
    #[expected_failure(abort_code = vault::EPaused)]
    fun test_emergency_shutdown_blocks_withdraw() {
        let mut scenario = test_scenario::begin(ADMIN);
        
        // 1. Init
        {
            vault::init_for_testing(test_scenario::ctx(&mut scenario));
        };

        // 2. Sentinel (Admin) PAUSES the vault
        test_scenario::next_tx(&mut scenario, ADMIN);
        {
            let mut vault_val = test_scenario::take_shared<Vault>(&scenario);
            let admin_cap = test_scenario::take_from_sender<AdminCap>(&scenario);
            
            vault::emergency_shutdown(&admin_cap, &mut vault_val, test_scenario::ctx(&mut scenario));
            
            test_scenario::return_to_sender(&scenario, admin_cap);
            test_scenario::return_shared(vault_val);
        };

        // 3. User1 tries to Deposit (Should FAIL)
        test_scenario::next_tx(&mut scenario, USER1);
        {
            let mut vault_val = test_scenario::take_shared<Vault>(&scenario);
            let coin = coin::mint_for_testing<SUI>(100, test_scenario::ctx(&mut scenario));
            
            // This should abort with EPaused
            vault::deposit(&mut vault_val, coin, test_scenario::ctx(&mut scenario));
            
            test_scenario::return_shared(vault_val);
        };

        test_scenario::end(scenario);
    }
}
