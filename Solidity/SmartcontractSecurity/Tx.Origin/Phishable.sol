// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract Phishable {
    address public owner;

    constructor(address _owner) {
        owner = _owner;
    }

    // コントラクトに Ether を受け取る
    receive() external payable {}

    // 脆弱性を残す：tx.origin を用いた認可チェック（フィッシングに弱い）
    function withdrawAll(address payable _recipient) public {
        require(tx.origin == owner, "only owner (tx.origin)");
        _recipient.transfer(address(this).balance);
    }
}