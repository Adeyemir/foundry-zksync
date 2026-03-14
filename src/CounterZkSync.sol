// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract CounterZkSync {
    uint256 public count;
    address public owner;

    event CountIncremented(uint256 indexed newCount, address indexed caller);
    event CountReset(address indexed caller);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    constructor() {
        owner = msg.sender;
        count = 0;
    }

    /// @notice Increment the counter by 1
    function increment() public {
        count++;
        emit CountIncremented(count, msg.sender);
    }

    /// @notice Increment the counter by a custom amount
    function incrementBy(uint256 amount) public {
        count += amount;
        emit CountIncremented(count, msg.sender);
    }

    /// @notice Get the current count value
    function getCount() public view returns (uint256) {
        return count;
    }

    /// @notice Reset counter to 0 (owner only)
    function reset() public onlyOwner {
        count = 0;
        emit CountReset(msg.sender);
    }

    /// @notice Decrement the counter by 1
    function decrement() public {
        require(count > 0, "Count cannot go below 0");
        count--;
    }
}
