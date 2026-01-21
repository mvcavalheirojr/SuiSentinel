# 🛡️ SuiSentinel: Autonomous Forensic Defense Agent

> **"Active Forensic Security for DeFi Liquidity"**

SuiSentinel is an infrastructure-grade security protocol that bridges **Digital Forensics** with **DeFi Automation**. Unlike traditional audits that happen *before* deployment, SuiSentinel provides **Real-Time Active Defense** against hacks and anomalies.

## 📚 Documentation
- **[📜 Litepaper](./doc/LITEPAPER.md)**: The "Whitepaper" abstract explaining the Active Defense concept.
- **[🗺️ Roadmap](./ROADMAP.md)**: Development phases and milestones.
- **[🏗️ Architecture](./doc/ARCHITECTURE.md)**: Technical diagrams (Mermaid) of the Vault-Agent loop.
- **[🛡️ Security Policy](./SECURITY.md)**: Disclosure policy.
- **[🤝 Contributing](./CONTRIBUTING.md)**: Guidelines for open source.
- **[⚖️ License](./LICENSE)**: MIT License.

## 🏗️ Architecture

The system consists of two critical components working in tandem:

### 1. The Protected Vault (On-Chain | Sui Move)
A secure liquidity vault deployed on the Sui Network.
- **Micro-Kernel Protection**: The contract contains a "Panic Button" (`emergency_shutdown`) that can only be triggered by the Sentinel.
- **Asset Safety**: In the event of a shutdown, all withdrawals are frozen immediately, protecting remaining funds from drain attacks.

### 2. The Forensic Sentinel (Off-Chain | Rust)
An autonomous agent running on secure edge infrastructure (C++/Rust).
- **Mempool Monitoring**: Listens to network events in real-time using `sui-sdk` and `tokio`.
- **Forensic Engine**: Analyzes transaction patterns (e.g., Flash Loan probability, liquidity deviation) using statistical thresholds.
- **Active Response**: Automatically signs and broadcasts the `emergency_shutdown` transaction if a threat is verified.

## 🚀 Tech Stack

- **Sui Move**: Smart Contract Logic & Capability Pattern (`AdminCap`).
- **Rust**: High-performance asynchronous agent for monitoring.
- **Forensics**: Real-time anomaly detection algorithms.

## 🛠️ Getting Started

### Prerequisites
- [Sui CLI](https://docs.sui.io/guides/developer/getting-started/sui-install)
- [Rust & Cargo](https://www.rust-lang.org/tools/install)

### 1. Build the Contract
```bash
cd SuiSentinel/contract
sui move build
```

### 2. Run Tests (Offline Verification)
We have implemented comprehensive Unit Tests to verify the security logic without needing a network connection.
```bash
sui move test
```

### 3. Run the Sentinel Agent
The agent runs independently and connects to the Sui RPC.
```bash
cd SuiSentinel/agent
cargo run
```

## 🔮 Roadmap
- [x] **Phase 1**: Foundation (Completed)
- [ ] **Phase 2**: Alpha Testnet (Deployment & Live Monitoring)
- [ ] **Phase 3**: Beta & Audits (MPC, DePIN, Third-Party Audits)
- [ ] **Phase 4**: Mainnet Launch (DAO Governance)

---
*Developed by Marcos Valdecir Cavalheiro Júnior*
