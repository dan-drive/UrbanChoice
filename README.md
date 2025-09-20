# UrbanChoice

UrbanChoice is a decentralized community planning platform built on the Stacks blockchain that enables neighborhood residents to propose, vote on, and fund local development and infrastructure projects through smart contracts.

## Overview

UrbanChoice empowers communities to make democratic decisions about neighborhood improvements by providing a transparent, blockchain-based platform for project proposals, community voting, and crowdfunding. The platform uses Clarity smart contracts to ensure trust, transparency, and immutable record-keeping for all community decisions.

## Features

### Core Functionality
- **Project Proposals**: Community members can propose neighborhood development projects with detailed descriptions and funding requirements
- **Democratic Voting**: Transparent voting system with configurable voting periods and approval thresholds
- **Community Funding**: Decentralized funding mechanism allowing community members to contribute to approved projects
- **Reputation System**: Merit-based reputation tracking for active community participants
- **Project Lifecycle Management**: Complete tracking from proposal to completion

### Key Capabilities
- **Community Membership**: Join the community and build reputation through participation
- **Proposal Creation**: Submit detailed project proposals with categories and funding requests
- **Voting Mechanism**: Cast votes with anti-fraud protections (one vote per member per project)
- **Funding Tracking**: Monitor funding progress and contributor records
- **Project Status Management**: Track projects through their complete lifecycle
- **Statistics and Analytics**: Real-time project statistics including approval rates and funding progress

## Technical Specifications

### Blockchain
- **Network**: Stacks Blockchain
- **Language**: Clarity 2.0
- **Epoch**: 2.5

### Contract Parameters
- **Voting Period**: 2016 blocks (~2 weeks)
- **Minimum Votes Required**: 10 votes
- **Approval Threshold**: 60%
- **Reputation Rewards**: 1 point per vote, 10 points for project completion

### Project Categories
The contract supports various project categories including:
- Infrastructure
- Parks and Recreation
- Safety and Security
- Environmental
- Community Services
- Transportation

## Installation

### Prerequisites
- Node.js (v16 or higher)
- Clarinet CLI
- Stacks CLI (optional, for deployment)

### Setup
1. Clone the repository:
```bash
git clone <repository-url>
cd UrbanChoice
```

2. Install dependencies:
```bash
cd UrbanChoice_contract
npm install
```

3. Initialize Clarinet (if not already configured):
```bash
clarinet check
```

### Running Tests
```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

## Usage Examples

### Joining the Community
```clarity
;; Join the community platform
(contract-call? .UrbanChoice join-community)
```

### Proposing a Project
```clarity
;; Propose a new park development project
(contract-call? .UrbanChoice propose-project
  "Community Park Renovation"
  "Renovate the central park with new playground equipment, walking paths, and improved lighting for better community safety and recreation."
  "Parks and Recreation"
  u50000) ;; 50,000 micro-STX
```

### Voting on Projects
```clarity
;; Vote in favor of project #1
(contract-call? .UrbanChoice vote-on-project u1 true)

;; Vote against project #2
(contract-call? .UrbanChoice vote-on-project u2 false)
```

### Funding Approved Projects
```clarity
;; Contribute 10,000 micro-STX to project #1
(contract-call? .UrbanChoice fund-project u1 u10000)
```

## Contract Functions Documentation

### Public Functions

#### `join-community()`
Registers a new community member with initial reputation score.
- **Returns**: `(response bool uint)`

#### `propose-project(title, description, category, requested-amount)`
Creates a new project proposal for community voting.
- **Parameters**:
  - `title`: Project title (max 100 ASCII characters)
  - `description`: Project description (max 500 UTF-8 characters)
  - `category`: Project category (max 50 ASCII characters)
  - `requested-amount`: Funding amount requested (uint)
- **Returns**: `(response uint uint)` - Project ID on success

#### `vote-on-project(project-id, vote)`
Cast a vote on an active project proposal.
- **Parameters**:
  - `project-id`: ID of the project to vote on
  - `vote`: Boolean (true for yes, false for no)
- **Returns**: `(response bool uint)`

#### `finalize-voting(project-id)`
Finalizes voting period and determines project approval status.
- **Parameters**:
  - `project-id`: ID of the project to finalize
- **Returns**: `(response string-ascii uint)` - "approved" or "rejected"

#### `fund-project(project-id, amount)`
Contribute funding to an approved project.
- **Parameters**:
  - `project-id`: ID of the approved project
  - `amount`: Funding amount to contribute
- **Returns**: `(response string-ascii uint)` - Funding status

#### `complete-project(project-id)`
Mark a funded project as completed (proposer only).
- **Parameters**:
  - `project-id`: ID of the project to complete
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### `get-project(project-id)`
Retrieve complete project details.

#### `get-member-info(member)`
Get community member information and statistics.

#### `get-user-vote(project-id, voter)`
Check how a specific user voted on a project.

#### `get-funding-info(project-id, funder)`
Get funding contribution details for a specific funder.

#### `is-voting-open(project-id)`
Check if voting is still active for a project.

#### `get-project-stats(project-id)`
Get project statistics including approval rate and funding progress.

## Deployment Guide

### Local Development (Devnet)
```bash
# Start local devnet
clarinet integrate

# Deploy contract
clarinet deployments apply -p deployments/default.devnet-plan.yaml
```

### Testnet Deployment
1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using:
```bash
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment
1. Configure mainnet settings in `settings/Mainnet.toml`
2. Thoroughly test on testnet first
3. Deploy using:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

## Security Considerations

### Access Controls
- **Project Completion**: Only project proposers can mark their projects as completed
- **Vote Integrity**: One vote per member per project, enforced by contract logic
- **Funding Security**: All funding transactions are recorded immutably on-chain

### Validation Mechanisms
- **Proposal Validation**: Projects must have valid amounts and non-empty descriptions
- **Voting Windows**: Strict enforcement of voting periods to prevent manipulation
- **Minimum Participation**: Projects require minimum vote threshold for legitimacy

### Best Practices
- Always verify project details before voting or funding
- Monitor project progress and completion status
- Report suspicious activities to community moderators
- Keep private keys secure and use hardware wallets for significant funding

### Known Limitations
- STX transfer functionality requires additional implementation for production use
- Contract does not handle STX transfers directly (tracking only in current implementation)
- No built-in dispute resolution mechanism for project completion disputes

## Project Structure

```
UrbanChoice/
├── README.md
└── UrbanChoice_contract/
    ├── Clarinet.toml
    ├── contracts/
    │   └── UrbanChoice.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    ├── tests/
    │   └── UrbanChoice.test.ts
    └── package.json
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or feature requests, please open an issue in the project repository.