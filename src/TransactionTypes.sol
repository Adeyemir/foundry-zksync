// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title zkSync Transaction Types Guide
 * @notice Understanding different transaction types on zkSync Era
 * 
 * zkSync Era supports two main types of transactions:
 * 1. Legacy Transactions (Type 0) - Standard EVM transactions
 * 2. EIP-712 Transactions (Type 0x71) - zkSync-specific transactions for Account Abstraction
 */

/**
 * TRANSACTION TYPE 0: Legacy Transactions
 * =========================================
 * Standard Ethereum transaction format
 * Used for regular contract calls and transfers
 * 
 * Structure:
 * - nonce: Transaction count for sender
 * - gasPrice: Gas price in wei
 * - gasLimit: Maximum gas units
 * - to: Recipient address
 * - value: ETH amount in wei
 * - data: Contract call data
 * - v, r, s: Signature components
 */

/**
 * TRANSACTION TYPE 0x71: EIP-712 Transactions
 * =============================================
 * zkSync-specific transaction type for Account Abstraction
 * Enables sponsored transactions and custom validation logic
 * 
 * Key Features:
 * - maxFeePerGas: Maximum fee per gas unit
 * - maxPriorityFeePerGas: Priority fee per gas
 * - paymaster: Optional paymaster contract address
 * - paymasterInput: Data for paymaster contract
 * - factoryDeps: Factory contract dependencies for CREATE2
 * - customSignature: Custom signature data
 */

interface IPaymaster {
    /**
     * @notice Called by zkSync to validate if paymaster approves payment
     * @param txHash Hash of the transaction
     * @param txEncoding Encoded transaction data
     * @return MAGIC if validation succeeds
     */
    function validateAndPayForPaymasterTransaction(
        bytes32 txHash,
        bytes32 txEncoding
    ) external returns (bytes4);

    /**
     * @notice Called after transaction execution
     * @param txHash Hash of the transaction
     * @param txEncoding Encoded transaction data
     */
    function postTransaction(
        bytes32 txHash,
        bytes32 txEncoding
    ) external;
}

interface IAccount {
    /**
     * @notice Validates transaction and returns validation data
     * @param txHash Hash of the transaction
     * @param txEncoding Encoded transaction data
     * @return validationData Validation result
     */
    function validateTransaction(
        bytes32 txHash,
        bytes32 txEncoding
    ) external returns (bytes4);

    /**
     * @notice Executes the transaction
     * @param txHash Hash of the transaction
     * @param txEncoding Encoded transaction data
     */
    function executeTransaction(
        bytes32 txHash,
        bytes32 txEncoding
    ) external;
}

/**
 * COMPARISON: Legacy vs EIP-712 Transactions
 * ===========================================
 * 
 * Legacy (Type 0):
 * ✓ Compatible with standard Ethereum tools
 * ✓ Works with standard EOA wallets
 * ✗ No account abstraction support
 * ✗ No custom validation logic
 * ✗ Cannot use paymasters
 * 
 * EIP-712 (Type 0x71):
 * ✓ Full account abstraction support
 * ✓ Can use paymasters for fee sponsorship
 * ✓ Custom validation and execution logic
 * ✓ Better gas efficiency for specific use cases
 * ✗ Requires zkSync-compatible tools
 * ✗ Not compatible with standard Ethereum clients
 */

/**
 * PAYMASTER PATTERNS
 * ==================
 * 
 * 1. General Paymaster
 *    - Sponsors transactions for anyone
 *    - Validates transactions and refunds gas
 * 
 * 2. Allowlist Paymaster
 *    - Only sponsors whitelisted addresses
 *    - Checks address against allowlist
 * 
 * 3. Time-locked Paymaster
 *    - Sponsors transactions during specific time windows
 *    - Useful for batch processing
 * 
 * 4. Token Paymaster
 *    - Accepts ERC20 tokens as payment
 *    - Swaps tokens for ETH to pay gas
 */

/**
 * GAS CONSIDERATIONS
 * ==================
 * 
 * zkSync Era Gas Metrics:
 * - Computational Gas: Standard EVM gas
 * - Pubdata Gas: Cost of data published to L1
 * 
 * Optimization Strategies:
 * 1. Use storage efficiently to reduce pubdata
 * 2. Batch transactions to amortize L1 costs
 * 3. Use calldata instead of storage when possible
 * 4. Leverage paymasters for sponsored transactions
 */

/**
 * TRANSACTION PRIORITY FEES
 * ==========================
 * 
 * zkSync supports EIP-1559 style fees:
 * - maxFeePerGas: Maximum fee per gas
 * - maxPriorityFeePerGas: Priority fee per gas
 * 
 * Fee Calculation:
 * baseFee = current network base fee
 * priorityFee = min(maxPriorityFeePerGas, maxFeePerGas - baseFee)
 * totalFee = (baseFee + priorityFee) * gasUsed
 */

/**
 * L1 <> L2 TRANSACTIONS
 * ====================
 * 
 * Priority Transactions (L1 -> L2):
 * - Initiated on L1, executed on L2
 * - Provides atomicity guarantees
 * - Useful for bridge operations
 * 
 * Regular L2 Transactions:
 * - Initiated and executed on L2
 * - Faster and cheaper
 * - Standard development workflow
 */

contract TransactionTypesExample {
    address public owner;

    event TransactionReceived(address indexed from, uint256 amount, bytes data);

    constructor() {
        owner = msg.sender;
    }

    /**
     * @notice Example function that can be called via any transaction type
     * @param data Arbitrary data
     */
    function processTransaction(bytes calldata data) external payable {
        emit TransactionReceived(msg.sender, msg.value, data);
    }

    /**
     * @notice Get contract information
     */
    function getInfo() external view returns (address, uint256) {
        return (owner, address(this).balance);
    }
}
