# Carbon Fractions Smart Contract

## Overview
A Clarity smart contract for the Stacks blockchain that enables fractional ownership and trading of high-value carbon offset projects.

## Features

### 1. **Fungible Token (SIP-010 Compatible)**
- Token Name: "Carbon Fractions"
- Symbol: CFRX
- Implements standard fungible token functionality
- Zero decimals (whole fractions only)

### 2. **Project Management**
- Create carbon offset projects with detailed metadata
- Track project information:
  - Name and description
  - Total carbon tons offset
  - Location
  - Price per fraction
  - Verification status
  - Active/inactive status
- Project owners can toggle active status
- Contract owner can verify projects

### 3. **Fractional Ownership**
- Each project is divided into fractions (tokens)
- Tracks individual user holdings per project
- Automatic minting of tokens when projects are created
- Complete ownership transparency

### 4. **Marketplace Functions**

#### Create Listings
- Project holders can list fractions for sale
- Set custom price per fraction
- Only verified and active projects can be listed

#### Buy Listings
- Purchase fractions from marketplace listings
- Automatic STX payment to seller
- Automatic token transfer to buyer
- Listings auto-close when fully purchased
- Partial purchases supported

#### Cancel Listings
- Sellers can cancel their own listings at any time

#### Direct Transfers
- Transfer fractions directly between users
- Bypasses marketplace (no fees)

## Key Functions

### Public Functions

**Project Management:**
- `create-project` - Create a new carbon offset project
- `verify-project` - Verify a project (contract owner only)
- `toggle-project-status` - Activate/deactivate a project

**Trading:**
- `create-listing` - List fractions for sale
- `buy-listing` - Purchase fractions from a listing
- `cancel-listing` - Cancel your own listing
- `transfer-fractions` - Direct transfer between users

**SIP-010 Token Functions:**
- `transfer` - Transfer tokens with optional memo
- `get-name` - Returns "Carbon Fractions"
- `get-symbol` - Returns "CFRX"
- `get-decimals` - Returns 0
- `get-balance` - Get token balance of an address
- `get-total-supply` - Get total token supply
- `get-token-uri` - Get token metadata URI

### Read-Only Functions

- `get-project` - Get project details by ID
- `get-holdings` - Get user's holdings for a specific project
- `get-listing` - Get marketplace listing details
- `get-project-count` - Total number of projects created
- `get-listing-count` - Total number of listings created
- `get-contract-owner` - Get the contract owner address

## Data Structures

### Projects Map
```clarity
{
    name: string-ascii,
    description: string-utf8,
    total-fractions: uint,
    fractions-available: uint,
    price-per-fraction: uint,
    owner: principal,
    verified: bool,
    active: bool,
    carbon-tons: uint,
    location: string-ascii,
    created-at: uint
}
```

### Project Holdings Map
```clarity
{
    fractions: uint
}
```

### Marketplace Listings Map
```clarity
{
    project-id: uint,
    seller: principal,
    fractions-amount: uint,
    price-per-fraction: uint,
    active: bool
}
```

## Error Codes

- `u100` - Owner only operation
- `u101` - Not token owner
- `u102` - Insufficient balance
- `u103` - Project not found
- `u104` - Project already exists
- `u105` - Invalid amount
- `u106` - Project not verified
- `u107` - Listing not found
- `u108` - Cannot buy own listing
- `u109` - Insufficient payment
- `u110` - Project inactive

## Security Features

1. **Owner Validation** - Only project owners can manage their projects
2. **Verification System** - Projects must be verified before trading
3. **Balance Checks** - Prevents transfers exceeding holdings
4. **Active Status** - Inactive projects cannot be traded
5. **Self-Trade Prevention** - Users cannot buy their own listings
6. **Atomic Operations** - All transfers are atomic (all or nothing)

## Usage Example

### Creating a Project
```clarity
(contract-call? .carbon-fractions create-project
    "Amazon Rainforest Conservation"
    u"Protecting 10,000 hectares of rainforest"
    u1000    ;; 1000 fractions
    u100     ;; 100 STX per fraction
    u5000    ;; 5000 tons of CO2 offset
    "Brazil, Amazon"
)
```

### Listing Fractions for Sale
```clarity
(contract-call? .carbon-fractions create-listing
    u1       ;; project-id
    u100     ;; selling 100 fractions
    u120     ;; 120 STX per fraction
)
```

### Buying Fractions
```clarity
(contract-call? .carbon-fractions buy-listing
    u1       ;; listing-id
    u50      ;; buying 50 fractions
)
```

## Testing

The contract has been successfully checked with Clarinet and is ready for deployment.

To run tests:
```bash
npm install
npm test
```

## Deployment

The contract is configured for Clarity version 3 and the latest epoch on the Stacks blockchain.

Configuration file: `Clarinet.toml`
Contract path: `contracts/carbon-fractions.clar`
