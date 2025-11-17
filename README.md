
A decentralized platform for tracking and managing renewable energy contributions and consumption within local communities. This system enables transparent accounting of clean energy production, distribution of credits, and verification of consumption patterns across community members.

## Overview

The Community Renewable Energy Credits smart contract provides a comprehensive solution for managing shared clean energy resources. Community members can register as energy producers or consumers, contribute renewable energy to the shared grid, consume from the pool, and earn or spend credits based on their participation.

## Core Features

### Energy Producer Registration
- Register as an energy producer with solar, wind, hydro, or other renewable sources
- Track total contributions and credit balance
- Monitor production capacity and activity status

### Energy Consumer Management
- Register households or businesses as energy consumers
- Track consumption patterns and credit usage
- Maintain transparent balance records

### Credit System
- Earn credits by contributing renewable energy to the community pool
- Spend credits when consuming energy from the shared grid
- Transfer credits between community members
- View real-time credit balances and transaction history

### Energy Pool Tracking
- Monitor total available energy in the community pool
- Track total contributions and withdrawals
- View aggregate statistics across all participants

### Administrative Controls
- Manage credit exchange rates
- Adjust minimum contribution and withdrawal limits
- Pause or resume contract operations during maintenance
- Handle emergency scenarios with admin oversight

## Data Structures

### Producers
Each producer maintains:
- Principal address identifier
- Energy source type classification
- Total energy contributed (in kWh)
- Current credit balance
- Production capacity rating
- Registration timestamp
- Active status flag

### Consumers
Each consumer tracks:
- Principal address identifier
- Total energy consumed (in kWh)
- Total credits spent
- Registration timestamp
- Active status indicator

### System Metrics
- Total energy available in community pool
- Total energy ever contributed
- Total energy ever consumed
- Active participant counts
- Exchange rate configurations

## Usage Examples

### Registering as Producer
```clarity
(contract-call? .community-energy-credits register-producer u"solar" u5000)
```

### Contributing Energy
```clarity
(contract-call? .community-energy-credits contribute-energy u100)
```

### Registering as Consumer
```clarity
(contract-call? .community-energy-credits register-consumer)
```

### Consuming Energy
```clarity
(contract-call? .community-energy-credits consume-energy u50)
```

### Transferring Credits
```clarity
(contract-call? .community-energy-credits transfer-credits 'SP2... u250)
```

## Technical Specifications

- **Language**: Clarity
- **Blockchain**: Stacks
- **Energy Unit**: Kilowatt-hour (kWh)
- **Credit Unit**: Micro-credits (1 kWh = 100 credits default)
- **Access Control**: Owner-based administration

## Security Considerations

- All energy contributions and consumptions are permanently recorded on-chain
- Credit balances are verified before any transaction
- Only registered participants can interact with the energy pool
- Administrative functions restricted to contract owner
- Emergency pause mechanism for critical situations

## Development

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- Node.js environment for testing

### Commands
```bash
# Check contract syntax
clarinet check

# Run test suite
clarinet test

# Start local development console
clarinet console
```

## License

MIT License

## Contributing

Community contributions welcome. Please follow standard blockchain development practices and submit pull requests for review.
