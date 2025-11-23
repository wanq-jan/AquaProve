# AquaProve

A Clarity smart contract that tokenizes water quality data, leveraging decentralized oracles for on-chain purity and source verification on the Stacks blockchain.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Considerations](#security-considerations)
- [Error Codes](#error-codes)
- [License](#license)

## Overview

AquaProve provides a decentralized solution for recording, verifying, and transferring water quality data on the blockchain. Each water quality record is minted as a non-fungible token (NFT) that contains critical information including purity scores, pH levels, contaminant detection, and source location. A decentralized oracle network verifies the data to ensure authenticity and trustworthiness.

## Features

- **NFT-Based Water Quality Records**: Each water quality submission is tokenized as a unique NFT
- **Decentralized Oracle Verification**: Multiple independent oracles verify data authenticity
- **Minimum Verification Threshold**: Requires at least 2 oracle verifications for data to be considered verified
- **Comprehensive Water Metrics**: Tracks purity score, pH level, contaminants, and source information
- **Transferable Tokens**: Water quality tokens can be transferred between principals
- **Safety Assessment**: Built-in function to determine if water meets safety standards
- **Oracle Management**: Contract owner can register and deactivate oracles
- **Transparent Tracking**: All verifications are recorded on-chain

## Technical Specifications

| Specification | Details |
|--------------|---------|
| Blockchain | Stacks |
| Language | Clarity |
| Contract Version | 1.0.0 |
| NFT Standard | Non-fungible token (SIP-009 compatible) |
| Minimum Verifications | 2 |
| Purity Score Range | 0-100 |
| pH Level Range | 0-140 (scaled by 10x) |

### Data Structures

**Water Quality Token Data**:
- `owner`: Principal address of token owner
- `source-location`: ASCII string (max 100 chars)
- `source-type`: ASCII string (max 50 chars)
- `purity-score`: Unsigned integer (0-100)
- `ph-level`: Unsigned integer (0-140)
- `contaminants-detected`: Boolean
- `timestamp`: Block height at submission
- `verification-count`: Number of oracle verifications
- `is-verified`: Boolean (true when verification-count >= 2)

**Oracle Data**:
- `name`: ASCII string (max 50 chars)
- `active`: Boolean status
- `total-verifications`: Total verifications performed

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-username/AquaProve.git
cd AquaProve
```

2. Install dependencies:
```bash
cd AquaProve_contract
npm install
```

3. Verify the installation:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Usage Examples

### Console Interaction with Clarinet

Start a local console session:
```bash
cd AquaProve_contract
clarinet console
```

### Register an Oracle (Contract Owner Only)

```clarity
(contract-call? .AquaProve register-oracle 'ST1ORACLE... "Water Quality Lab A")
```

### Submit Water Quality Data

```clarity
(contract-call? .AquaProve submit-water-data
    "Lake Michigan, Chicago IL"
    "Freshwater Lake"
    u85
    u70
    false)
```

Parameters:
- Source location: "Lake Michigan, Chicago IL"
- Source type: "Freshwater Lake"
- Purity score: 85 (out of 100)
- pH level: 70 (representing 7.0)
- Contaminants detected: false

### Verify Water Data (Oracle Only)

```clarity
(contract-call? .AquaProve verify-water-data u1)
```

### Transfer a Token

```clarity
(contract-call? .AquaProve transfer-token u1 'ST1RECIPIENT...)
```

### Query Water Data

```clarity
(contract-call? .AquaProve get-water-data u1)
```

### Check if Water is Safe

```clarity
(contract-call? .AquaProve is-water-safe u1)
```

Returns `true` if:
- Purity score >= 80
- No contaminants detected
- Data is verified by at least 2 oracles

## Contract Functions

### Public Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `register-oracle` | `oracle-address: principal`, `oracle-name: string-ascii` | Register a new oracle (owner only) |
| `deactivate-oracle` | `oracle-address: principal` | Deactivate an existing oracle (owner only) |
| `submit-water-data` | `source-location: string-ascii`, `source-type: string-ascii`, `purity-score: uint`, `ph-level: uint`, `contaminants-detected: bool` | Submit water quality data and mint NFT |
| `verify-water-data` | `token-id: uint` | Oracle verifies water quality data |
| `transfer-token` | `token-id: uint`, `recipient: principal` | Transfer token to another address |

### Read-Only Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `get-water-data` | `token-id: uint` | Optional tuple | Get complete water data record |
| `is-data-verified` | `token-id: uint` | Response bool | Check if data is verified |
| `get-oracle` | `oracle-address: principal` | Optional tuple | Get oracle information |
| `has-oracle-verified` | `token-id: uint`, `oracle-address: principal` | bool | Check if oracle verified token |
| `get-total-tokens` | None | uint | Get total tokens minted |
| `get-oracle-count` | None | uint | Get total registered oracles |
| `get-token-owner` | `token-id: uint` | Optional principal | Get owner of token |
| `get-min-verifications` | None | uint | Get minimum verifications required |
| `get-purity-score` | `token-id: uint` | Response uint | Get purity score for token |
| `is-water-safe` | `token-id: uint` | Response bool | Check if water meets safety standards |

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract directly in the console.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Ensure your wallet has testnet STX tokens

3. Deploy using Clarinet:
```bash
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Ensure your wallet has sufficient STX for deployment fees

3. Deploy using Clarinet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

4. Verify the deployment on the [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Steps

1. Register trusted oracles:
```clarity
(contract-call? 'SP...AquaProve register-oracle 'SP...ORACLE1 "Verified Lab 1")
(contract-call? 'SP...AquaProve register-oracle 'SP...ORACLE2 "Verified Lab 2")
```

2. Verify contract functionality with test submissions

3. Monitor oracle verification activities

## Security Considerations

### Access Control

- **Contract Owner**: Only the deployer can register or deactivate oracles
- **Oracle Authorization**: Only registered and active oracles can verify data
- **Token Ownership**: Only token owners can transfer their tokens

### Data Validation

- Purity scores are validated to be within 0-100 range
- pH levels are validated to be within 0-140 range (representing 0.0-14.0)
- Source location must not be empty

### Oracle Security

- Each oracle can only verify a specific token once (prevents duplicate verifications)
- Deactivated oracles cannot perform verifications
- Multiple oracle requirement (minimum 2) reduces single point of failure

### Best Practices

1. **Oracle Selection**: Only register reputable, independent water testing laboratories as oracles
2. **Private Key Security**: Protect oracle and owner private keys using hardware wallets
3. **Monitoring**: Regularly monitor oracle activity and verification patterns
4. **Upgrades**: Plan for contract upgrades by implementing proxy patterns if needed
5. **Audits**: Consider professional security audits before mainnet deployment

### Known Limitations

- Oracle data cannot be modified once registered (only deactivated)
- Water data cannot be updated after submission
- No built-in mechanism to remove fraudulent data
- Contract owner is set at deployment and cannot be transferred

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Caller is not the contract owner |
| u101 | `err-not-authorized` | Caller is not authorized for this action |
| u102 | `err-oracle-not-registered` | Oracle is not registered |
| u103 | `err-data-not-found` | Water data token not found |
| u104 | `err-already-verified` | Oracle has already verified this data |
| u105 | `err-invalid-purity` | Purity score or pH level out of valid range |
| u106 | `err-invalid-source` | Source location is empty or invalid |
| u107 | `err-insufficient-verifications` | Not enough oracle verifications |
| u108 | `err-token-not-found` | Token does not exist |

## Project Structure

```
AquaProve/
├── AquaProve_contract/
│   ├── contracts/
│   │   └── AquaProve.clar      # Main smart contract
│   ├── tests/                   # Test files
│   ├── settings/                # Network configurations
│   ├── Clarinet.toml           # Clarinet configuration
│   ├── package.json            # Node dependencies
│   └── vitest.config.js        # Test configuration
├── .gitignore
└── README.md
```

## Testing

Run the test suite:

```bash
cd AquaProve_contract
npm test
```

Or using Clarinet directly:

```bash
clarinet test
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/new-feature`)
3. Commit your changes (`git commit -m 'Add new feature'`)
4. Push to the branch (`git push origin feature/new-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Built on the [Stacks](https://www.stacks.co/) blockchain
- Developed using [Clarinet](https://github.com/hirosystems/clarinet)
- Inspired by the need for transparent water quality verification
