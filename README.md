# Agri-Extension-Reputation

A blockchain-based reputation system for agricultural extension workers and agronomy content, built on the Stacks blockchain using Clarity smart contracts.

## Overview

The Agri-Extension-Reputation system provides a transparent, decentralized platform for tracking and rewarding the contributions of agricultural extension workers. By leveraging blockchain technology, the system ensures immutable records of expertise, community validation, and fair distribution of funding for high-impact agricultural advice projects.

## System Description

### Purpose

This reputation graph system addresses critical challenges in agricultural extension services:

- **Trust & Credibility**: Establishes verifiable reputation metrics for extension workers
- **Quality Content**: Incentivizes creation and sharing of valuable agronomy knowledge
- **Community Validation**: Enables peer review and community endorsement of advice
- **Fair Funding**: Implements quadratic funding mechanisms to support impactful projects

### Key Features

1. **Attestation Graph**: Track upvotes, endorsements, and reputation decay
2. **Grant Matching**: Quadratic funding distribution for agricultural advice projects
3. **Transparent Metrics**: On-chain verification of contributions and impact
4. **Decentralized Governance**: Community-driven validation and reward allocation

## Smart Contracts

### attestation-graph

Manages the reputation mechanics for extension workers and content:

- **Upvoting System**: Community members can upvote valuable advice and content
- **Endorsements**: Peer endorsements from verified extension workers
- **Decay Mechanics**: Time-based reputation decay to ensure current relevance
- **Reputation Tracking**: Cumulative scores and historical performance metrics

### grant-matching

Implements quadratic funding for agricultural advice projects:

- **Project Registration**: Extension workers can register advice initiatives
- **Contribution Tracking**: Records individual donations to projects
- **Quadratic Matching**: Calculates matching funds using quadratic funding formula
- **Distribution**: Fair allocation of matching pools to maximize community benefit

## Use Cases

### For Extension Workers

- Build verifiable reputation through quality advice
- Receive endorsements from peers and community
- Access funding for high-impact agricultural projects
- Demonstrate expertise to farmers and organizations

### For Farmers

- Identify trusted and knowledgeable extension workers
- Contribute to funding valuable agricultural advice projects
- Access quality-vetted agronomy content
- Participate in community validation of advice

### For Agricultural Organizations

- Track impact of extension programs
- Allocate resources based on proven expertise
- Support grassroots agricultural innovation
- Measure effectiveness of advice and interventions

## Technical Architecture

### Blockchain: Stacks

- Built on Bitcoin for security
- Clarity smart contracts for predictable execution
- Immutable reputation records
- Transparent transaction history

### Data Structures

- Reputation scores and endorsement graphs
- Project funding records and contribution histories
- Time-stamped attestations and validations
- Decay calculation parameters and state

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Git
- Stacks wallet for deployment

### Installation

```bash
git clone https://github.com/[username]/Agri-Extension-Reputation.git
cd Agri-Extension-Reputation
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Start local devnet
clarinet integrate
```

## Project Structure

```
Agri-Extension-Reputation/
├── contracts/
│   ├── attestation-graph.clar
│   └── grant-matching.clar
├── tests/
│   ├── attestation-graph.test.ts
│   └── grant-matching.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Roadmap

### Phase 1: Core Reputation System
- [x] Project initialization
- [ ] Attestation graph contract implementation
- [ ] Basic upvoting and endorsement mechanics
- [ ] Reputation calculation and decay

### Phase 2: Funding Mechanism
- [ ] Grant matching contract implementation
- [ ] Quadratic funding calculations
- [ ] Project registration and contribution tracking
- [ ] Matching pool distribution

### Phase 3: Integration & Testing
- [ ] Comprehensive unit tests
- [ ] Integration testing on testnet
- [ ] Security audits
- [ ] Documentation and tutorials

### Phase 4: Deployment
- [ ] Mainnet deployment
- [ ] Frontend application development
- [ ] Community onboarding
- [ ] Partnerships with agricultural organizations

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with clear description

## Security

This project handles reputation and financial data. Key security considerations:

- All contracts undergo thorough testing
- Community review before mainnet deployment
- Regular security audits
- Clear documentation of trust assumptions

## License

MIT License - see LICENSE file for details

## Contact

- GitHub: [Repository Issues](https://github.com/[username]/Agri-Extension-Reputation/issues)
- Email: kdnejdjdidif@gmail.com

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Agricultural extension worker communities for use case validation
- Quadratic funding research community for mechanism design

---

**Note**: This is an active development project. Smart contracts are not yet audited. Use at your own risk in production environments.
