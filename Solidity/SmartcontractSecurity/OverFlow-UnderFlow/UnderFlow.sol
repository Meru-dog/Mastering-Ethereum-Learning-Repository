// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract Token {
    mapping(address => uint256) private balances;
    uint256 public totalSupply;

    // コンストラクタ
    constructor(uint256 _initialSupply) {
        balances[msg.sender] = _initialSupply;
        totalSupply = _initialSupply;
    }

    // トークン送金
    function transfer(address _to, uint256 _value) public returns (bool) {
        require(balances[msg.sender] >= _value, "insufficient balance");
        balances[msg.sender] -= _value;
        balances[_to] += _value;
        return true;
    }

    // 残高参照
    function balanceOf(address _owner) public view returns (uint256) {
        return balances[_owner];
    }
}