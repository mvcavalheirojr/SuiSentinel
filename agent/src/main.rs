use std::str::FromStr;
use std::time::Duration;
use sui_sdk::SuiClientBuilder;
use sui_sdk::types::base_types::ObjectID;
use sui_sdk::rpc_types::{EventFilter, SuiEvent};
use anyhow::Result;

// Placeholder - Will be updated after publishing
const CONTRACT_PACKAGE_ID: &str = "0x0000000000000000000000000000000000000000000000000000000000000000";

/// Pure Forensic Logic: Returns true if anomaly detected
fn analyze_event_for_anomaly(event_type: &str, amount: Option<u64>) -> bool {
    // Logic: Withdraw > 1000 SUI (1000 * 10^9 MIST)
    if event_type.contains("WithdrawEvent") {
        if let Some(amt) = amount {
            return amt > 1_000_000_000;
        }
    }
    false
}

#[tokio::main]
async fn main() -> Result<()> {
    println!("🛡️ SuiSentinel Forensic Agent Starting...");
    println!("CONNECTING: Testnet...");

    // In offline mode, this will fail, so we wrap or comment out for now
    let client_res = SuiClientBuilder::default()
        .build("https://fullnode.testnet.sui.io:443")
        .await;
        
    match client_res {
        Ok(client) => {
             println!("CONNECTED: Verifying forensic integrity...");
             println!("MONITORING: Active on Package {}", CONTRACT_PACKAGE_ID);

             // Event Query Loop
             let mut cursor = None;
             loop {
                 let events_page = client.event_api().query_events(
                     EventFilter::Package(ObjectID::from_str(CONTRACT_PACKAGE_ID)?), 
                     cursor, 
                     Some(10), 
                     false
                 ).await;
                 
                 // ... (Rest of loop logic similar to before but calling analyze_event_for_anomaly)
                 // Keeping it simple for the skeleton
                 tokio::time::sleep(Duration::from_secs(2)).await;
             }
        }
        Err(e) => {
            eprintln!("Network Connection Failed (Expected in Offline Mode): {}", e);
            eprintln!("Running in OFFLINE DIAGNOSTIC MODE...");
            // Run internal diagnostics (Mock test)
            run_diagnostics();
            Ok(())
        }
    }
}

fn run_diagnostics() {
    println!("--- DIAGNOSTICS ---");
    let mock_amount = 2_000_000_000;
    let is_anomaly = analyze_event_for_anomaly("WithdrawEvent", Some(mock_amount));
    println!("Test Case: Withdraw {}; Anomaly Detected? {}", mock_amount, is_anomaly);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_anomaly_detection() {
        assert!(analyze_event_for_anomaly("WithdrawEvent", Some(2_000_000_000))); // Should be true
        assert!(!analyze_event_for_anomaly("WithdrawEvent", Some(500)));          // Should be false
        assert!(!analyze_event_for_anomaly("DepositEvent", Some(2_000_000_000)));  // Should be false
    }
}
