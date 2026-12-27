// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Token} from "../src/Token.sol";
import {SafeToken} from "../src/SafeToken.sol";

contract TokenTest is Test {
    address player;
    address receiver;
    uint256 constant INITIAL_SUPPLY = 1000;
    uint256 constant PLAYER_TOKEN = 20;
    uint256 constant AMOUNT_TO_TRANSFER = 21;

    Token public token;

    function setUp() public {
        player = makeAddr("player");
        receiver = makeAddr("receiver");

        token = new Token(INITIAL_SUPPLY);

        token.transfer(player, PLAYER_TOKEN);
    }

    function test_UnderflowGivesHugeBalance() public {
        vm.prank(player);
        token.transfer(receiver, AMOUNT_TO_TRANSFER);
        assertEq(token.balanceOf(player), UINT256_MAX);
        assertEq(token.balanceOf(receiver), AMOUNT_TO_TRANSFER);
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
    }
}

contract SafeTokenTest is Test {
    address player;
    address receiver;
    uint256 constant INITIAL_SUPPLY = 1000;
    uint256 constant PLAYER_TOKEN = 20;
    uint256 constant AMOUNT_TO_TRANSFER = 21;

    SafeToken public safeToken;

    function setUp() public {
        player = makeAddr("player");
        receiver = makeAddr("receiver");

        safeToken = new SafeToken(INITIAL_SUPPLY);

        safeToken.transfer(player, PLAYER_TOKEN);
    }

    function test_TransferMoreThanBalanceReverts() public {
        vm.expectRevert(
            abi.encodeWithSelector(
                SafeToken.InsufficientBalance.selector, AMOUNT_TO_TRANSFER, PLAYER_TOKEN
            )
        );
        vm.prank(player);
        safeToken.transfer(receiver, AMOUNT_TO_TRANSFER);
        assertEq(safeToken.totalSupply(), INITIAL_SUPPLY);
        assertEq(safeToken.balanceOf(player), PLAYER_TOKEN);
        assertEq(safeToken.balanceOf(receiver), 0);
    }
}
