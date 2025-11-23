# StacksPay

**Decentralized payment request protocol built on Stacks blockchain**

StacksPay enables individuals, businesses, and service providers to issue and manage payment requests with Bitcoin-secured smart contracts. Experience fast settlement times with the reliability and decentralization of Bitcoin through Stacks Layer 2.

## 🚀 Features

- **Issue Payment Requests**: Create customizable payment requests with amounts, memos, and deadlines
- **Lightning-Fast Settlement**: Benefit from Stacks L2 transaction speed with Bitcoin's security model
- **Trustless Execution**: Automated payment verification and fund transfers via smart contracts
- **Designated Payers**: Optional payer assignment for business-to-business transactions
- **Request Tracking**: Monitor open, completed, and voided payment requests
- **Deadline Management**: Automatic enforcement and extension capabilities for payment timelines
- **Void Support**: Payees can void unfulfilled requests as needed

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development toolkit
- [Node.js](https://nodejs.org/) (v16+)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment

## 🛠️ Installation

```bash
# Clone the repository
git clone https://github.com/GiftNM/stackspay.git
cd stackspay

# Verify Clarinet installation
clarinet --version
```

## 🧪 Testing

```bash
# Run test suite
clarinet test

# Validate contract syntax
clarinet check

# Interactive testing console
clarinet console
```

## 📝 Smart Contract Functions

### Public Functions

#### `issue-payment-request`
Issue a new payment request with specified parameters.

```clarity
(contract-call? .stackspay issue-payment-request 
  u5000000  ;; total in microSTX (5 STX = 5,000,000 microSTX)
  "Consulting services - Phase 1"  ;; memo
  u1500  ;; deadline (block height)
  (some 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM))  ;; optional designated payer
```

#### `settle-payment-request`
Settle an open payment request by transferring STX to the payee.

```clarity
(contract-call? .stackspay settle-payment-request u1)  ;; request-id
```

#### `void-payment-request`
Void an open payment request (payee only).

```clarity
(contract-call? .stackspay void-payment-request u1)  ;; request-id
```

#### `extend-payment-deadline`
Extend the deadline of an open payment request (payee only).

```clarity
(contract-call? .stackspay extend-payment-deadline u1 u2500)  ;; request-id, new-deadline
```

### Read-Only Functions

#### `fetch-payment-request`
Retrieve payment request details by ID.

```clarity
(contract-call? .stackspay fetch-payment-request u1)
```

#### `check-if-completed`
Verify if a payment request has been completed.

```clarity
(contract-call? .stackspay check-if-completed u1)
```

#### `check-if-overdue`
Check if a payment request has exceeded its deadline.

```clarity
(contract-call? .stackspay check-if-overdue u1)
```

## 🏗️ Architecture

StacksPay consists of three core layers:

1. **Smart Contract Layer** (`stackspay.clar`) - On-chain payment logic
2. **Frontend Application** (Roadmap) - User-friendly interface built with React
3. **Backend Services** (Roadmap) - Notification and analytics infrastructure

### Data Model

Each payment request contains:
- Payee address (principal)
- Optional designated payer address (principal)
- Total amount in microSTX (uint)
- Memo/description (string)
- State (open/completed/voided)
- Issuance timestamp
- Payment deadline
- Settlement details (timestamp, settler)

## 🌐 Deployment

### Testnet Deployment

```bash
# Generate testnet deployment plan
clarinet deployments generate --testnet

# Execute deployment
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Generate mainnet deployment plan
clarinet deployments generate --mainnet

# Execute deployment (requires sufficient STX for transaction fees)
clarinet deployments apply --mainnet
```

## 💡 Use Cases

- **Freelancers & Consultants**: Request payment for completed work with clear terms
- **Online Merchants**: Generate payment links for e-commerce transactions
- **Service Providers**: Manage subscription-style recurring payment workflows
- **B2B Transactions**: Streamline business payments with transparent on-chain records
- **Cross-Border Payments**: Accept global payments without traditional banking infrastructure
- **Rental Payments**: Landlords can issue monthly rent payment requests

## 🔐 Security

- Payments processed through audited Clarity smart contracts
- Atomic STX transfers eliminate custodial risk
- Authorization controls restrict request modifications to authorized parties only
- Deadline enforcement prevents processing of expired requests
- All state transitions validated on-chain

## 🗺️ Roadmap

- [x] Core smart contract implementation
- [ ] React-based web application
- [ ] Email/SMS notifications for payment events
- [ ] Customizable payment request templates
- [ ] Multi-currency conversion displays
- [ ] sBTC integration for native Bitcoin settlements
- [ ] Mobile applications (iOS/Android)
- [ ] REST API for third-party integrations
- [ ] Recurring payment request automation
- [ ] Business analytics dashboard
- [ ] Multi-signature request support
- [ ] Payment splitting functionality
