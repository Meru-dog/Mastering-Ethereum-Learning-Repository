// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

// 暗号化コントラクト
contract Rot13Encryption {
    event Result(string convertedString);

    // rot13 - 文字列を暗号化する
    function rot13Encrypt(string memory text) public {
        uint256 length = bytes(text).length;
        for (uint256 i = 0; i < length; i++) {
            bytes1 char = bytes(text)[i];
            // 文字列を変更するためのインラインアセンブリ
            assembly {
                // 先頭バイトを取得
                char := byte(0, char)
                // 文字が [n(0x6E), z(0x7A)] の場合は折り返し計算
                if and(gt(char, 0x6D), lt(char, 0x7B)) {
                    // 'z' を超える分を 'a' 起点に折り返す
                    char := sub(0x60, sub(0x7A, char))
                }
                // スペース(0x20)以外は +13
                if iszero(eq(char, 0x20)) {
                    mstore8(add(add(text, 0x20), i), add(char, 13))
                }
            }
        }
        emit Result(text);
    }

    // rot13 - 文字列の復号化
    function rot13Decrypt(string memory text) public {
        uint256 length = bytes(text).length;
        for (uint256 i = 0; i < length; i++) {
            bytes1 char = bytes(text)[i];
            assembly {
                char := byte(0, char)
                // 文字が [a(0x61), m(0x6D)] の場合は逆方向の折り返し計算
                if and(gt(char, 0x60), lt(char, 0x6E)) {
                    char := add(0x7B, sub(char, 0x61))
                }
                // スペース以外は -13
                if iszero(eq(char, 0x20)) {
                    mstore8(add(add(text, 0x20), i), sub(char, 13))
                }
            }
        }
        emit Result(text);
    }
}