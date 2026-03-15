# zkSync Transaction Types

## Overview

zkSync Era supports two primary transaction types that developers should understand:

1. **Legacy Transactions (Type 0)** - Standard Ethereum transactions
2. **EIP-712 Transactions (Type 0x71)** - zkSync-specific with Account Abstraction

## Transaction Type 0: Legacy Transactions

### Purpose
Standard Ethereum transaction format used for regular contract calls and transfers.

### Structure
```
{
  nonce: uint64,
  gasPrice: uint256,
  gasLimit: uint256,
  to: address,
  value: uint256,
  data: bytes,
  v: uint8,
  r: bytes32,
  s: bytes32
}
```

### Use Cases
- ✅ Regular contract function calls
- ✅ Token transfers
- ✅ EOA to contract interactions
- ✅ Compatible with Ethereum tools

### Example
```solidity
// Standard transaction sending ETH
await wallet.sendTransaction({
  to: recipientAddress,
  value: ethers.utils.parseEther("1.0"),
  data: "0x",
  gasPrice: ethers.utils.parseUnits("50", "gwei")
});
```

## Transaction Type 0x71: EIP-712 Transactions

### Purpose
zkSync-specific transaction type enabling Account Abstraction and custom validation logic.

### Key Features
- **Paymaster Support**: Sponsor gas fees through third-party contracts
- **Custom Validation**: Implement custom signature schemes
- **Factory Dependencies**: Deploy contracts using CREATE2
- **Priority Fees**: Support for EIP-1559 style gas pricing

### Structure
```
{
  nonce: uint64,
  maxFeePerGas: uint256,
  maxPriorityFeePerGas: uint256,
  gasLimit: uint256,
  to: address,
  value: uint256,
  data: bytes,
  paymaster: address (optional),
  paymasterInput: bytes (optional),
  factoryDeps: bytes32[] (optional),
  customSignature: bytes,
  accessList: AccessListItem[]
}
```

### Use Cases
- ✅ Gasless transactions (via paymaster)
- ✅ Smart contract wallets (Account Abstraction)
- ✅ Sponsored transactions
- ✅ Custom validation logic
- ✅ Batch operations

### Example
```solidity
// EIP-712 transaction with paymaster
const eip712Tx = {
  txType: 0x71,
  nonce: await wallet.getNonce(),
  maxFeePerGas: ethers.utils.parseUnits("100", "gwei"),
  maxPriorityFeePerGas: ethers.utils.parseUnits("2", "gwei"),
  gasLimit: 100000,
  to: contractAddress,
  value: 0,
  data: contractInterface.encodeFunctionData("transfer", [to, amount]),
  paymaster: paymasterAddress,
  paymasterInput: paymasterInterface.encodeFunctionData("approveAndCall", [...]),
  factoryDeps: [],
  customSignature: signature
};
```

## Transaction Comparison

| Feature | Type 0 | Type 0x71 |
|---------|--------|-----------|
| Standard Ethereum | ✅ | ❌ |
| Account Abstraction | ❌ | ✅ |
| Paymaster Support | ❌ | ✅ |
| Custom Validation | ❌ | ✅ |
| Factory Dependencies | ❌ | ✅ |
| Gas Sponsorship | ❌ | ✅ |
| Tooling Support | Full | Limited |

## Paymaster Contracts

### What is a Paymaster?
A smart contract that sponsors gas fees for transactions. It's called by zkSync to approve or reject paying for a transaction.

### Required Interface
```solidity
interface IPaymaster {
    function validateAndPayForPaymasterTransaction(
        bytes32 txHash,
        bytes32 txEncoding
    ) external returns (bytes4);

    function postTransaction(
        bytes32 txHash,
        bytes32 txEncoding
    ) external;
}
```

### Paymaster Types

#### 1. General Paymaster
```solidity
contract GeneralPaymaster is IPaymaster {
    // Sponsors all transactions
    function validateAndPayForPaymasterTransaction(
        bytes32 txHash,
        bytes32 txEncoding
    ) external returns (bytes4) {
        return PAYMASTER_VALIDATION_SUCCESS_MAGIC;
    }
}
```

#### 2. Allowlist Paymaster
```solidity
contract AllowlistPaymaster is IPaymaster {
    mapping(address => bool) public allowlist;

    function validateAndPayForPaymasterTransaction(
        bytes32 txHash,
        bytes32 txEncoding
    ) external returns (bytes4) {
        // Check if sender is in allowlist
        require(allowlist[msg.sender], "Not in allowlist");
        return PAYMASTER_VALIDATION_SUCCESS_MAGIC;
    }
}
```

#### 3. Token Paymaster
```solidity
contract TokenPaymaster is IPaymaster {
    IERC20 public acceptedToken;

    function validateAndPayForPaymasterTransaction(
        bytes32 txHash,
        bytes32 txEncoding
    ) external returns (bytes4) {
        // Accept ERC20 tokens as payment
        // Swap for ETH to pay gas
        return PAYMASTER_VALIDATION_SUCCESS_MAGIC;
    }
}
```

## Gas Model in zkSync

### Two-Dimensional Gas Model

1. **Computational Gas** (L2 gas)
   - Standard EVM gas computation
   - Measured in gas units
   - Similar to Ethereum

2. **Pubdata Gas** (L1 gas)
   - Cost of publishing data to L1
   - Per-byte cost
   - Additional overhead

### Total Transaction Cost
```
totalCost = (computationalGas * computationalGasPrice) + (pubdataBytes * pubdataPrice)
```

### Gas Optimization Tips
```solidity
// ❌ Inefficient: High pubdata cost
function storeArray(uint256[] calldata data) external {
    for (uint i = 0; i < data.length; i++) {
        storage[i] = data[i];  // Each write = pubdata
    }
}

// ✅ Efficient: Lower pubdata cost
function storeData(uint256 data) external {
    counter++;
    storage[counter] = data;  // Single write = less pubdata
}
```

## Priority Fees (EIP-1559)

### Fee Structure
```
baseFee = current network base fee
priorityFee = min(maxPriorityFeePerGas, maxFeePerGas - baseFee)
totalFee = (baseFee + priorityFee) * gasUsed
```

### Setting Transaction Fees
```solidity
// Legacy gas price
gasPrice = 50 gwei

// EIP-1559 fees
maxFeePerGas = 100 gwei        // Max willing to pay
maxPriorityFeePerGas = 2 gwei  // Priority fee
```

## L1 <> L2 Transactions

### Priority Transactions (L1 → L2)
- Initiated on Ethereum L1
- Executed on zkSync L2
- Provides atomicity guarantees
- Used for bridge operations

### Regular Transactions (L2)
- Initiated and executed on L2
- Faster and cheaper
- Standard development workflow

## Best Practices

1. **Use Legacy Transactions for**
   - Regular contract calls
   - Simple transfers
   - Maximum compatibility

2. **Use EIP-712 Transactions for**
   - Gasless transactions (with paymaster)
   - Account abstraction implementations
   - Advanced use cases

3. **Optimize Gas with**
   - Efficient storage usage
   - Batch operations
   - Data compression

4. **Paymaster Implementation**
   - Validate sender permissions
   - Handle gas refunds correctly
   - Implement rate limiting

## Resources

- [zkSync Docs - Transactions](https://docs.zksync.io/build/developer-reference/transactions)
- [zkSync Account Abstraction](https://docs.zksync.io/build/developer-reference/account-abstraction)
- [Paymaster Contracts](https://docs.zksync.io/build/developer-reference/account-abstraction/paymasters)
