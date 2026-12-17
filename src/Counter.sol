// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract Counter {
    uint256 private number;

    function increment() public {
        number++;
    }

    function decrement() public {
        require(number > 0, "Number must be > 0");
        number--;
    }
}
