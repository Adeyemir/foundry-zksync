// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {TransactionTypesExample} from "../src/TransactionTypes.sol";

contract TransactionTypesTest is Test {
    TransactionTypesExample public txExample;

    function setUp() public {
        txExample = new TransactionTypesExample();
    }

    function test_ProcessTransaction() public {
        bytes memory data = abi.encode("test", uint256(42));
        
        vm.expectEmit(true, true, true, true);
        emit TransactionTypesExample.TransactionReceived(address(this), 0, data);
        
        txExample.processTransaction(data);
    }

    function test_ProcessTransactionWithValue() public {
        bytes memory data = abi.encode("payment", uint256(100));
        uint256 amount = 1 ether;
        
        vm.expectEmit(true, true, true, true);
        emit TransactionTypesExample.TransactionReceived(address(this), amount, data);
        
        txExample.processTransaction{value: amount}(data);
        assertEq(address(txExample).balance, amount);
    }

    function test_GetInfo() public {
        (address owner, uint256 balance) = txExample.getInfo();
        assertEq(owner, address(this));
        assertEq(balance, 0);
    }

    function test_MultipleTransactions() public {
        // Simulate multiple legacy transactions
        for (uint i = 0; i < 5; i++) {
            bytes memory data = abi.encode("batch", i);
            txExample.processTransaction(data);
        }
    }

    function test_TransactionWithLargeData() public {
        // Large data payload (represents pubdata gas)
        bytes memory largeData = new bytes(1024);
        for (uint i = 0; i < largeData.length; i++) {
            largeData[i] = bytes1(uint8(i % 256));
        }
        
        txExample.processTransaction(largeData);
    }
}
