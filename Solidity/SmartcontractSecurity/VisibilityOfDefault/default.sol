// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

// Solidity 0.8 系だとコンパイルエラーを起こすため、デフォルトのs脆弱性を残すことができない
contract HashForEther {
    function withdrawWinnings() public {
        // アドレスの下位32ビットが0なら「当たり」
        require(uint32(uint160(msg.sender)) == 0, "not a winner");
        _sendWinnings();
    }

    function _sendWinnings() internal {
        (bool ok, ) = payable(msg.sender).call{value: address(this).balance}("");
        require(ok, "send failed");
    }
}