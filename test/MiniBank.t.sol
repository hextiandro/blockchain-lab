// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {MiniBank} from "../src/MiniBank.sol";

contract MiniBankTest is Test {
    MiniBank public miniBank;
    address alice;
    address john;

    function setUp() public {
        miniBank = new MiniBank();
        alice = makeAddr("alice");
        john = makeAddr("john");
        vm.deal(alice, 10 ether);
        vm.deal(john, 10 ether);
    }

    function test_DepositUpdateUserBalance() public {
        vm.prank(alice);
        miniBank.deposit{value: 1 ether}();
        uint256 aliceBankBalance = miniBank.balanceOf(alice);
        assertEq(alice.balance, 9 ether);
        assertEq(aliceBankBalance, 1 ether);
    }

    function test_MultipleDepositsAccumulateUserBalance() public {
        vm.prank(alice);
        miniBank.deposit{value: 2 ether}();
        vm.prank(alice);
        miniBank.deposit{value: 3 ether}();
        uint256 aliceBankBalance = miniBank.balanceOf(alice);
        assertEq(alice.balance, 5 ether);
        assertEq(aliceBankBalance, 5 ether);
    }

    function test_DifferentUserDepositsAreIndependent() public {
        vm.prank(alice);
        miniBank.deposit{value: 2 ether}();
        vm.prank(john);
        miniBank.deposit{value: 3 ether}();
        uint256 aliceBankBalance = miniBank.balanceOf(alice);
        uint256 johnBankBalance = miniBank.balanceOf(john);

        assertEq(aliceBankBalance, 2 ether);
        assertEq(johnBankBalance, 3 ether);
        assertEq(alice.balance, 8 ether);
        assertEq(john.balance, 7 ether);
    }

    function test_DepositZeroRevertWithCustomError() public {
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(MiniBank.InvalidValue.selector));
        miniBank.deposit{value: 0 ether}();
    }

    function test_DepositEmitEventWithRightValues() public {
        vm.expectEmit(true, false, false, true, address(miniBank));
        emit MiniBank.Deposited(alice, 2 ether);
        vm.prank(alice);
        miniBank.deposit{value: 2 ether}();
    }

    function test_ContractBalanceEqualsSumOfDeposits() public {
        vm.prank(alice);
        miniBank.deposit{value: 2 ether}();
        vm.prank(john);
        miniBank.deposit{value: 3 ether}();

        uint256 aliceAndJohnBalance = miniBank.balanceOf(alice) + miniBank.balanceOf(john);

        assertEq(address(miniBank).balance, aliceAndJohnBalance);
    }
}
