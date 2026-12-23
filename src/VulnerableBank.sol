// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract VulnerableBank {
    mapping(address => uint256) public balanceOf;

    event Deposited(address indexed account, uint256 amount);
    event Withdrawn(address indexed account, uint256 amount);

    error InvalidValue();
    error FailedPayment();

    function deposit() public payable {
        if (msg.value == 0) {
            revert InvalidValue();
        }

        balanceOf[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    function withdraw() public {
        uint256 amount = balanceOf[msg.sender];
        if (amount == 0) {
            revert InvalidValue();
        }
        (bool sent,) = msg.sender.call{value: amount}("");
        emit Withdrawn(msg.sender, amount);

        balanceOf[msg.sender] = 0;

        if (!sent) {
            revert FailedPayment();
        }
    }
}
