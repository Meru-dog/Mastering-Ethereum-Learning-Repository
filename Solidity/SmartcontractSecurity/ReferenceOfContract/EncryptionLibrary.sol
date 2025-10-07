// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "./Rot13Encryption.sol";

// 極秘情報を暗号化する
contract EncryptionContract {
    // 暗号化コントラクトの参照
    Rot13Encryption public encryptionLibrary;

    // コンストラクタ - ライブラリを初期化
    constructor(Rot13Encryption _encryptionLibrary) {
        encryptionLibrary = _encryptionLibrary;
    }

    function encryptPrivateData(string memory privateInfo) public {
        // 潜在的にここでいくつかの処理をする
        encryptionLibrary.rot13Encrypt(privateInfo);
    }
}