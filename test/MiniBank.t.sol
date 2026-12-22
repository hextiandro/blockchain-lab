// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {MiniBank} from "../src/MiniBank.sol";

contract RejectingReceiver {
    MiniBank public miniBank;

    constructor(MiniBank _miniBank) {
        miniBank = _miniBank;
    }

    function depositIntoBank(uint256 amountToDeposit) external {
        miniBank.deposit{value: amountToDeposit}();
    }

    function withdrawFromBank(uint256 amountToWithdraw) external {
        miniBank.withdraw(amountToWithdraw);
    }

    receive() external payable {
        revert("RejectingReceiver: no acepta ETH");
    }
}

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

    function test_PartialWithdrawUpdatesBankAndWalletBalances() public {
        vm.prank(alice);
        miniBank.deposit{value: 10 ether}();
        vm.prank(alice);
        miniBank.withdraw(4 ether);
        uint256 aliceBankBalance = miniBank.balanceOf(alice);
        assertEq(aliceBankBalance, 6 ether);
        assertEq(alice.balance, 4 ether);
    }

    function test_FullWithdrawUpdatesBankBalanceToZero() public {
        vm.prank(alice);
        miniBank.deposit{value: 10 ether}();
        vm.prank(alice);
        miniBank.withdraw(10 ether);
        uint256 aliceBankBalance = miniBank.balanceOf(alice);
        assertEq(aliceBankBalance, 0 ether);
        assertEq(alice.balance, 10 ether);
    }

    function test_WithdrawalAffectsOnlyCallerBalance() public {
        vm.prank(alice);
        miniBank.deposit{value: 10 ether}();
        vm.prank(john);
        miniBank.deposit{value: 10 ether}();
        vm.prank(alice);
        miniBank.withdraw(4 ether);

        assertEq(miniBank.balanceOf(alice), 6 ether);
        assertEq(alice.balance, 4 ether);
        assertEq(miniBank.balanceOf(john), 10 ether);
        assertEq(john.balance, 0);
    }

    function test_WithdrawMoreThanAvailableRevertWithInsufficientBalanceError() public {
        vm.prank(alice);
        miniBank.deposit{value: 10 ether}();
        vm.expectRevert(abi.encodeWithSelector(MiniBank.InsufficientBalance.selector, 15 ether, 10 ether));
        vm.prank(alice);
        miniBank.withdraw(15 ether);
    }

    function test_WithdrawZeroRevertWithInvalidValueError() public {
        vm.prank(alice);
        miniBank.deposit{value: 10 ether}();
        vm.expectRevert(abi.encodeWithSelector(MiniBank.InvalidValue.selector));
        vm.prank(alice);
        miniBank.withdraw(0);
    }

    function test_SuccessfulWithdrawEmitWithdrawnEvent() public {
        vm.prank(alice);
        miniBank.deposit{value: 10 ether}();

        vm.expectEmit(true, false, false, true, address(miniBank));
        emit MiniBank.Withdrawn(alice, 2 ether);

        vm.prank(alice);
        miniBank.withdraw(2 ether);
    }

    function test_ContractBalanceEqualsSumOfDepositsAfterWithdraw() public {
        vm.prank(alice);
        miniBank.deposit{value: 5 ether}();
        vm.prank(john);
        miniBank.deposit{value: 4 ether}();

        vm.prank(alice);
        miniBank.withdraw(2 ether);
        vm.prank(john);
        miniBank.withdraw(1 ether);

        uint256 aliceAndJohnBalance = miniBank.balanceOf(alice) + miniBank.balanceOf(john);

        assertEq(address(miniBank).balance, aliceAndJohnBalance);
    }

    function test_WithdrawToRejectingReceiverRevertsAndKeepsBalance() public {
        RejectingReceiver rejectingReceiver = new RejectingReceiver(miniBank);

        vm.deal(address(rejectingReceiver), 10 ether);

        rejectingReceiver.depositIntoBank(5 ether);

        vm.expectRevert(abi.encodeWithSelector(MiniBank.FailedPayment.selector));
        rejectingReceiver.withdrawFromBank(2 ether);

        assertEq(miniBank.balanceOf(address(rejectingReceiver)), 5 ether);
    }
}
