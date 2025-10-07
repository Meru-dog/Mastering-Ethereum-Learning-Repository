// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract TimeLock {
    mapping(address => uint256) public balances;
    mapping(address => uint256) public lockTime;

    // Etherを預け入れる
    function deposit() public payable {
        balances[msg.sender] += msg.value;
        lockTime[msg.sender] = block.timestamp + 1 weeks;
    }

    // ロック時間を延長する
    function increaseLockTime(uint256 _secondsToIncrease) public {
        lockTime[msg.sender] += _secondsToIncrease;
    }

    // 引き出し
    function withdraw() public {
        require(balances[msg.sender] > 0, "no balance");
        require(block.timestamp > lockTime[msg.sender], "still locked");

        uint256 balance = balances[msg.sender];
        balances[msg.sender] = 0;

        (bool ok, ) = payable(msg.sender).call{value: balance}("");
        require(ok, "transfer failed");
    }
}