# InnovateFund: Academic Grant Management Smart Contract

## Overview

InnovateFund is a decentralized smart contract built on the Stacks blockchain that facilitates academic research funding through community contributions. The contract enables researchers to propose grant requests, receive funding from multiple contributors, and manage the lifecycle of academic research projects transparently on-chain.

## Features

- **Decentralized Grant Proposals**: Researchers can submit funding requests with detailed project information
- **Community Funding**: Multiple contributors can fund research projects
- **Transparent Fund Management**: All transactions and project statuses are recorded on-chain
- **Automated Status Updates**: Grant status automatically updates based on funding milestones
- **Principal Investigator Controls**: Only the original researcher can finalize completed projects

## Contract Architecture

### Data Structures

**Academic Grants Map**: Stores all grant information including:
- Principal investigator address
- Grant name (max 100 characters)
- Project summary (max 500 characters) 
- Requested funding amount
- Current raised amount
- Grant status

### Grant States

- **PENDING** (0): Grant proposal submitted, accepting contributions
- **ACTIVE** (1): Grant fully funded, research in progress
- **FINISHED** (2): Research completed by principal investigator

## Public Functions

### `submit-grant-proposal`

Creates a new academic grant proposal.

**Parameters:**
- `grant-name`: Project title (string, 1-100 chars)
- `summary`: Project description (string, 1-500 chars)  
- `requested-amount`: Total funding needed (uint, > 0)

**Returns:** Grant ID if successful

**Example:**
```clarity
(submit-grant-proposal 
    "AI Ethics in Healthcare" 
    "Research on ethical implications of AI diagnostic tools in medical settings"
    u100000)
```

### `contribute-to-grant`

Fund an existing grant proposal.

**Parameters:**
- `grant-id`: Target grant identifier
- `contribution-amount`: STX amount to contribute (uint, > 0)

**Validation:**
- Grant must be in PENDING status
- Contribution cannot exceed remaining funding needed
- Automatically updates status to ACTIVE when fully funded

**Example:**
```clarity
(contribute-to-grant u1 u25000)
```

### `finalize-grant`

Mark a grant as completed (only callable by principal investigator).

**Parameters:**
- `grant-id`: Grant to finalize

**Requirements:**
- Caller must be the original principal investigator
- Grant must be in ACTIVE status
- Updates status to FINISHED

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-NOT-AUTHORIZED | Unauthorized access attempt |
| 101 | ERR-INADEQUATE-BALANCE | Insufficient funds or overfunding |
| 103 | ERR-GRANT-NOT-EXISTS | Grant ID does not exist |
| 104 | ERR-INVALID-PARAMETER | Invalid input parameters |

## Usage Workflow

1. **Propose Grant**: Researcher calls `submit-grant-proposal` with project details
2. **Community Funding**: Contributors call `contribute-to-grant` until fully funded
3. **Research Phase**: Grant status automatically updates to ACTIVE when funded
4. **Completion**: Principal investigator calls `finalize-grant` when research concludes

## Security Features

- Input validation on all parameters
- Principal-based authorization for sensitive operations
- Automatic fund escrow through contract ownership
- Prevents overfunding of grants
- Immutable grant records for transparency

## Deployment Requirements

- Stacks blockchain compatible environment
- Clarity smart contract runtime
- STX tokens for funding operations

## Contract Limitations

- Grant names limited to 100 UTF-8 characters
- Project summaries limited to 500 UTF-8 characters
- No partial fund withdrawal mechanism
- No dispute resolution system
- Fixed three-state lifecycle (no revision capabilities)

---
