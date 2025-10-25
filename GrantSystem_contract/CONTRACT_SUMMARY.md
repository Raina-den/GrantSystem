# GrantSystem Smart Contract

## Overview
A comprehensive grant management system for research or development grants with oversight committee approval on the Stacks blockchain.

## Key Features

### 1. Committee Management
- **Owner-controlled**: Only the contract owner can add/remove committee members
- **Track committee size**: Maintains count of active committee members
- Functions:
  - `add-committee-member` - Add new oversight committee member
  - `remove-committee-member` - Remove committee member
  - `is-committee-member` - Check if address is committee member
  - `get-committee-member-count` - Get total committee members

### 2. Grant Proposal System
- **Anyone can propose**: Any principal can submit a grant proposal
- **Detailed proposals**: Include title, description, amount, and duration
- **Unique IDs**: Auto-incrementing grant IDs
- Functions:
  - `submit-grant-proposal` - Submit new grant proposal
  - `get-grant` - Retrieve grant details
  - `get-grant-id-nonce` - Get current grant ID counter

### 3. Voting Mechanism
- **Committee voting**: Only committee members can vote
- **Approval threshold**: Requires 3 votes for approval
- **Rejection threshold**: 3 votes against to reject
- **One vote per member**: Each member can only vote once per grant
- **Automatic status updates**: Grant approved/rejected automatically when threshold reached
- Functions:
  - `vote-on-grant` - Cast vote on proposal
  - `get-vote` - Get specific vote details
  - `has-voted` - Check if member has voted

### 4. Milestone Management
- **Proposer-defined**: Grant proposers create milestones
- **Amount allocation**: Each milestone has specific funding amount
- **Completion tracking**: Mark milestones as completed
- **Committee approval**: Committee approves milestone completion before fund release
- Functions:
  - `add-milestone` - Create milestone for approved grant
  - `complete-milestone` - Mark milestone as completed
  - `approve-milestone-and-release-funds` - Approve and release funds
  - `get-milestone` - Retrieve milestone details

### 5. Fund Management
- **Contract funding**: Anyone can fund the contract
- **Milestone-based distribution**: Funds released per approved milestone
- **Automatic transfers**: STX transferred to proposer on milestone approval
- **Balance tracking**: Track distributed vs. total grant amount
- Functions:
  - `fund-contract` - Add STX to grant pool
  - `get-contract-balance` - Check available funds

### 6. Grant Lifecycle
- **Proposed** → Grant submitted
- **Voting** → Committee votes
- **Approved/Rejected** → Based on vote threshold
- **Milestones** → Proposer adds milestones
- **In Progress** → Milestones completed and approved
- **Completed** → Committee marks grant as done
- Functions:
  - `mark-grant-completed` - Finalize grant

## Data Structures

### Grant
```clarity
{
  proposer: principal,
  title: string-ascii 100,
  description: string-ascii 500,
  amount: uint,
  duration-blocks: uint,
  created-at: uint,
  approved: bool,
  rejected: bool,
  votes-for: uint,
  votes-against: uint,
  funds-distributed: uint,
  completed: bool
}
```

### Milestone
```clarity
{
  description: string-ascii 200,
  amount: uint,
  completed: bool,
  completed-at: optional uint,
  approved-by: optional principal
}
```

### Vote
```clarity
{
  vote: bool,
  voted-at: uint
}
```

## Error Codes
- `u100` - Owner only operation
- `u101` - Not a committee member
- `u102` - Grant not found
- `u103` - Already voted
- `u104` - Grant not approved
- `u105` - Grant already approved/rejected
- `u106` - Insufficient funds
- `u107` - Invalid milestone
- `u108` - Milestone not completed
- `u109` - Unauthorized
- `u110` - Grant expired
- `u111` - Invalid amount
- `u112` - Already committee member

## Usage Flow

1. **Setup**: Owner adds committee members
2. **Funding**: Anyone funds the contract with STX
3. **Proposal**: Researcher submits grant proposal
4. **Voting**: Committee members vote (3 votes needed)
5. **Approval**: Grant automatically approved with 3+ votes
6. **Milestones**: Proposer adds milestones with fund allocations
7. **Execution**: Proposer completes milestones
8. **Release**: Committee approves milestones, funds auto-transferred
9. **Completion**: Committee marks grant as completed

## Security Features
- Owner-only committee management
- Vote-once restriction per member
- Milestone approval by committee before fund release
- Amount validation (no zero amounts)
- Authorization checks (only proposer can manage milestones)
- Fund limit checks (can't exceed grant amount)

## Compilation Status
✅ Contract compiles successfully with Clarity 3
⚠️ Minor warnings for unchecked input data (expected behavior)
