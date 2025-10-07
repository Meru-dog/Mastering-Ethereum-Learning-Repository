// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
}

contract DistributeTokens {
    address public owner;                  // デプロイ時に設定
    address[] public investors;            // 投資家の配列（無制限に増える）
    uint256[] public investorTokens;       // 各投資家のトークン数量
    IERC20 public token;                   // 配布対象トークン

    // デプロイ時にトークンアドレスを指定
    constructor(IERC20 _token) {
        owner = msg.sender;
        token = _token;
    }

    // 投資額の5倍をトークンとして記録（制限・検証なし）
    function invest() public payable {
        investors.push(msg.sender);
        investorTokens.push(msg.value * 5); // Wei の5倍をそのまま記録
    }

    // 所有者のみ実行可能。全員に一括配布（配列が大きいとガスで失敗しうる）
    function distribute() public {
        require(msg.sender == owner, "only owner");
        for (uint256 i = 0; i < investors.length; i++) {
            transferToken(investors[i], investorTokens[i]);
        }
    }

    // ここでは戻り値や失敗時の扱いを無視（SafeERC20等は使わない）
    function transferToken(address to, uint256 amount) internal {
        token.transfer(to, amount);
    }
}