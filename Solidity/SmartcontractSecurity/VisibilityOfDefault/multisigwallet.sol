// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract WalletLibrary is WalletEvents {

    ...

    // METHODS

    ...

    // コンストラクタには、保護された「onlymanyowners」のトランザクション
    // を実行するのに必要な数にシグニチャ、およびそれらを確認できるアドレスの選択が与えられる
    function initMultiowned(address[] _owners, uint _required) {
        m_numOwners = _owners.length + 1;
        m_owners[1] = uint(msg.sender);
        m_ownerIndex[uint(msg.sender)] = 1;
        for (uint i = 0; i < _owners.length; ++i)
        {
            m_owners[2 + i] = uint(_owners[i]);
            m_ownerIndex[uint(_owners[i])] = 2 + i;
        }
    m_required = _required;
    }

    ...

    // コンストラクタ　- owner の配列を multiowned に、
    // 日数制限を initDayLimit に渡す
    function initWallet(address[] _owners, uint _required, uint _daylimit) {
        initDaylimit(_daylimit);
        initMultiowned(_owners, _required);
    }
}