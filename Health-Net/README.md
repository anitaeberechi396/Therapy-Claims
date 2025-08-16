# MediChain: Decentralized Healthcare Claims & Payment Automation System

A comprehensive blockchain-based platform built on Stacks for automating healthcare insurance claims, managing provider-patient relationships, and facilitating transparent payment processing between patients, healthcare providers, and insurance companies.

## Overview

MediChain eliminates intermediaries and reduces administrative overhead in healthcare claim processing through smart contract automation. The system provides transparent, immutable records of all transactions while maintaining patient privacy and ensuring secure payments.

## Core Features

### Multi-Party Management
- **Patient Registration**: Comprehensive patient profiles with insurance policy tracking
- **Healthcare Provider Network**: Verified provider registry with credential validation
- **Insurance Company Integration**: Multi-insurer support with customizable coverage types
- **Administrative Controls**: Role-based access control with emergency fund management

### Claims Processing Automation
- **Automated Claim Submission**: Direct provider-to-system claim filing
- **Multi-Stage Verification**: Provider verification, coverage validation, and administrative review
- **Expiration Management**: Time-limited claim processing to prevent fraud
- **Comprehensive Status Tracking**: Real-time claim status updates

### Payment Infrastructure
- **Direct Blockchain Payments**: STX-based payment execution
- **Emergency Fund Support**: Backup payment system for critical situations
- **Transaction Transparency**: Complete payment audit trail
- **Coverage Utilization Tracking**: Real-time coverage balance management

## System Architecture

### Data Structures

**Patient Registry**
- Unique patient identifiers with wallet mapping
- Insurance policy numbers and coverage limits
- Utilization tracking and account status management

**Provider Network**
- Medical license verification system
- Specialty classification and verification status
- Direct wallet-to-provider ID mapping

**Claims Management**
- Comprehensive claim lifecycle tracking
- Automatic expiration handling
- Approval/rejection workflow with detailed reasoning

**Payment Processing**
- Multi-source payment execution (insurance/emergency fund)
- Transaction status monitoring
- Payment category classification

## Installation and Deployment

### Prerequisites
- Stacks blockchain environment
- Clarity smart contract deployment tools
- Administrative wallet with sufficient STX balance

### Deployment Steps

1. **Deploy Contract**
   ```bash
   clarity-cli deploy medichain-contract.clar
   ```

2. **Initialize System Administrator**
   - The deploying wallet automatically becomes the system administrator
   - Grant additional administrative privileges as needed

3. **Configure Emergency Fund** (Optional)
   ```clarity
   (contribute-to-emergency-fund)
   ```

## Usage Guide

### For System Administrators

**Grant Administrative Access**
```clarity
(grant-administrative-privileges .new-admin-wallet)
```

**Register Insurance Companies**
```clarity
(register-insurance-company "INS001" "ABC Insurance Co" (list "general" "dental" "vision"))
```

**Verify Healthcare Providers**
```clarity
(verify-healthcare-provider-credentials u1)
```

### For Patients

**Register as Patient**
```clarity
(register-new-patient "John Smith" "POL123456" u50000)
```

**Check Coverage Balance**
```clarity
(calculate-remaining-patient-coverage u1)
```

### For Healthcare Providers

**Register as Provider**
```clarity
(register-healthcare-provider "ABC Medical Center" "LIC789012" "cardiology")
```

**Submit Insurance Claim**
```clarity
(submit-insurance-claim u1 u1 "INS001" "Cardiac consultation" u2500)
```

### For Insurance Companies

**Process Claims**
```clarity
(process-submitted-claim u1 true (some u2500) none)
```

**Execute Approved Payments**
```clarity
(execute-authorized-payment u1)
```

## API Reference

### Administrative Functions

| Function | Description | Access Level |
|----------|-------------|--------------|
| `grant-administrative-privileges` | Grant admin access to wallet | Owner Only |
| `revoke-administrative-privileges` | Remove admin access | Owner Only |
| `toggle-system-operational-status` | Enable/disable system | Owner Only |
| `contribute-to-emergency-fund` | Add funds to emergency pool | Admin |

### Registration Functions

| Function | Description | Access Level |
|----------|-------------|--------------|
| `register-new-patient` | Register patient account | Public |
| `register-healthcare-provider` | Register provider account | Public |
| `register-insurance-company` | Register insurance company | Admin |
| `update-patient-coverage-limits` | Modify coverage limits | Admin |

### Claims Processing

| Function | Description | Access Level |
|----------|-------------|--------------|
| `submit-insurance-claim` | Submit new claim | Verified Providers |
| `process-submitted-claim` | Approve/reject claims | Admin |
| `execute-authorized-payment` | Execute approved payments | Insurance Companies |
| `execute-emergency-fund-payment` | Emergency fund payment | Admin |

### Query Functions

| Function | Description | Return Type |
|----------|-------------|-------------|
| `get-patient-account-details` | Patient information | Patient Record |
| `get-healthcare-provider-details` | Provider information | Provider Record |
| `get-insurance-claim-details` | Claim information | Claim Record |
| `get-payment-transaction-details` | Payment information | Payment Record |
| `get-comprehensive-system-statistics` | System overview | Statistics Object |

## Error Handling

The system includes comprehensive error handling with specific error codes:

- **ERR-OWNER-ONLY (100)**: Owner-only function access denied
- **ERR-RESOURCE-NOT-FOUND (101)**: Requested resource does not exist
- **ERR-RESOURCE-ALREADY-EXISTS (102)**: Resource already registered
- **ERR-INSUFFICIENT-BALANCE (103)**: Insufficient wallet balance
- **ERR-UNAUTHORIZED-ACCESS (105)**: Access denied for operation
- **ERR-CLAIM-EXPIRED (107)**: Claim processing deadline exceeded
- **ERR-COVERAGE-LIMIT-EXCEEDED (109)**: Patient coverage insufficient
- **ERR-PROVIDER-NOT-VERIFIED (110)**: Unverified provider submission

## Security Features

### Access Control
- Role-based permissions (Owner, Admin, Provider, Patient, Insurance)
- Wallet-based authentication
- Function-level authorization checks

### Data Validation
- Input sanitization for all user inputs
- String length validation
- Amount validation for financial transactions
- Principal address validation

### Financial Security
- Coverage limit enforcement
- Emergency fund depletion protection
- Transaction execution validation
- Payment status tracking

## System Limitations

### Current Constraints
- Maximum string length: 100 characters
- Maximum coverage types per insurer: 10
- Claims expire after 144 blocks (approximately 24 hours)
- Single claim processing per transaction

## Governance and Compliance

### Administrative Oversight
- Multi-level administrative access control
- System operational status management
- Emergency fund oversight
- Provider verification processes

### Audit Trail
- Immutable transaction records
- Comprehensive claim lifecycle tracking
- Payment execution documentation
- Administrative action logging

## Support and Maintenance

### System Monitoring
Use `get-comprehensive-system-statistics` to monitor:
- Total registered participants
- Claim processing volumes
- Emergency fund balance
- System operational status