// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract EtherStore {
    uint256 public withdrawalLimit = 1 ether;
    mapping(address => uint256) public lastWithdrawTime;
    mapping(address => uint256) public balances;

    // 送信者の残高を増加させる関数
    function depositFunds() public payable {
        balances[msg.sender] += msg.value;
    }

    // 送信者が引き出す wei の量を指定する関数
    function withdrawFunds(uint256 _weiToWithdraw) public {
        require(balances[msg.sender] >= _weiToWithdraw, "insufficient balance");
        require(_weiToWithdraw <= withdrawalLimit, "over limit");
        require(block.timestamp >= lastWithdrawTime[msg.sender] + 1 weeks, "cooldown");

        // 低レベルcallの正しい書式（戻り値を受けて判定）
        (bool ok, ) = payable(msg.sender).call{value: _weiToWithdraw}("");
        require(ok, "send failed");

        balances[msg.sender] -= _weiToWithdraw;
        lastWithdrawTime[msg.sender] = block.timestamp;
    }
}