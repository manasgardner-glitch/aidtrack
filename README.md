AidTrack is a decentralized aid distribution validation system built on the Stacks blockchain using Clarity smart contracts. It provides transparent tracking and verification of humanitarian aid from donors through distribution centers to final beneficiaries.

## Problem Statement

Humanitarian aid distribution faces challenges:
- Lack of transparency in aid allocation
- Difficulty tracking aid from source to recipient
- Fraud and misappropriation concerns
- Inability to verify actual distribution
- Poor accountability mechanisms

## Solution

AidTrack uses blockchain technology to create an immutable record of:
- Aid package creation and specifications
- Distribution center registrations
- Aid allocations to distribution centers
- Distribution events to beneficiaries
- Verification and validation of deliveries

## Core Features

### 1. Aid Package Management
- Register aid packages with details (type, quantity, expiry)
- Track package status throughout lifecycle
- Link packages to donors

### 2. Distribution Center Registry
- Register authorized distribution centers
- Track center capacity and inventory
- Monitor distribution performance

### 3. Allocation System
- Allocate aid packages to specific distribution centers
- Validate allocation permissions
- Track allocation history

### 4. Distribution Tracking
- Record distribution events with beneficiary information
- Timestamp all distributions
- Prevent duplicate distributions
- Verify distribution authenticity

### 5. Verification & Reporting
- Query aid package details and history
- Track distributions by center
- Monitor beneficiary records
- Generate distribution statistics

## Technical Architecture

### Smart Contract: aid-distribution

**Data Structures:**
- Aid packages with unique IDs
- Distribution centers registry
- Allocation records
- Distribution events
- Beneficiary tracking

**Key Functions:**
- `register-aid-package`: Create new aid entries
- `register-distribution-center`: Authorize distribution centers
- `allocate-aid`: Assign aid to centers
- `distribute-aid`: Record distribution to beneficiaries
- `verify-distribution`: Check distribution authenticity

**Security Features:**
- Owner-only administrative functions
- Status validation at each step
- Duplicate prevention mechanisms
- Expiry date enforcement
- Quantity tracking and validation

## Use Cases

1. **International NGOs**: Track aid from warehouses to field operations
2. **Government Agencies**: Verify aid distribution in disaster response
3. **Donors**: Ensure donations reach intended beneficiaries
4. **Auditors**: Transparent audit trail for compliance
5. **Beneficiaries**: Verify their aid entitlements

## Getting Started

### Prerequisites
- Clarinet installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
cd aidtrack
clarinet check
```

### Running Tests

```bash
npm test
```

### Contract Deployment

```bash
clarinet console
```

## Project Structure

```
aidtrack/
├── contracts/
│   └── aid-distribution.clar
├── tests/
│   └── aid-distribution.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml
├── package.json
└── README.md
```

## Contract Functions Reference

### Administrative Functions
- `register-aid-package` - Register new aid package
- `register-distribution-center` - Register authorized center
- `update-center-status` - Enable/disable centers

### Operational Functions
- `allocate-aid` - Allocate aid to centers
- `distribute-aid` - Record distribution event
- `mark-aid-consumed` - Update aid status

### Query Functions
- `get-aid-package` - Retrieve package details
- `get-distribution-center` - Get center information
- `get-allocation` - Check allocation details
- `get-distribution` - View distribution record
- `get-beneficiary-aid` - Check beneficiary history

## Data Privacy

While blockchain provides transparency, beneficiary data should be handled carefully:
- Use hashed identifiers for beneficiaries
- Store sensitive data off-chain
- Only record verification proofs on-chain

## License

MIT License

## Contributing

Contributions welcome! Please follow Clarity best practices and include tests.

## Contact

For questions or support, please open an issue in the repository.
