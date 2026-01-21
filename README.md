# GenomicNutrition

Personalized nutrition protocol minting derivatives tied to genetic diet optimization, metabolic profiling technology, and individualized wellness food innovation advancement.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage](#usage)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

GenomicNutrition is a Stacks blockchain smart contract that enables users to create, manage, and trade personalized nutrition derivatives based on their genetic profiles. The protocol combines genetic data hashing, metabolic scoring, and wellness tracking to create a comprehensive on-chain nutrition optimization system.

The contract implements a dual-token model:
- **Nutrition Derivative NFTs**: Unique tokens representing personalized nutrition plans tied to genetic profiles
- **Wellness Tokens (FT)**: Fungible reward tokens earned through profile registration and verification

## Features

### Genetic Profile Management
- Register genetic profiles with secure 32-byte hash storage
- Store metabolic scores (1-100 scale) and diet type preferences
- Profile verification system through authorized verifiers
- Update metabolic data and diet preferences over time

### Nutrition Derivative NFTs
- Mint personalized nutrition derivative NFTs linked to verified genetic profiles
- Store nutrition plans with optimization levels (1-10 scale)
- Automatic wellness score calculation based on metabolic data
- Transfer derivatives between users with verified profiles

### Wellness Token Rewards
- Earn 100 wellness tokens upon initial profile registration
- Receive 50 wellness tokens when profile is verified
- Transfer wellness tokens between users
- Track lifetime rewards and statistics

### Access Control
- Contract owner administrative functions
- Authorized verifier system for genetic profile validation
- Protocol pause mechanism for emergency situations

### Statistics and Tracking
- Total registered profiles counter
- Total derivatives minted tracker
- Per-user wellness statistics (derivatives owned, rewards earned, verifications)
- Calculated wellness scores combining metabolic data and derivative count

## Technical Specifications

| Specification | Value |
|---------------|-------|
| Blockchain | Stacks |
| Language | Clarity (Version 3) |
| Contract Version | 1.0.0 |
| NFT Standard | SIP-009 Compatible |
| FT Standard | SIP-010 Compatible |

### Token Definitions

| Token Type | Name | Description |
|------------|------|-------------|
| NFT | `nutrition-derivative` | Non-fungible token representing personalized nutrition plans |
| FT | `wellness-token` | Fungible token for wellness rewards |

### Protocol Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `INITIAL_WELLNESS_REWARD` | 100 | Tokens awarded on profile registration |
| `VERIFICATION_REWARD` | 50 | Tokens awarded on profile verification |
| `MAX_METABOLIC_SCORE` | 100 | Maximum allowed metabolic score |
| `MIN_METABOLIC_SCORE` | 1 | Minimum allowed metabolic score |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `ERR_NOT_AUTHORIZED` | Caller lacks required permissions |
| u101 | `ERR_INVALID_PROFILE` | Profile data is invalid |
| u102 | `ERR_PROFILE_EXISTS` | Profile already registered for user |
| u103 | `ERR_PROFILE_NOT_FOUND` | No profile found for user |
| u104 | `ERR_DERIVATIVE_NOT_FOUND` | Derivative ID does not exist |
| u105 | `ERR_INVALID_METABOLIC_SCORE` | Score outside valid range (1-100) |
| u106 | `ERR_INSUFFICIENT_BALANCE` | Insufficient token balance |
| u107 | `ERR_TRANSFER_FAILED` | Token transfer operation failed |
| u108 | `ERR_INVALID_GENETIC_HASH` | Empty or invalid genetic hash |
| u109 | `ERR_ALREADY_VERIFIED` | Profile already verified |
| u110 | `ERR_NOT_VERIFIED` | Profile requires verification |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v1.0.0 or higher)
- [Node.js](https://nodejs.org/) (v16 or higher) for testing utilities
- [Stacks CLI](https://docs.stacks.co/docs/cli) for deployment

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/GenomicNutrition.git
cd GenomicNutrition
```

2. Navigate to the contract directory:
```bash
cd GenomicNutrition_contract
```

3. Install dependencies and verify setup:
```bash
clarinet check
```

4. Run the test suite:
```bash
clarinet test
```

5. Launch the local development console:
```bash
clarinet console
```

## Usage

### Basic Workflow

1. **Register a Genetic Profile**
```clarity
(contract-call? .GenomicNutrition register-genetic-profile
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
    u75
    "ketogenic")
```

2. **Get Verified by an Authorized Verifier**
```clarity
;; Verifier calls this function
(contract-call? .GenomicNutrition verify-genetic-profile 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

3. **Mint a Nutrition Derivative NFT**
```clarity
(contract-call? .GenomicNutrition mint-nutrition-derivative
    "High-protein meal plan with omega-3 supplementation"
    u8)
```

4. **Transfer Derivatives**
```clarity
(contract-call? .GenomicNutrition transfer-derivative
    u1
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

5. **Check Wellness Balance**
```clarity
(contract-call? .GenomicNutrition get-wellness-balance tx-sender)
```

### Console Examples

```clarity
;; In clarinet console

;; Register a new profile
(contract-call? .GenomicNutrition register-genetic-profile
    0xdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeef
    u85
    "mediterranean")

;; Check your profile
(contract-call? .GenomicNutrition get-genetic-profile tx-sender)

;; View total registered profiles
(contract-call? .GenomicNutrition get-total-profiles)

;; Calculate wellness score
(contract-call? .GenomicNutrition calculate-wellness-score tx-sender)
```

## Contract Functions

### Public Functions

#### Profile Management

| Function | Parameters | Description |
|----------|------------|-------------|
| `register-genetic-profile` | `genetic-hash (buff 32)`, `metabolic-score uint`, `diet-type (string-ascii 50)` | Register a new genetic profile and receive initial wellness tokens |
| `update-metabolic-data` | `new-metabolic-score uint`, `new-diet-type (string-ascii 50)` | Update existing profile with new metabolic data |
| `verify-genetic-profile` | `user principal` | Verify a user's genetic profile (authorized verifiers only) |

#### Derivative Operations

| Function | Parameters | Description |
|----------|------------|-------------|
| `mint-nutrition-derivative` | `nutrition-plan (string-ascii 100)`, `optimization-level uint` | Mint a new nutrition derivative NFT (requires verified profile) |
| `transfer-derivative` | `derivative-id uint`, `recipient principal` | Transfer derivative to another user with a registered profile |

#### Token Operations

| Function | Parameters | Description |
|----------|------------|-------------|
| `transfer-wellness-tokens` | `amount uint`, `recipient principal` | Transfer wellness tokens to another user |

#### Administrative Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `add-verifier` | `verifier principal` | Add an authorized profile verifier (owner only) |
| `remove-verifier` | `verifier principal` | Remove an authorized verifier (owner only) |
| `set-protocol-paused` | `paused bool` | Pause or unpause the protocol (owner only) |

### Read-Only Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `get-genetic-profile` | `user principal` | `optional tuple` | Retrieve genetic profile data |
| `get-derivative-info` | `derivative-id uint` | `optional tuple` | Get derivative metadata |
| `get-total-profiles` | none | `uint` | Total registered profiles count |
| `get-total-derivatives` | none | `uint` | Total derivatives minted count |
| `is-profile-verified` | `user principal` | `bool` | Check if profile is verified |
| `get-wellness-balance` | `user principal` | `uint` | Get user's wellness token balance |
| `get-wellness-stats` | `user principal` | `optional tuple` | Get user's wellness statistics |
| `is-verifier` | `address principal` | `bool` | Check if address is authorized verifier |
| `is-protocol-paused` | none | `bool` | Check protocol pause state |
| `get-derivative-owner` | `derivative-id uint` | `optional principal` | Get NFT owner |
| `calculate-wellness-score` | `user principal` | `response uint` | Calculate comprehensive wellness score |

## Deployment Guide

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Apply the deployment:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Generate mainnet deployment:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Execute deployment with your mainnet wallet:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Setup

1. **Add Initial Verifiers**: The contract owner should add trusted verifiers immediately after deployment:
```clarity
(contract-call? .GenomicNutrition add-verifier 'VERIFIER_ADDRESS_HERE)
```

2. **Test Core Functions**: Verify all functions work correctly on the deployed contract

3. **Monitor Protocol**: Keep track of registered profiles and derivative minting activity

## Security Notes

### Access Control
- Only the contract deployer (CONTRACT_OWNER) can add/remove verifiers and pause the protocol
- Profile verification requires authorization through the `authorized-verifiers` map
- Derivative minting requires a verified genetic profile

### Data Validation
- Metabolic scores are validated to be within the 1-100 range
- Genetic hashes must be non-empty (32-byte buffer)
- Optimization levels are restricted to 1-10 for derivative minting

### Protocol Safety
- Emergency pause mechanism allows the owner to halt all profile registration and derivative minting
- Transfer operations validate ownership before execution
- Recipient validation ensures only users with registered profiles can receive derivatives

### Recommended Practices
- Store genetic hash values off-chain with only the hash reference on-chain for privacy
- Implement a multi-sig wallet as the contract owner for production deployments
- Regularly audit verifier addresses and remove inactive or compromised verifiers
- Consider implementing time-locks for sensitive administrative functions

### Known Limitations
- Genetic hashes are stored as-is without encryption; ensure hashing occurs client-side
- No built-in royalty mechanism for derivative transfers
- Wellness token supply is uncapped; consider implementing supply limits for economic sustainability

## Data Structures

### Genetic Profile
```clarity
{
    genetic-hash: (buff 32),      ;; Hashed genetic data reference
    metabolic-score: uint,         ;; Score from 1-100
    diet-type: (string-ascii 50),  ;; Diet preference string
    created-at: uint,              ;; Block height at creation
    last-updated: uint,            ;; Block height of last update
    is-verified: bool              ;; Verification status
}
```

### Derivative Metadata
```clarity
{
    owner: principal,                  ;; Current owner
    genetic-hash: (buff 32),           ;; Associated genetic hash
    nutrition-plan: (string-ascii 100), ;; Plan description
    optimization-level: uint,          ;; Level 1-10
    created-at: uint,                  ;; Block height at creation
    wellness-score: uint               ;; Calculated score
}
```

### Wellness Stats
```clarity
{
    total-derivatives: uint,      ;; Total derivatives owned
    total-rewards-earned: uint,   ;; Lifetime wellness tokens earned
    verification-count: uint      ;; Verifications performed (for verifiers)
}
```

## License

This project is licensed under the MIT License. See the LICENSE file for details.

---

Built on the Stacks blockchain with Clarity smart contracts.
