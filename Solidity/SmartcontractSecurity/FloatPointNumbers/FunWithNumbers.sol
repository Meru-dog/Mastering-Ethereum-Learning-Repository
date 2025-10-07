// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract FunWithNumbers {
    uint256 public constant tokensPerEth = 10;
    uint256 public constant weiPerEth = 1e18;
    mapping(address => uint256) public balances;

    function buyTokens() public payable {
        // ★脆弱性を意図的に残す：先に割り算→切り捨てで端数が消える
        uint256 tokens = (msg.value / weiPerEth) * tokensPerEth;
        balances[msg.sender] += tokens;
    }

    function sellToken(uint256 tokens) public {
        require(balances[msg.sender] >= tokens, "insufficient tokens");

        // いくら返すか（ここも整数除算で切り捨てが生じる設計を維持）
        uint256 eth = tokens / tokensPerEth;

        // CEI：先に状態更新（revert時はロールバックされる）
        balances[msg.sender] -= tokens;

        // 送金：戻り値チェックを追加（silent failure を防止）
        (bool ok, ) = payable(msg.sender).call{value: eth * weiPerEth}("");
        require(ok, "ETH transfer failed");
    }

    // テスト用に資金投入を受けられるように
    receive() external payable {}
}