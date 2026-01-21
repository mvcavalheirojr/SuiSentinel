# 🗺️ SuiSentinel Roadmap

This document outlines the strategic development path for the **SuiSentinel** protocol.

## Phase 1: Foundation (Current Status: ✅ Completed)
- [x] **Smart Contract Micro-Kernel**: `Vault` module with `emergency_shutdown` logic.
- [x] **Forensic Agent Prototype**: Rust backend connecting to Sui RPC.
- [x] **Offline Verification**: Unit tests proving the shutdown mechanism works.
- [x] **Documentation**: Litepaper, Architecture, and Security Policy.

## Phase 2: Alpha Testnet (Next Steps)
- [ ] **Deployment**: Publish `sentinel_contract` to Sui Testnet.
- [ ] **Live Monitoring**: Connect Agent to live Testnet WS stream.
- [ ] **Attack Simulation**: Script a "Drain" transaction on Testnet to verify Agent reaction speed.
- [ ] **UI Dashboard**: Simple React/Next.js interface to view Vault status.

## Phase 3: Beta & Audits (2026 Q2)
- [ ] **Multi-Sig Integration**: Replace single Admin Key with Multisig/MPC for the Sentinel.
- [ ] **Third-Party Audit**: Verification of Move logic.
- [ ] **DePIN Network**: Allow decentralized node operators to run Sentinel Agents.

## Phase 4: Mainnet Launch (2026 Q3)
- [ ] **Mainnet Deployment**.
- [ ] **DAO Governance**: Launch $SNTL token for governance of security parameters.
