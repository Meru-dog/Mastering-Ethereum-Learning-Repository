// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract Roulette {
    uint256 public pastBlockTime; // 1ブロックにつき1ベット

    // コントラクトの初期資金
    constructor() payable {}

    // ベット用フォールバック
    fallback() external payable {
        require(msg.value == 10 ether, "bet is 10 ether");
        require(block.timestamp != pastBlockTime, "one tx per block");
        pastBlockTime = block.timestamp;

        // 当たり：現在時刻 % 15 == 0
        if (block.timestamp % 15 == 0) {
            (bool ok, ) = payable(msg.sender).call{value: address(this).balance}("");
            require(ok, "payout failed");
        }
    }

    // 受け取り専用（誤送金など）
    receive() external payable {}
}