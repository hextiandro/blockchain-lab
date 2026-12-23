// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract MiniBank {
    mapping(address => uint256) public balanceOf;

    event Deposited(address indexed account, uint256 amount);
    event Withdrawn(address indexed account, uint256 amount);

    error InvalidValue();
    error InsufficientBalance(uint256 requested, uint256 available);
    error FailedPayment();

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

    function withdraw(uint256 amount) public {
        if (amount == 0) {
            revert InvalidValue();
        }
        if (amount > balanceOf[msg.sender]) {
            revert InsufficientBalance(amount, balanceOf[msg.sender]);
        }
        balanceOf[msg.sender] = balanceOf[msg.sender] - amount;
        emit Withdrawn(msg.sender, amount);
        (bool sent,) = msg.sender.call{value: amount}("");

        if (!sent) {
            revert FailedPayment();
        }
    }
}
