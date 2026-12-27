// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract SafeToken {
    mapping(address => uint256) balances;
    uint256 public totalSupply;

    error InsufficientBalance(uint256 required, uint256 available);

    constructor(uint256 _initialSupply) {
        totalSupply = _initialSupply;
        balances[msg.sender] = totalSupply;
    }

    function transfer(address _to, uint256 _value) public returns (bool) {
        if (balances[msg.sender] < _value) {
            revert InsufficientBalance(_value, balances[msg.sender]);
        }
        balances[msg.sender] -= _value;
        balances[_to] += _value;
        return true;
    }

    function balanceOf(address _owner) public view returns (uint256 balance) {
        return balances[_owner];
    }
}
