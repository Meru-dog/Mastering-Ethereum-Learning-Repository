// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract METoken is ERC20 {
    constructor() ERC20("Mastering Ethereum Token", "MET") {
        uint8 decimals_ = 2;
        uint256 initialSupply = 2100000000 * (10 ** uint256(decimals_));
        _mint(msg.sender, initialSupply);
    }
}