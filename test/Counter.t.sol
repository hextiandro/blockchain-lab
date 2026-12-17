// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Counter} from "../src/Counter.sol";

contract CounterTest is Test {
    Counter public counter;
    uint256 private constant NUMBER_SLOT = 0;

    function _readNumber() internal view returns (uint256) {
        bytes32 raw = vm.load(address(counter), bytes32(NUMBER_SLOT));
        return uint256(raw);
    }

    function setUp() public {
        counter = new Counter();
    }

    function test_Increment() public {
        counter.increment();
        uint256 number = _readNumber();

        assertEq(number, 1);
    }

    function test_Decrement() public {
        counter.increment();
        counter.decrement();
        uint256 number = _readNumber();

        assertEq(number, 0);
    }

    function test_DecrementAtZeroReverts() public {
        vm.expectRevert(bytes("Number must be > 0"));
        counter.decrement();
        uint256 number = _readNumber();

        assertEq(number, 0);
    }

    function test_InitialCounterIsZero() public view {
        uint256 number = _readNumber();

        assertEq(number, 0);
    }
}
