// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {CounterZkSync} from "../src/CounterZkSync.sol";

contract DeployCounterZkSync is Script {
    function run() external returns (CounterZkSync) {
        vm.startBroadcast();
        CounterZkSync counter = new CounterZkSync();
        vm.stopBroadcast();
        
        return counter;
    }
}
