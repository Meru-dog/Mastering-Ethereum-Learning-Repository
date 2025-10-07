// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract Lotto {
    bool public payedOut = false;
    address payable public winner;   // 勝者のアドレス
    uint256 public winAmount;        // 当選金額（wei）

    function sendToWinner() public {
        require(!payedOut);
        // 脆弱性を残す：sendを使用し、戻り値（bool）も無視
        winner.send(winAmount);
        payedOut = true;
    }

    function withdrawLeftOver() public {
        require(payedOut);
        // 脆弱性を残す：誰でも呼べ、コントラクト残高の全額を呼び出し元に送る
        payable(msg.sender).send(address(this).balance);
    }

    // 入金を受け取れるように
    receive() external payable {}
}