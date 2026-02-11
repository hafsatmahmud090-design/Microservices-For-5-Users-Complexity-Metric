# Microservices-For-5-Users-Complexity-Metric

## Overview

A satirical yet functional blockchain-based system for measuring the absurdity of over-engineered microservices architectures. This smart contract suite quantifies the gap between architectural complexity and actual user load, helping teams recognize when they've built a distributed system that could serve millions but only supports a handful of users.

## Description

**12 services, 8 message queues, 4 databases. Traffic: your mom testing your app.**

This project implements a decentralized metrics tracking system for two critical software engineering anti-patterns:

1. **Kubernetes Overkill Coefficient** - Measures K8s cluster complexity vs actual user load (hint: inverse relationship)
2. **Distributed System Debugging Nightmare** - Tracks hours spent finding bugs that span 6 services vs if it was a monolith (5 minutes)

## Architecture

The system consists of two independent smart contracts:

### Contract 1: kubernetes-overkill-coefficient
Measures and tracks the relationship between Kubernetes infrastructure complexity and actual system utilization. Records metrics such as:
- Number of microservices deployed
- Number of message queues
- Number of databases
- Actual concurrent users
- Infrastructure cost per user
- Overkill coefficient calculation

### Contract 2: distributed-system-debugging-nightmare
Tracks debugging complexity in distributed systems compared to monolithic alternatives. Records:
- Number of services involved in bug investigation
- Time spent debugging across services
- Estimated monolithic debugging time
- Service dependency chains
- Debugging complexity score

## Features

- **Immutable Metrics Storage**: All complexity measurements are permanently recorded on-chain
- **Coefficient Calculations**: Automated calculation of overkill and complexity scores
- **Historical Tracking**: Monitor how architectural decisions impact operational efficiency over time
- **Transparency**: Public ledger of engineering decisions and their consequences
- **Query Interface**: Retrieve metrics and analyze trends

## Smart Contract Functions

Both contracts implement similar patterns with domain-specific logic:
- Metric submission and validation
- Coefficient/score calculations
- Historical data retrieval
- Administrative controls
- Statistical aggregations

## Use Cases

- **Retrospectives**: Quantify architectural decisions with concrete data
- **Education**: Demonstrate the costs of premature optimization
- **Justification**: Provide data-driven arguments for architectural simplification
- **Humor**: Laugh at the industry's tendency to over-engineer
- **Awareness**: Build consciousness around right-sizing infrastructure

## Technology Stack

- **Blockchain**: Stacks blockchain
- **Language**: Clarity smart contract language
- **Development**: Clarinet framework
- **Testing**: Vitest for contract testing

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for contract deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/hafsatmahmud090-design/Microservices-For-5-Users-Complexity-Metric.git

# Navigate to project directory
cd Microservices-For-5-Users-Complexity-Metric

# Install dependencies
npm install

# Check contracts
clarinet check

# Run tests
npm test
```

## Development

Contracts are developed in Clarity and located in the `contracts/` directory. Tests are in the `tests/` directory using Vitest.

```bash
# Create new contract
clarinet contract new <contract-name>

# Check contract syntax
clarinet check

# Run test suite
clarinet test
```

## Project Structure

```
Microservices-For-5-Users-Complexity-Metric/
├── contracts/
│   ├── kubernetes-overkill-coefficient.clar
│   └── distributed-system-debugging-nightmare.clar
├── tests/
│   ├── kubernetes-overkill-coefficient.test.ts
│   └── distributed-system-debugging-nightmare.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Contributing

Contributions welcome! If you've experienced the pain of debugging a "simple" feature across 10 microservices, you're qualified to contribute.

1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Add tests
5. Submit a pull request

## License

MIT License - Feel free to use this to justify your architectural decisions to management.

## Acknowledgments

Dedicated to every engineer who has:
- Debugged a distributed transaction at 3 AM
- Explained why "eventual consistency" means "eventually it works"
- Set up Kubernetes for a todo app
- Spent more time on infrastructure than features

## Support

For issues, questions, or commisseration about over-engineered systems, please open a GitHub issue.

## Roadmap

- [ ] Add machine learning-based prediction of future overkill
- [ ] Integrate with actual Kubernetes metrics APIs
- [ ] Build dashboard for visualizing complexity over time
- [ ] Add social features for sharing architectural horror stories
- [ ] Create NFTs for the most egregious overkill coefficients

---

*"The best code is no code at all. The second best code is code that fits in your head." - Unknown*
