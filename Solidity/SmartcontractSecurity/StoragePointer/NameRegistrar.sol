// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract NameRegistrar {
    bool public unlocked = false; // デフォルトはロック

    struct NameRecord {
        bytes32 name;
        address mappedAddress;
    }

    // 登録者 => レコード
    mapping(address => NameRecord) public registeredNameRecord;
    // 名前ハッシュ => アドレス解決
    mapping(bytes32 => address) public resolve;

    // ★ 脆弱な「コンストラクタもどき」：誰でも呼べる公開関数
    // 本来 constructor にすべき初期化を、コントラクト名と同名の public 関数で定義
    // => だれでも後から呼び出して unlocked を true にできる
    function NameRegistrar() public {
        unlocked = true;
    }

    function register(bytes32 _name, address _mappedAddress) public {
        // 新しい NameRecord を作成（data location は memory）
        NameRecord memory newRecord;
        newRecord.name = _name;
        newRecord.mappedAddress = _mappedAddress;

        // 先に代入しているが、下の require に失敗すれば全体が revert される
        resolve[_name] = _mappedAddress;
        registeredNameRecord[msg.sender] = newRecord;

        // ロック解除済みでないと登録不可（※revertで上の書き込みは取り消される）
        require(unlocked, "registrar locked");
    }
}