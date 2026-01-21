module sentinel_contract::vault;

use sui::coin::{Self, Coin};
use sui::balance::{Self, Balance};
use sui::sui::SUI;
use sui::event;
use sui::table::{Self, Table};

/// Error codes
const EPaused: u64 = 0;
const EInsufficientBalance: u64 = 1;

/// Capability for the Sentinel (Admin)
public struct AdminCap has key { id: UID }

/// The Vault storing user funds
public struct Vault has key {
    id: UID,
    balance: Balance<SUI>,
    user_shares: Table<address, u64>,
    is_paused: bool,
}

/// Event emitted on deposit
public struct DepositEvent has copy, drop {
    amount: u64,
    sender: address,
}

/// Event emitted on withdraw
public struct WithdrawEvent has copy, drop {
    amount: u64,
    sender: address,
}

/// Event emitted on Emergency Shutdown
public struct EmergencyShutdownEvent has copy, drop {
    by: address,
}

/// Init function
fun init(ctx: &mut TxContext) {
    let admin_cap = AdminCap { id: object::new(ctx) };
    transfer::transfer(admin_cap, ctx.sender());

    let vault = Vault {
        id: object::new(ctx),
        balance: balance::zero(),
        user_shares: table::new(ctx),
        is_paused: false,
    };
    transfer::share_object(vault);
}

#[test_only]
public fun init_for_testing(ctx: &mut TxContext) {
    init(ctx)
}

/// Deposit SUI into the vault
public fun deposit(vault: &mut Vault, coin: Coin<SUI>, ctx: &mut TxContext) {
    assert!(!vault.is_paused, EPaused);
    
    let sender = ctx.sender();
    let amount = coin.value();
    let balance = coin.into_balance();
    
    // Add to main balance
    vault.balance.join(balance);

    // Update user shares
    if (vault.user_shares.contains(sender)) {
        let current_share = vault.user_shares.borrow_mut(sender);
        *current_share = *current_share + amount;
    } else {
        vault.user_shares.add(sender, amount);
    };

    event::emit(DepositEvent {
        amount,
        sender,
    });
}

/// Withdraw SUI
#[allow(lint(self_transfer))]
public fun withdraw(vault: &mut Vault, amount: u64, ctx: &mut TxContext) {
    assert!(!vault.is_paused, EPaused);
    
    let sender = ctx.sender();
    assert!(vault.user_shares.contains(sender), EInsufficientBalance);
    
    let current_share = vault.user_shares.borrow_mut(sender);
    assert!(*current_share >= amount, EInsufficientBalance);

    *current_share = *current_share - amount;
    
    // If 0, could remove, but keeping for simplicity
    
    let withdraw_coin = coin::take(&mut vault.balance, amount, ctx);
    transfer::public_transfer(withdraw_coin, sender);

    event::emit(WithdrawEvent {
        amount,
        sender,
    });
}

/// EMERGENCY SHUTDOWN - The Forensic Trigger
public fun emergency_shutdown(_: &AdminCap, vault: &mut Vault, ctx: &TxContext) {
    vault.is_paused = true;
    event::emit(EmergencyShutdownEvent { by: ctx.sender() });
}

/// Emergency Withdraw (Admin Only) - To evacuate funds to a safe wallet
#[allow(lint(self_transfer))]
public fun emergency_evacuate(_: &AdminCap, vault: &mut Vault, ctx: &mut TxContext) {
    let amount = vault.balance.value();
    let coin = coin::take(&mut vault.balance, amount, ctx);
    transfer::public_transfer(coin, ctx.sender());
}

/// Resume operation (if false alarm)
public fun resume(_: &AdminCap, vault: &mut Vault, _ctx: &TxContext) {
    vault.is_paused = false;
}

