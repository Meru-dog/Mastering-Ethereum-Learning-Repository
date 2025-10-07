// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract IcoToken is ERC20, Ownable {
    bool public isFinalized = false;

    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initialSupply_
    ) ERC20(name_, symbol_) {
        _mint(msg.sender, initialSupply_);
    }

    function finalize() external onlyOwner {
        require(!isFinalized, "already finalized");
        isFinalized = true; // ← 代入
    }

    // finalize 前は転送不可
    function transfer(address to, uint256 amount)
        public
        override
        returns (bool)
    {
        require(isFinalized, "ICO not finalized");
        return super.transfer(to, amount);
    }

    // allowance 経由の転送も同じ制約に
    function transferFrom(address from, address to, uint256 amount)
        public
        override
        returns (bool)
    {
        require(isFinalized, "ICO not finalized");
        return super.transferFrom(from, to, amount);
    }
}