import { useState } from "react";
import { createThirdwebClient } from "thirdweb";
import { createWallet } from "thirdweb/wallets";

// Create ThirdWeb client with your client ID
// Get your client ID from https://thirdweb.com/dashboard
const client = createThirdwebClient({
  clientId: (import.meta as any).env?.VITE_THIRDWEB_CLIENT_ID || "YOUR_CLIENT_ID"
});

export default function ConnectMetaMask() {
  const [address, setAddress] = useState("");
  const [isConnecting, setIsConnecting] = useState(false);
  const [error, setError] = useState("");

  const connectWallet = async () => {
    try {
      setIsConnecting(true);
      setError("");
      
      // Create MetaMask wallet instance
      const metamask = createWallet("io.metamask");
      
      // Connect to wallet
      const account = await metamask.connect({ client });
      
      // Set the connected address
      setAddress(account.address);
      
      console.log("Connected to MetaMask:", account.address);
    } catch (err) {
      console.error("Failed to connect wallet:", err);
      setError(err instanceof Error ? err.message : "Failed to connect wallet");
    } finally {
      setIsConnecting(false);
    }
  };

  const disconnectWallet = () => {
    setAddress("");
    setError("");
  };

  return (
    <div className="wallet-container">
      {!address ? (
        <button 
          className="connect-button" 
          onClick={connectWallet}
          disabled={isConnecting}
        >
          {isConnecting ? "Connecting..." : "Connect MetaMask"}
        </button>
      ) : (
        <div>
          <div className="address-display">
            <div className="address-label">Connected Address:</div>
            <div className="address-value">{address}</div>
          </div>
          <button 
            className="connect-button" 
            onClick={disconnectWallet}
            style={{ marginTop: '1rem' }}
          >
            Disconnect
          </button>
        </div>
      )}
      
      {error && (
        <div className="error-message">
          Error: {error}
        </div>
      )}
    </div>
  );
}
