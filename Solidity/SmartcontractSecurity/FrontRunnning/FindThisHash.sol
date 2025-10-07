// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract FindThisHash {
    // 適切な32バイトの定数に置き換えてください（例はダミー）
    bytes32 public constant HASH =
        0xaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa;

    // ^0.8 では constructor に可視性は不要
    constructor() payable {}

    function solve(string memory solution) public {
        // keccak256(abi.encodePacked(...)) を使用（sha3は非推奨）
        require(HASH == keccak256(abi.encodePacked(solution)), "wrong preimage");

        (bool ok, ) = payable(msg.sender).call{value: 1000 ether}("");
        require(ok, "payout failed");
    }
}