// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

library SafeMath {
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        if (a == 0) return 0;
        uint256 c = a * b;
        assert(c / a == b);
        return c;
    }

    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        // 0除算は ^0.8 で自動revert
        uint256 c = a / b;
        return c;
    }

    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        assert(b <= a);
        return a - b;
    }

    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        assert(c >= a);
        return c;
    }
}

contract TimeLock {
    using SafeMath for uint256; // 型をuint256に揃える

    mapping(address => uint256) public balances;
    mapping(address => uint256) public lockTime;

    // 預け入れ
    function deposit() public payable {
        balances[msg.sender] = balances[msg.sender].add(msg.value);
        lockTime[msg.sender] = block.timestamp.add(1 weeks); // now -> block.timestamp
    }

    // ロック延長
    function increaseLockTime(uint256 _secondsToIncrease) public {
        lockTime[msg.sender] = lockTime[msg.sender].add(_secondsToIncrease);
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