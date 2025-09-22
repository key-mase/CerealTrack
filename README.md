# CerealTrack

CerealTrack is a supply chain tracking smart contract for grain and cereal crop origin verification built on the Stacks blockchain using Clarity smart contract language.

## Overview

CerealTrack provides end-to-end traceability for grain and cereal crops throughout the supply chain, from farm to consumer. The system ensures transparency, authenticity, and quality verification at each stage of the supply chain process.

## Features

- **Complete Supply Chain Tracking**: Track batches through all stages (Farm → Processing → Distribution → Retail → Consumer)
- **Origin Verification**: Verify the authenticity and origin of grain batches
- **Quality Control**: Authorized verifiers can perform quality checks and scoring (1-100 scale)
- **Ownership Management**: Secure transfer of batch ownership between supply chain participants
- **Event Logging**: Comprehensive logging of all supply chain events with timestamps and locations
- **Authorization System**: Role-based access control for verifiers and quality checkers
- **Immutable Records**: All data stored on the Stacks blockchain for transparency and immutability

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity v2
- **Contract Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

## Supply Chain Stages

1. **Farm (Stage 1)**: Initial batch registration at the farm
2. **Processing (Stage 2)**: Processing facilities and mills
3. **Distribution (Stage 3)**: Distribution centers and logistics
4. **Retail (Stage 4)**: Retail stores and markets
5. **Consumer (Stage 5)**: Final consumer delivery

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development toolkit
- Node.js (v16 or higher)
- npm or yarn

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CerealTrack
```

2. Navigate to the contract directory:
```bash
cd CerealTrack_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

5. Run tests with coverage:
```bash
npm run test:report
```

## Usage Examples

### Register a New Batch

```clarity
;; Register a new batch of wheat from a farm
(register-batch
    "Wheat"
    "Green Valley Farm, Iowa"
    'SP1234567890ABCDEF
    u1640995200
    u1000
    "Green Valley Farm Warehouse")
```

### Transfer Batch Ownership

```clarity
;; Transfer batch from farm to processing facility
(transfer-batch
    u1
    'SP2345678901BCDEFG
    u2
    "Mill Processing Center, Chicago"
    "Transferred to processing facility for milling")
```

### Add Quality Check

```clarity
;; Add quality assessment (only authorized verifiers)
(add-quality-check
    u1
    u85
    "Processing Quality Lab"
    "Grade A wheat, moisture content 12%, protein 14%")
```

### Verify Batch

```clarity
;; Mark batch as verified (only authorized verifiers)
(verify-batch u1)
```

## Contract Functions

### Public Functions

#### `register-batch`
Registers a new batch of grain/cereal in the system.

**Parameters:**
- `crop-type` (string-ascii 50): Type of crop (e.g., "Wheat", "Corn", "Rice")
- `origin-farm` (string-ascii 100): Farm name and location
- `farmer-address` (principal): Stacks address of the farmer
- `harvest-date` (uint): Harvest timestamp
- `quantity-kg` (uint): Quantity in kilograms
- `initial-location` (string-ascii 100): Initial storage location

**Returns:** Batch ID (uint)

#### `transfer-batch`
Transfers batch ownership and advances supply chain stage.

**Parameters:**
- `batch-id` (uint): Unique batch identifier
- `new-owner` (principal): New owner's Stacks address
- `new-stage` (uint): New supply chain stage (1-5)
- `location` (string-ascii 100): Current location
- `notes` (string-ascii 200): Transfer notes

**Returns:** Boolean success indicator

#### `add-quality-check`
Adds quality assessment to a batch (authorized verifiers only).

**Parameters:**
- `batch-id` (uint): Batch identifier
- `quality-score` (uint): Quality score (1-100)
- `location` (string-ascii 100): Assessment location
- `notes` (string-ascii 200): Quality notes

**Returns:** Boolean success indicator

#### `verify-batch`
Marks a batch as verified (authorized verifiers only).

**Parameters:**
- `batch-id` (uint): Batch identifier

**Returns:** Boolean success indicator

#### `set-verifier-authorization`
Authorizes or deauthorizes verifiers (contract owner only).

**Parameters:**
- `verifier` (principal): Verifier's Stacks address
- `authorized` (bool): Authorization status

**Returns:** Boolean success indicator

### Read-Only Functions

#### `get-batch`
Retrieves complete batch information.

#### `get-supply-chain-event`
Gets specific supply chain event details.

#### `get-batch-event-count`
Returns the number of events for a batch.

#### `is-verifier-authorized`
Checks if an address is an authorized verifier.

#### `get-next-batch-id`
Returns the next available batch ID.

#### `verify-batch-origin`
Verifies batch origin and authenticity information.

#### `get-supply-chain-summary`
Returns a summary of batch supply chain status.

## Data Structures

### Batch Record
```clarity
{
    crop-type: (string-ascii 50),
    origin-farm: (string-ascii 100),
    farmer-address: principal,
    current-owner: principal,
    current-stage: uint,
    harvest-date: uint,
    quality-score: uint,
    quantity-kg: uint,
    created-at: uint,
    is-verified: bool
}
```

### Supply Chain Event
```clarity
{
    stage: uint,
    handler: principal,
    location: (string-ascii 100),
    timestamp: uint,
    notes: (string-ascii 200),
    quality-check: (optional uint)
}
```

## Error Codes

- `u100`: Unauthorized operation
- `u101`: Batch not found
- `u102`: Invalid ownership
- `u103`: Batch already exists
- `u104`: Invalid stage transition
- `u105`: Invalid quality score (must be 1-100)

## Deployment Guide

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --devnet
clarinet deployments apply --devnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Review and test thoroughly on testnet
3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control
- Only current batch owners can transfer ownership
- Only authorized verifiers can perform quality checks and batch verification
- Only the contract owner can authorize/deauthorize verifiers
- All ownership changes are tracked and immutable

### Data Validation
- All input parameters are validated for proper format and constraints
- Quality scores must be between 1-100
- Supply chain stages can only advance forward (no regression)
- Batch quantities must be greater than zero

### Best Practices
- Always verify batch ownership before operations
- Use authorized verifiers for quality assessments
- Maintain detailed notes for all supply chain events
- Regularly audit verifier authorizations
- Implement proper key management for all participants

## Testing

The project includes comprehensive test suites using Vitest and the Clarinet SDK.

Run all tests:
```bash
npm test
```

Run tests with coverage and cost analysis:
```bash
npm run test:report
```

Watch mode for development:
```bash
npm run test:watch
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

ISC License

## Support

For technical support or questions about implementation, please open an issue in the repository.