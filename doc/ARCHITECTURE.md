# 🏗️ Technical Architecture

## System Overview

The SuiSentinel system is a hybrid application composed of an **On-Chain Module (Move)** and an **Off-Chain Agent (Rust)**.

```mermaid
sequenceDiagram
    participant User
    participant Attacker
    participant Vault (Sui)
    participant Sentinel (Rust)
    participant Admin

    User->>Vault: Deposit Funds
    Sentinel->>Vault: Subscribe(Events)
    
    Attacker->>Vault: Exploit Tx (Large Withdraw)
    Vault->>Sentinel: Emit Event(Withdraw)
    
    Note right of Sentinel: Forensic Engine<br/>Analysis running...
    
    alt Anomaly Detected
        Sentinel->>Vault: Call emergency_shutdown(AdminCap)
        Vault-->>Vault: Set is_paused = true
        Vault-->>Attacker: Revert Future Tx
    else Normal Behavior
        Sentinel-->>Sentinel: Log & Continue
    end
```

## Component 1: Smart Contract (`sentinel_contract`)
Located in `contract/`.
- **`Vault` Struct**: Stores the `Balance<SUI>` and a `Table` of user shares.
- **`AdminCap`**: A capability that authorizes the `emergency_shutdown` command.
- **Security Invariant**: `withdraw()` checks `assert!(!vault.is_paused, EPaused)`.

## Component 2: Forensic Agent (`sentinel_agent`)
Located in `agent/`.
- **Language**: Rust (using `sui-sdk`, `tokio`).
- **Logic**:
  - Connects to Sui Fullnode (RPC/Sequencer).
  - Filters for `WithdrawEvent` emitted by the specific Package ID.
  - Applies statistical rules (e.g., `amount > Threshold`).
  - Holds the private key for the `AdminCap` holder (or a delegate "Sentinel Role").

## Security Assumptions
1.  **Key Management**: The Agent's private key is a single point of failure. In production, this should be a Multi-Party Computation (MPC) network or a Trusted Execution Environment (TEE/SGX).
2.  **Latency**: The Agent must front-run or immediately follow-up the attacker. Sui's low latency (~400ms finality) makes this viable.
