// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract EtherStore {
    // ミューテックス（再入防止フラグ）
    bool private reEntrancyMutex = false;

    uint256 public withdrawalLimit = 1 ether;
    mapping(address => uint256) public lastWithdrawTime;
    mapping(address => uint256) public balances;

    // 入金
    function depositFunds() public payable {
        balances[msg.sender] += msg.value;
    }

    // 出金（ミューテックス＋CEI順序）
    function withdrawFunds(uint256 _weiToWithdraw) public {
        // Checks
        require(!reEntrancyMutex, "reentrancy");
        require(balances[msg.sender] >= _weiToWithdraw, "insufficient");
        require(_weiToWithdraw <= withdrawalLimit, "over limit");
        require(
            block.timestamp >= lastWithdrawTime[msg.sender] + 1 weeks,
            "cooldown"
        );

        // Effects（先に自分の状態を更新）
        balances[msg.sender] -= _weiToWithdraw;
        lastWithdrawTime[msg.sender] = block.timestamp;

        // Interactions（外部呼出し直前にロック）
        reEntrancyMutex = true;
        (bool ok, ) = payable(msg.sender).call{value: _weiToWithdraw}("");
        require(ok, "send failed");
        reEntrancyMutex = false;
    }
}