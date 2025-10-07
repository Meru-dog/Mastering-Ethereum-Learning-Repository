// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract FibonacciBalance {
    address public fibonacciLibrary;
    // 現在のフィボナッチ数
    uint256 public calculatedFibNumber;
    // フィボナッチ開始位置
    uint256 public start = 3;
    uint256 public withdrawalCounter;

    // フィボナッチ関数のセレクタ（旧 sha3 → keccak256）
    bytes4 constant fibsig = bytes4(keccak256("setFibonacci(uint256)"));

    // constructor - イーサとライブラリアドレスを受け取れるように
    constructor(address _fibonacciLibrary) payable {
        fibonacciLibrary = _fibonacciLibrary;
    }

    function withdraw() public {
        withdrawalCounter += 1;

        // ライブラリの setFibonacci(uint256) を自コントラクトの文脈で実行
        (bool ok, ) = fibonacciLibrary.delegatecall(
            abi.encodeWithSelector(fibsig, withdrawalCounter)
        );
        require(ok, "delegatecall failed");

        // 計算結果に応じて送金
        (bool sent, ) = payable(msg.sender).call{value: calculatedFibNumber * 1 ether}("");
        require(sent, "send failed");
    }

    // 任意のライブラリ関数にフォールバック（旧無名→fallback、可視性/支払可指定）
    fallback() external payable {
        (bool ok, ) = fibonacciLibrary.delegatecall(msg.data);
        require(ok, "delegatecall failed");
    }
}