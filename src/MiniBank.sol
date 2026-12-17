// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract MiniBank {
    mapping(address => uint256) public balanceOf;

    event Deposited(address indexed account, uint256 amount);
    error InvalidValue();

    function _requireNonZeroAmount() private {
        uint256 _value = msg.value;

        if (_value == 0) {
            revert InvalidValue();
        }
    }

    receive() external payable {
        deposit();
    }

    function deposit() public payable {
        _requireNonZeroAmount();

        balanceOf[msg.sender] = balanceOf[msg.sender] + msg.value;
        emit Deposited(msg.sender, msg.value);
    }
}
