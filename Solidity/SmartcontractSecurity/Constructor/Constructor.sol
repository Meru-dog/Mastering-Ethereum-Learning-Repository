// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract OwnerWallet {
    address public owner;

    // constructor
    constructor(address _owner) {
        owner = _owner;
    }

    // Fallback: 意図しないコールにも資金を受け取る
    fallback() external payable {}

    // 受け取り専用
    receive() external payable {}

    // 所有者だけが資金を引き出せる
    function withdraw() public {
        require(msg.sender == owner, "only owner");

        (bool ok, ) = payable(msg.sender).call{value: address(this).balance}("");
        require(ok, "withdraw failed"); // ← 戻り値をチェック
    }
}