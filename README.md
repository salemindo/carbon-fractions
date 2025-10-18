# Carbon Fractions

A Clarity smart contract for the Stacks blockchain enabling fractional ownership and trading of high-value carbon offset projects. This contract allows users to tokenize carbon offset initiatives, creating liquid markets for environmental assets while maintaining transparency and verifiable ownership.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Data Structures](#data-structures)
- [Error Codes](#error-codes)
- [Deployment Guide](#deployment-guide)
- [Security Considerations](#security-considerations)
- [Testing](#testing)
- [License](#license)

## Overview

Carbon Fractions democratizes access to carbon offset projects by enabling fractional ownership through blockchain technology. Project creators can tokenize their carbon offset initiatives, while investors can purchase and trade fractions of these projects on a decentralized marketplace. Each fraction represents a proportional share of the total carbon offset and ownership rights.

### Key Benefits

- **Liquidity**: Transform illiquid carbon offset projects into tradeable digital assets
- **Accessibility**: Lower barriers to entry for carbon offset investments
- **Transparency**: All ownership and transactions recorded on-chain
- **Verification**: Built-in verification system for project authenticity
- **Standard Compliance**: Implements SIP-010 fungible token standard

## Features

### 1. SIP-010 Fungible Token

The contract implements the SIP-010 standard for fungible tokens, ensuring compatibility with Stacks ecosystem wallets and exchanges.

- **Token Name**: Carbon Fractions
- **Token Symbol**: CFRX
- **Decimals**: 0 (whole fractions only)
- **Standard Functions**: transfer, get-balance, get-total-supply, get-name, get-symbol, get-decimals, get-token-uri

### 2. Carbon Project Management

Create and manage carbon offset projects with comprehensive metadata tracking:

- Project name and detailed description
- Total carbon tons offset by the project
- Geographic location
- Total fractions and availability
- Price per fraction
- Verification status (requires contract owner approval)
- Active/inactive status toggle
- Creation timestamp

### 3. Fractional Ownership System

- Automatic token minting when projects are created
- Per-project holdings tracking for each user
- Full ownership transparency and auditability
- Direct peer-to-peer fraction transfers

### 4. Decentralized Marketplace

A built-in marketplace for trading carbon fractions:

- **Create Listings**: Fraction holders can list their tokens for sale at custom prices
- **Buy Listings**: Purchase fractions with automatic STX payment and token transfer
- **Partial Purchases**: Buy any amount up to the listed quantity
- **Cancel Listings**: Sellers can cancel active listings anytime
- **Auto-Close**: Listings automatically close when fully purchased
- **Safety Checks**: Prevents self-trading and ensures sufficient balances

### 5. Verification System

Two-tier security model:

- **Contract Owner Verification**: Projects must be verified before marketplace trading
- **Project Owner Control**: Project creators can activate/deactivate their projects

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Epoch**: Latest
- **Token Standard**: SIP-010 (Fungible Token)
- **Token Supply**: Dynamic (minted per project)
- **Name Character Limit**: 100 ASCII characters
- **Description Limit**: 500 UTF-8 characters
- **Location Limit**: 100 ASCII characters

### Architecture

```
carbon-fractions.clar
├── Token Definition (SIP-010)
├── Data Storage
│   ├── Projects Map
│   ├── Holdings Map
│   └── Listings Map
├── Administrative Functions
│   ├── Project Creation
│   ├── Project Verification
│   └── Status Management
├── Marketplace Functions
│   ├── Listing Management
│   ├── Trading Logic
│   └── Direct Transfers
└── Read-Only Functions
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher
- [npm](https://www.npmjs.com/) v8 or higher

### Setup

1. Clone the repository:
```bash
git clone https://github.com/yourusername/carbon-fractions.git
cd carbon-fractions
```

2. Navigate to the contract directory:
```bash
cd carbon-fractions_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

## Usage Examples

### Creating a Carbon Offset Project

```clarity
(contract-call? .carbon-fractions create-project
    "Amazon Rainforest Conservation"
    u"A comprehensive initiative to protect 10,000 hectares of pristine Amazon rainforest, preventing deforestation and preserving biodiversity while offsetting carbon emissions."
    u1000          ;; Total fractions: 1000
    u100           ;; Price per fraction: 100 STX
    u5000          ;; Carbon offset: 5000 tons CO2
    "Brazil, Amazon Basin"
)
```

**Returns**: Project ID (uint)

### Verifying a Project (Contract Owner Only)

```clarity
(contract-call? .carbon-fractions verify-project u1)
```

**Returns**: (ok true)

### Listing Fractions for Sale

```clarity
(contract-call? .carbon-fractions create-listing
    u1             ;; Project ID
    u100           ;; Fractions to sell: 100
    u120           ;; Price per fraction: 120 STX
)
```

**Returns**: Listing ID (uint)

### Purchasing Fractions from Marketplace

```clarity
(contract-call? .carbon-fractions buy-listing
    u1             ;; Listing ID
    u50            ;; Fractions to buy: 50
)
;; Total cost: 50 * 120 = 6000 STX
```

**Returns**: (ok true)

**Effects**:
- 6000 STX transferred from buyer to seller
- 50 CFRX tokens transferred from seller to buyer
- Holdings maps updated for both parties
- Listing updated or closed

### Direct Fraction Transfer

```clarity
(contract-call? .carbon-fractions transfer-fractions
    u1                                    ;; Project ID
    u25                                   ;; Amount: 25 fractions
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; Recipient
)
```

**Returns**: (ok true)

### Canceling a Listing

```clarity
(contract-call? .carbon-fractions cancel-listing u1)
```

**Returns**: (ok true)

### Querying Project Information

```clarity
(contract-call? .carbon-fractions get-project u1)
```

**Returns**: Project details (optional)

```clarity
(some {
    name: "Amazon Rainforest Conservation",
    description: u"A comprehensive initiative...",
    total-fractions: u1000,
    fractions-available: u900,
    price-per-fraction: u100,
    owner: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM,
    verified: true,
    active: true,
    carbon-tons: u5000,
    location: "Brazil, Amazon Basin",
    created-at: u12345
})
```

### Checking User Holdings

```clarity
(contract-call? .carbon-fractions get-holdings u1 tx-sender)
```

**Returns**: Holdings data

```clarity
{
    fractions: u100
}
```

### Getting Token Balance

```clarity
(contract-call? .carbon-fractions get-balance tx-sender)
```

**Returns**: (ok u100)

## Contract Functions

### Public Functions

#### Project Management

**`create-project`**
```clarity
(define-public (create-project
    (name (string-ascii 100))
    (description (string-utf8 500))
    (total-fractions uint)
    (price-per-fraction uint)
    (carbon-tons uint)
    (location (string-ascii 100)))
)
```
Creates a new carbon offset project and mints corresponding fraction tokens.

**Parameters**:
- `name`: Project name (max 100 ASCII characters)
- `description`: Project description (max 500 UTF-8 characters)
- `total-fractions`: Total number of fractions to create
- `price-per-fraction`: Initial price per fraction in STX
- `carbon-tons`: Total carbon tons offset by project
- `location`: Geographic location (max 100 ASCII characters)

**Returns**: Project ID (uint)

**Requirements**:
- All numeric values must be greater than 0

---

**`verify-project`**
```clarity
(define-public (verify-project (project-id uint)))
```
Verifies a project, enabling marketplace trading. Contract owner only.

**Parameters**:
- `project-id`: ID of the project to verify

**Returns**: (ok true)

**Authorization**: Contract owner only

---

**`toggle-project-status`**
```clarity
(define-public (toggle-project-status (project-id uint)))
```
Toggles a project between active and inactive states. Project owner only.

**Parameters**:
- `project-id`: ID of the project

**Returns**: (ok true)

**Authorization**: Project owner only

---

#### Marketplace Functions

**`create-listing`**
```clarity
(define-public (create-listing
    (project-id uint)
    (fractions-amount uint)
    (price-per-fraction uint))
)
```
Creates a marketplace listing to sell fractions.

**Parameters**:
- `project-id`: Project ID
- `fractions-amount`: Number of fractions to sell
- `price-per-fraction`: Asking price per fraction in STX

**Returns**: Listing ID (uint)

**Requirements**:
- Project must be verified
- Project must be active
- Caller must own sufficient fractions
- Amount and price must be greater than 0

---

**`buy-listing`**
```clarity
(define-public (buy-listing (listing-id uint) (fractions-to-buy uint)))
```
Purchases fractions from an active marketplace listing.

**Parameters**:
- `listing-id`: ID of the listing
- `fractions-to-buy`: Number of fractions to purchase

**Returns**: (ok true)

**Requirements**:
- Listing must be active
- Buyer cannot be the seller
- Requested amount must not exceed listing quantity
- Buyer must have sufficient STX
- Seller must have sufficient fractions

**Effects**:
- STX transferred from buyer to seller
- Tokens transferred from seller to buyer
- Holdings updated for both parties
- Listing updated or closed

---

**`cancel-listing`**
```clarity
(define-public (cancel-listing (listing-id uint)))
```
Cancels an active marketplace listing.

**Parameters**:
- `listing-id`: ID of the listing to cancel

**Returns**: (ok true)

**Authorization**: Listing seller only

---

**`transfer-fractions`**
```clarity
(define-public (transfer-fractions
    (project-id uint)
    (amount uint)
    (recipient principal))
)
```
Directly transfers fractions to another user (bypasses marketplace).

**Parameters**:
- `project-id`: Project ID
- `amount`: Number of fractions to transfer
- `recipient`: Recipient's principal address

**Returns**: (ok true)

**Requirements**:
- Sender must own sufficient fractions
- Amount must be greater than 0

---

#### SIP-010 Functions

**`transfer`**
```clarity
(define-public (transfer
    (amount uint)
    (sender principal)
    (recipient principal)
    (memo (optional (buff 34))))
)
```
Transfers tokens between principals with optional memo.

**Parameters**:
- `amount`: Number of tokens to transfer
- `sender`: Sender's principal
- `recipient`: Recipient's principal
- `memo`: Optional memo (max 34 bytes)

**Returns**: (ok true)

**Authorization**: Transaction sender must be the token sender

---

### Read-Only Functions

**`get-project`**
```clarity
(define-read-only (get-project (project-id uint)))
```
Returns project details by ID.

**Returns**: (optional project-data)

---

**`get-holdings`**
```clarity
(define-read-only (get-holdings (project-id uint) (holder principal)))
```
Returns user's holdings for a specific project.

**Returns**: `{ fractions: uint }` (defaults to 0 if no holdings)

---

**`get-listing`**
```clarity
(define-read-only (get-listing (listing-id uint)))
```
Returns marketplace listing details.

**Returns**: (optional listing-data)

---

**`get-project-count`**
```clarity
(define-read-only (get-project-count))
```
Returns total number of projects created.

**Returns**: uint

---

**`get-listing-count`**
```clarity
(define-read-only (get-listing-count))
```
Returns total number of listings created.

**Returns**: uint

---

**`get-contract-owner`**
```clarity
(define-read-only (get-contract-owner))
```
Returns the contract owner's principal.

**Returns**: principal

---

**`get-name`**
```clarity
(define-read-only (get-name))
```
Returns token name.

**Returns**: (ok "Carbon Fractions")

---

**`get-symbol`**
```clarity
(define-read-only (get-symbol))
```
Returns token symbol.

**Returns**: (ok "CFRX")

---

**`get-decimals`**
```clarity
(define-read-only (get-decimals))
```
Returns token decimals.

**Returns**: (ok u0)

---

**`get-balance`**
```clarity
(define-read-only (get-balance (who principal)))
```
Returns token balance of an address.

**Returns**: (ok uint)

---

**`get-total-supply`**
```clarity
(define-read-only (get-total-supply))
```
Returns total token supply across all projects.

**Returns**: (ok uint)

---

**`get-token-uri`**
```clarity
(define-read-only (get-token-uri))
```
Returns token metadata URI.

**Returns**: (ok (some u"https://carbon-fractions.io/metadata"))

## Data Structures

### Projects Map

```clarity
(define-map projects
    { project-id: uint }
    {
        name: (string-ascii 100),
        description: (string-utf8 500),
        total-fractions: uint,
        fractions-available: uint,
        price-per-fraction: uint,
        owner: principal,
        verified: bool,
        active: bool,
        carbon-tons: uint,
        location: (string-ascii 100),
        created-at: uint
    }
)
```

**Key**: `{ project-id: uint }`

**Value Fields**:
- `name`: Human-readable project name
- `description`: Detailed project description
- `total-fractions`: Total fractions created for this project
- `fractions-available`: Remaining fractions (legacy field, now tracked via holdings)
- `price-per-fraction`: Initial price set by project creator
- `owner`: Principal address of project creator
- `verified`: Whether contract owner has verified the project
- `active`: Whether the project accepts marketplace operations
- `carbon-tons`: Total carbon dioxide offset in tons
- `location`: Geographic location of the project
- `created-at`: Block height when project was created

### Project Holdings Map

```clarity
(define-map project-holdings
    { project-id: uint, holder: principal }
    { fractions: uint }
)
```

**Key**: `{ project-id: uint, holder: principal }`

**Value Fields**:
- `fractions`: Number of fractions held by the principal for this project

### Marketplace Listings Map

```clarity
(define-map marketplace-listings
    { listing-id: uint }
    {
        project-id: uint,
        seller: principal,
        fractions-amount: uint,
        price-per-fraction: uint,
        active: bool
    }
)
```

**Key**: `{ listing-id: uint }`

**Value Fields**:
- `project-id`: Associated project ID
- `seller`: Principal address of the seller
- `fractions-amount`: Number of fractions listed for sale
- `price-per-fraction`: Asking price per fraction in STX
- `active`: Whether the listing is currently active

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Operation restricted to contract owner |
| u101 | `err-not-token-owner` | Caller is not the token/project owner |
| u102 | `err-insufficient-balance` | Insufficient token balance for operation |
| u103 | `err-project-not-found` | Project ID does not exist |
| u104 | `err-project-already-exists` | Project ID already exists (unused) |
| u105 | `err-invalid-amount` | Amount must be greater than 0 |
| u106 | `err-project-not-verified` | Project has not been verified by contract owner |
| u107 | `err-listing-not-found` | Listing ID does not exist or is inactive |
| u108 | `err-cannot-buy-own-listing` | Buyer cannot purchase their own listing |
| u109 | `err-insufficient-payment` | Payment amount is insufficient (unused) |
| u110 | `err-project-inactive` | Project is not currently active |

## Deployment Guide

### Local Development with Clarinet

1. **Initialize Clarinet Console**:
```bash
cd carbon-fractions_contract
clarinet console
```

2. **Deploy Contract Locally**:
The contract is automatically deployed in the console environment.

3. **Test Contract Functions**:
```clarity
;; Create a test project
(contract-call? .carbon-fractions create-project
    "Test Project"
    u"Testing the contract"
    u100
    u10
    u500
    "Test Location"
)

;; Verify the project (as contract owner)
(contract-call? .carbon-fractions verify-project u1)

;; Check project details
(contract-call? .carbon-fractions get-project u1)
```

### Testnet Deployment

1. **Configure Testnet Settings**:
Edit `settings/Testnet.toml` with your deployment parameters.

2. **Deploy to Testnet**:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. **Verify Deployment**:
Check your deployment on the [Stacks Explorer](https://explorer.stacks.co/?chain=testnet).

### Mainnet Deployment

1. **Audit Contract**:
Ensure thorough security audits are completed before mainnet deployment.

2. **Configure Mainnet Settings**:
Edit `settings/Mainnet.toml` with production parameters.

3. **Deploy to Mainnet**:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. **Verify Contract**:
Verify the contract source code on [Stacks Explorer](https://explorer.stacks.co/).

### Post-Deployment Checklist

- [ ] Verify contract deployment on explorer
- [ ] Test all public functions
- [ ] Verify SIP-010 compliance
- [ ] Document contract address
- [ ] Create project verification process
- [ ] Set up monitoring and alerts
- [ ] Update frontend with contract address
- [ ] Announce deployment to community

## Security Considerations

### Access Controls

1. **Contract Owner Privileges**:
   - Only the contract owner (deployer) can verify projects
   - Owner address is immutable after deployment
   - Consider multi-sig solutions for production deployments

2. **Project Owner Rights**:
   - Project owners can toggle their project's active status
   - Cannot modify projects after creation
   - Cannot delete or transfer project ownership

3. **Token Holder Rights**:
   - Full control over owned fractions
   - Can list, transfer, or hold fractions
   - Cannot transfer more than owned balance

### Safety Mechanisms

1. **Balance Validation**:
   - All transfers check sufficient balance before execution
   - Atomic operations prevent partial state updates
   - Holdings tracked separately per project

2. **Marketplace Protections**:
   - Self-trading prevention (cannot buy own listings)
   - Listing validation before purchases
   - Automatic STX and token transfers reduce manual errors

3. **Project Verification**:
   - Two-tier verification system (contract owner + project status)
   - Only verified projects can be traded on marketplace
   - Inactive projects blocked from trading

4. **Input Validation**:
   - All numeric inputs must be greater than zero
   - String length limits enforced
   - Project and listing existence validated

### Known Limitations

1. **No Upgrade Path**: Contract is immutable once deployed. Plan carefully before deployment.

2. **Project Metadata Immutability**: Project details cannot be changed after creation. Ensure accuracy before creating projects.

3. **No Refund Mechanism**: Marketplace purchases are final. Buyers should verify listings carefully.

4. **Single Contract Owner**: Verification is centralized to the deployer. Consider implementing a DAO or multi-sig for production.

5. **No Fee Structure**: The contract does not implement marketplace fees. Consider forking if fee collection is needed.

### Best Practices

1. **For Project Creators**:
   - Provide accurate, verifiable information
   - Set reasonable initial pricing
   - Maintain documentation of carbon offset claims
   - Communicate with token holders regularly

2. **For Investors**:
   - Verify project legitimacy before purchasing
   - Check verification status
   - Review project details and carbon offset claims
   - Start with small positions

3. **For Contract Operators**:
   - Implement rigorous project verification processes
   - Monitor for fraudulent projects
   - Maintain transparency in verification criteria
   - Consider implementing emergency pause mechanisms in forked versions

4. **For Developers**:
   - Test thoroughly on testnet before mainnet deployment
   - Use Clarinet's analysis tools
   - Follow Clarity best practices
   - Keep dependencies updated

### Audit Recommendations

Before production deployment, conduct security audits focusing on:

- Access control mechanisms
- Arithmetic operations and overflow protection
- State consistency across maps
- Reentrancy vulnerabilities (not applicable to Clarity, but verify)
- Economic attack vectors
- Front-running possibilities

## Testing

### Running Tests

```bash
cd carbon-fractions_contract
npm test
```

### Test Coverage

Recommended test scenarios:

1. **Project Creation**:
   - Valid project creation
   - Invalid parameters (zero values, empty strings)
   - Multiple projects by same owner

2. **Project Verification**:
   - Verification by contract owner
   - Verification attempt by non-owner (should fail)
   - Verification of non-existent project (should fail)

3. **Status Toggle**:
   - Toggle by project owner
   - Toggle by non-owner (should fail)
   - Multiple toggles

4. **Marketplace Listings**:
   - Create listing for verified project
   - Create listing for unverified project (should fail)
   - Create listing without sufficient fractions (should fail)
   - Cancel listing by owner
   - Cancel listing by non-owner (should fail)

5. **Buying**:
   - Successful purchase with exact amount
   - Partial purchase
   - Purchase of own listing (should fail)
   - Purchase without sufficient STX (should fail)
   - Purchase from inactive listing (should fail)

6. **Transfers**:
   - Direct transfer between users
   - Transfer without sufficient balance (should fail)
   - Transfer of zero amount (should fail)

7. **SIP-010 Compliance**:
   - Token transfer
   - Balance queries
   - Total supply tracking
   - Metadata functions

### Manual Testing Checklist

- [ ] Create multiple projects
- [ ] Verify and unverify projects
- [ ] List fractions on marketplace
- [ ] Purchase fractions (full and partial)
- [ ] Cancel listings
- [ ] Direct transfers between accounts
- [ ] Check all read-only functions
- [ ] Verify error messages
- [ ] Test boundary conditions
- [ ] Verify STX transfers
- [ ] Confirm token balance updates

## License

This project is provided as-is for educational and demonstration purposes. Please add an appropriate license before production use.

---

**Project Repository**: https://github.com/yourusername/carbon-fractions
**Documentation**: https://carbon-fractions.io/docs
**Contact**: support@carbon-fractions.io

Built with Clarity on Stacks blockchain.
