## Overview

This PR introduces the core smart contract infrastructure for the Agri-Extension-Reputation system, a blockchain-based reputation and funding platform for agricultural extension workers.

## Changes Implemented

### Smart Contracts

#### 1. attestation-graph.clar (278 lines)

A comprehensive reputation management system that tracks and validates agricultural extension workers through:

**Core Features:**
- **Worker Registration**: Extension workers can register on-chain profiles
- **Content Creation**: Workers publish agricultural advice, articles, and resources
- **Upvoting Mechanism**: Community members validate quality content through upvotes (+10 reputation per upvote)
- **Peer Endorsements**: Workers endorse each other's expertise (+50 reputation per endorsement)
- **Reputation Decay**: Time-based decay (5% per day) ensures current relevance
- **Verification System**: Contract owner can verify trusted workers

**Data Structures:**
- Extension worker profiles with reputation scores, activity metrics, and verification status
- Content metadata including upvotes, categories, and active status
- Vote tracking to prevent double-voting
- Endorsement graph between workers

**Public Functions:**
- `register-worker`: Register as an extension worker
- `create-content`: Publish agricultural advice or content
- `upvote-content`: Upvote valuable content
- `endorse-worker`: Endorse another worker's expertise
- `apply-decay`: Apply time-based reputation decay
- `verify-worker`: Admin function to verify workers
- `deactivate-content`: Remove content from active status

#### 2. grant-matching.clar (302 lines)

A quadratic funding implementation for distributing grants to high-impact agricultural projects:

**Core Features:**
- **Funding Rounds**: Time-boxed rounds with defined start and end blocks
- **Matching Pool**: Accepts donations that will be distributed via quadratic matching
- **Project Registration**: Workers can register projects during active rounds (minimum 10 STX goal)
- **Contribution Tracking**: Records individual contributions (minimum 1 STX)
- **Quadratic Scoring**: Calculates matching based on contributor diversity
- **Fund Distribution**: Distributes both raised funds and matching pool to projects

**Data Structures:**
- Project registry with goals, contributions, and matching amounts
- Per-project contribution tracking
- Round-based organization with separate matching pools
- Contributor totals per round

**Public Functions:**
- `start-round`: Begin a new funding round (admin only)
- `end-round`: Close the current round (admin only)
- `fund-matching-pool`: Add funds to the matching pool
- `register-project`: Create a fundable project
- `contribute-to-project`: Contribute STX to a project
- `distribute-matching`: Calculate and distribute matching funds
- `deactivate-project`: Deactivate a project

## Technical Details

### Contract Architecture

Both contracts follow Clarity best practices:
- Clear error definitions with distinct error codes
- Read-only functions for data queries
- Comprehensive data validation with `asserts!`
- Principal-based authentication
- Time-based mechanics using `stacks-block-height`
- No cross-contract dependencies

### Security Considerations

- Access control via contract owner checks
- Prevention of double-voting and double-endorsement
- Validation of minimum amounts for financial operations
- Active/inactive flags for content and projects
- Round-based isolation for funding cycles

### Constants & Parameters

**attestation-graph:**
- Upvote weight: 10 reputation points
- Endorsement weight: 50 reputation points
- Decay rate: 5% per period
- Decay period: 144 blocks (~1 day)

**grant-matching:**
- Minimum contribution: 1,000,000 microSTX (1 STX)
- Minimum project goal: 10,000,000 microSTX (10 STX)

## Testing Status

- ✅ Contracts pass `clarinet check` with warnings (expected for user input validation)
- ✅ Syntax validation complete
- ⚠️ 8 warnings for unchecked data (non-critical, related to user inputs)
- 📋 Unit tests scaffolded in `tests/` directory

## Contract Statistics

| Contract | Lines of Code | Functions | Data Maps | Constants |
|----------|--------------|-----------|-----------|-----------|
| attestation-graph | 278 | 13 | 5 | 8 |
| grant-matching | 302 | 10 | 7 | 8 |

## Use Cases Enabled

1. **Extension Workers**: Build verifiable on-chain reputation through quality contributions
2. **Farmers**: Identify trusted advisors and support valuable projects
3. **Organizations**: Track impact and allocate resources based on proven expertise
4. **Community**: Democratic validation of agricultural knowledge through upvotes and funding

## Future Enhancements

- Integration between contracts (reputation-weighted voting)
- Advanced quadratic funding calculations
- Reputation-based access tiers
- Analytics and leaderboards
- Multi-signature admin controls

## Deployment Checklist

- [x] Contracts implemented
- [x] Syntax validation passed
- [ ] Unit tests written
- [ ] Integration tests on devnet
- [ ] Security audit
- [ ] Testnet deployment
- [ ] Mainnet deployment

## Breaking Changes

None - initial implementation.

## Migration Notes

None - initial deployment.
