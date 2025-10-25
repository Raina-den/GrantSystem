# GrantSystem

A comprehensive grant management system for research or development projects on the Stacks blockchain. This smart contract enables researchers and developers to propose grants, allows oversight committee members to vote on proposals, and manages fund distribution through milestone-based tracking.

## Overview

GrantSystem provides a decentralized, transparent mechanism for managing grants with built-in governance and accountability. The system ensures that funds are distributed incrementally based on milestone completion, with oversight committee approval required at each stage.

## Features

- **Grant Proposal Submission**: Researchers/developers can submit detailed grant proposals with specified amounts and duration
- **Committee-Based Governance**: Oversight committee members vote on grant proposals for approval or rejection
- **Milestone Tracking**: Break down grants into milestones with individual funding allocations
- **Incremental Fund Distribution**: Release funds only when milestones are completed and approved
- **Transparent Voting**: On-chain voting system with vote tracking and prevention of double voting
- **Flexible Committee Management**: Contract owner can add or remove committee members
- **Public Funding Pool**: Anyone can contribute STX to the grant pool
- **Comprehensive State Management**: Track grant status, votes, milestones, and fund distribution

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Minimum Approval Votes**: 3 committee votes required for grant approval
- **Contract Owner**: Initialized at deployment (tx-sender)

### Data Structures

#### Grants
Each grant proposal contains:
- Proposer principal
- Title (up to 100 ASCII characters)
- Description (up to 500 ASCII characters)
- Total amount requested
- Duration in blocks
- Creation block height
- Approval/rejection status
- Vote counts (for/against)
- Funds distributed
- Completion status

#### Milestones
Each milestone includes:
- Description (up to 200 ASCII characters)
- Amount allocated
- Completion status
- Completion timestamp
- Approver principal

#### Committee Votes
Vote records track:
- Grant ID and voter principal
- Vote direction (for/against)
- Block height of vote

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GrantSystem
```

2. Navigate to the contract directory:
```bash
cd GrantSystem_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

## Usage Examples

### For Contract Owner

