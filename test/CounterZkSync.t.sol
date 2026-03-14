// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {CounterZkSync} from "../src/CounterZkSync.sol";

contract CounterZkSyncTest is Test {
    CounterZkSync public counter;

    function setUp() public {
        counter = new CounterZkSync();
    }

    function test_IncrementCounter() public {
        assertEq(counter.getCount(), 0);
        counter.increment();
        assertEq(counter.getCount(), 1);
    }

    function test_IncrementByAmount() public {
        counter.incrementBy(5);
        assertEq(counter.getCount(), 5);
        counter.incrementBy(3);
        assertEq(counter.getCount(), 8);
    }

    function test_DecrementCounter() public {
        counter.incrementBy(5);
        counter.decrement();
        assertEq(counter.getCount(), 4);
    }

    function test_ResetCounter() public {
        counter.incrementBy(10);
        assertEq(counter.getCount(), 10);
        counter.reset();
        assertEq(counter.getCount(), 0);
    }

    function test_OnlyOwnerCanReset() public {
        counter.incrementBy(5);
        
        // Try to reset as non-owner
        vm.prank(address(0x123));
        vm.expectRevert("Only owner can call this");
        counter.reset();
    }

    function test_FuzzIncrement(uint8 amount) public {
        counter.incrementBy(amount);
        assertEq(counter.getCount(), amount);
    }

    function test_DecrementBelowZeroReverts() public {
        vm.expectRevert("Count cannot go below 0");
        counter.decrement();
    }
}
