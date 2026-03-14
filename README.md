# Foundry zkSync Counter

A simple Counter smart contract deployed on zkSync Era using Foundry zkSync.

## Overview

This project demonstrates:
- Writing smart contracts for zkSync Era
- Testing with foundry-zksync
- Deploying to zkSync testnet

## Prerequisites

- `foundry-zksync` installed
- zkSync testnet ETH (faucet: https://faucet.quicknode.com/zksync/sepolia)

## Building

```bash
forge build
```

## Testing

```bash
forge test
```

## Deployment

### Deploy to zkSync Sepolia Testnet

```bash
source .env
forge script script/DeployCounterZkSync.s.sol:DeployCounterZkSync \
  --rpc-url https://sepolia.era.zksync.dev \
  --broadcast \
  --private-key $PRIVATE_KEY
```

### Verify on zkSync Explorer

Visit: https://sepolia.explorer.zksync.io/

## Contract Functions

- `increment()` - Increment counter by 1
- `incrementBy(uint256 amount)` - Increment counter by custom amount
- `getCount()` - Get current counter value
- `decrement()` - Decrement counter by 1
- `reset()` - Reset counter to 0 (owner only)

## zkSync Specific Features

zkSync Era supports:
- Native AA (Account Abstraction)
- Paymaster patterns
- Custom signing schemes
- Low gas costs

See [zkSync Documentation](https://docs.zksync.io/) for more details.