#### Add Committee Members
```clarity
(contract-call? .GrantSystem add-committee-member 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Remove Committee Members
```clarity
(contract-call? .GrantSystem remove-committee-member 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### For Grant Proposers

#### Submit a Grant Proposal
```clarity
(contract-call? .GrantSystem submit-grant-proposal
    "AI Research Project"
    "Developing machine learning models for blockchain data analysis with focus on transaction patterns"
    u1000000
    u52560)  ;; approximately 1 year in blocks
```

#### Add Milestone to Approved Grant
```clarity
(contract-call? .GrantSystem add-milestone
    u0  ;; grant-id
    u0  ;; milestone-id
    "Complete initial research phase"
    u250000)
```

#### Mark Milestone as Completed
```clarity
(contract-call? .GrantSystem complete-milestone
    u0  ;; grant-id
    u0) ;; milestone-id
```

### For Committee Members

#### Vote on Grant Proposal
```clarity
;; Vote for approval
(contract-call? .GrantSystem vote-on-grant u0 true)

;; Vote against
(contract-call? .GrantSystem vote-on-grant u0 false)
```

#### Approve Milestone and Release Funds
```clarity
(contract-call? .GrantSystem approve-milestone-and-release-funds
    u0  ;; grant-id
    u0) ;; milestone-id
```

#### Mark Grant as Completed
```clarity
(contract-call? .GrantSystem mark-grant-completed u0)
```

### For Anyone

#### Fund the Contract
```clarity
(contract-call? .GrantSystem fund-contract u5000000)
```

## Contract Functions Documentation

### Public Functions

#### `add-committee-member`
**Access**: Contract owner only
**Parameters**: `(member principal)`
**Returns**: `(response bool uint)`
**Description**: Adds a new member to the oversight committee. Each member can vote on grant proposals.

#### `remove-committee-member`
**Access**: Contract owner only
**Parameters**: `(member principal)`
**Returns**: `(response bool uint)`
**Description**: Removes an existing member from the oversight committee.

#### `submit-grant-proposal`
**Access**: Public
**Parameters**:
- `title (string-ascii 100)`
- `description (string-ascii 500)`
- `amount uint`
- `duration-blocks uint`

**Returns**: `(response uint uint)` - Returns the grant ID
**Description**: Submits a new grant proposal. Amount must be greater than 0.

#### `vote-on-grant`
**Access**: Committee members only
**Parameters**:
- `grant-id uint`
- `vote-for bool`

**Returns**: `(response bool uint)`
**Description**: Committee member votes on a grant proposal. Requires 3 votes for approval or rejection. Each member can only vote once per grant.

#### `add-milestone`
**Access**: Grant proposer only
**Parameters**:
- `grant-id uint`
- `milestone-id uint`
- `description (string-ascii 200)`
- `amount uint`

**Returns**: `(response bool uint)`
**Description**: Adds a milestone to an approved grant. Only the grant proposer can add milestones.

#### `complete-milestone`
**Access**: Grant proposer only
**Parameters**:
- `grant-id uint`
- `milestone-id uint`

**Returns**: `(response bool uint)`
**Description**: Marks a milestone as completed. Committee approval is still required for fund release.

#### `approve-milestone-and-release-funds`
**Access**: Committee members only
**Parameters**:
- `grant-id uint`
- `milestone-id uint`

**Returns**: `(response bool uint)`
**Description**: Approves a completed milestone and transfers funds to the grant proposer. Ensures total distributed funds don't exceed grant amount.

#### `fund-contract`
**Access**: Public
**Parameters**: `amount uint`
**Returns**: `(response bool uint)`
**Description**: Transfers STX to the contract to fund the grant pool. Anyone can contribute.

#### `mark-grant-completed`
**Access**: Committee members only
**Parameters**: `grant-id uint`
**Returns**: `(response bool uint)`
**Description**: Marks a grant as completed after all milestones are finished.

### Read-Only Functions

#### `is-committee-member`
**Parameters**: `member principal`
**Returns**: `bool`
**Description**: Checks if a principal is a committee member.

#### `get-grant`
**Parameters**: `grant-id uint`
**Returns**: `(optional {...})`
**Description**: Returns all details for a specific grant.

#### `get-milestone`
**Parameters**: `grant-id uint`, `milestone-id uint`
**Returns**: `(optional {...})`
**Description**: Returns details for a specific milestone.

#### `get-vote`
**Parameters**: `grant-id uint`, `voter principal`
**Returns**: `(optional {...})`
**Description**: Returns vote details for a specific voter on a grant.

#### `has-voted`
**Parameters**: `grant-id uint`, `voter principal`
**Returns**: `bool`
**Description**: Checks if a voter has already voted on a grant.

#### `get-grant-id-nonce`
**Returns**: `(response uint uint)`
**Description**: Returns the current grant ID counter.

#### `get-committee-member-count`
**Returns**: `(response uint uint)`
**Description**: Returns the total number of committee members.

#### `get-contract-balance`
**Returns**: `(response uint uint)`
**Description**: Returns the STX balance of the contract.

#### `get-contract-owner`
**Returns**: `(response principal uint)`
**Description**: Returns the contract owner principal.

## Deployment Guide

### Testnet Deployment

1. Update the testnet configuration in `settings/Testnet.toml` if needed

2. Deploy using Clarinet:
```bash
clarinet integrate
```

3. Initialize the contract by adding committee members:
```bash
clarinet console
> (contract-call? .GrantSystem add-committee-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Deploy the contract:
```bash
clarinet deployment generate --mainnet
clarinet deployment apply --mainnet
```

4. After deployment, immediately add committee members to establish governance

5. Fund the contract with initial STX:
```bash
(contract-call? .GrantSystem fund-contract u10000000000)
```

## Workflow

1. **Setup Phase**
   - Contract owner adds committee members
   - Contributors fund the contract with STX

2. **Proposal Phase**
   - Researchers/developers submit grant proposals
   - Proposals include title, description, amount, and duration

3. **Voting Phase**
   - Committee members review and vote on proposals
   - Minimum 3 votes required for approval or rejection
   - Each member can only vote once per grant

4. **Approved Grant Phase**
   - Grant proposer adds milestones with specific amounts
   - Milestones break down the project into measurable deliverables

5. **Execution Phase**
   - Proposer completes milestones and marks them as complete
   - Committee member reviews and approves milestone
   - Funds are automatically transferred to proposer upon approval

6. **Completion Phase**
   - After all milestones are completed
   - Committee member marks grant as completed

## Security Notes

### Access Controls
- **Contract Owner**: Can only add/remove committee members
- **Committee Members**: Can vote on grants, approve milestones, and mark grants complete
- **Grant Proposers**: Can only manage their own grant milestones
- **Public**: Can submit proposals and fund the contract

### Safety Mechanisms
- Double voting prevention: Each committee member can only vote once per grant
- Fund distribution limits: Total distributed funds cannot exceed grant amount
- Milestone completion verification: Funds only released after completion confirmation
- Amount validation: All amounts must be greater than zero
- Authorization checks: Functions verify caller permissions before execution

### Error Codes
- `u100`: Owner only operation
- `u101`: Not a committee member
- `u102`: Grant not found
- `u103`: Already voted
- `u104`: Grant not approved
- `u105`: Grant already approved/rejected
- `u106`: Insufficient funds
- `u107`: Invalid milestone
- `u108`: Milestone not completed
- `u109`: Unauthorized operation
- `u110`: Grant expired
- `u111`: Invalid amount
- `u112`: Already a committee member

### Best Practices
- Always verify grant and milestone IDs before operations
- Committee should thoroughly review proposals before voting
- Set realistic milestone amounts that sum to the total grant
- Keep milestone descriptions clear and measurable
- Monitor contract balance to ensure sufficient funds for approved grants
- Consider time-locks or additional safeguards for large grant amounts
- Regularly review committee membership and remove inactive members

## License

This project is provided as-is for educational and development purposes. Review and audit the code thoroughly before deploying to mainnet.

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

## Support

For issues, questions, or contributions, please open an issue in the repository.
