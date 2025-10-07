// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract owned {
    address payable owner;

    // オーナー設定
    constructor() {
        owner = payable(msg.sender);
    }

    // アクセス制御修飾子
    modifier onlyOwner() {
        require(msg.sender == owner, "Only the contract owner can call this function");
        _;
    }
}

contract mortal is owned {
    // コントラクト破棄（※EIP-6780以降は挙動が一部変更されています）
    function destroy() public onlyOwner {
        selfdestruct(owner);
    }
}

contract Faucet is mortal {
    event Withdrawal(address indexed to, uint amount);
    event Deposit(address indexed from, uint amount);

    // 要求する人にイーサを与える
    function withdraw(uint withdraw_amount) public {
        // 引き出し額を制限する
        require(withdraw_amount <= 0.1 ether, "Over cap");
        require(address(this).balance >= withdraw_amount, "Insufficient balance in faucet for withdrawal request");

        // リクエストしたアドレスに送金する
        payable(msg.sender).transfer(withdraw_amount);
        emit Withdrawal(msg.sender, withdraw_amount);
    }

    // 入金受け取り
    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }
}