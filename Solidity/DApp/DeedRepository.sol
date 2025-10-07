// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/// @title DeedRepository (ERC-721 based)
/// @notice 各DeedをNFTとしてミントする最新設計
contract DeedRepository is ERC721URIStorage, Ownable {
    uint256 public deedCount;

    event DeedIssued(uint256 indexed deedId, address indexed to, string tokenURI_);

    constructor() ERC721("Deed", "DEED") {}

    /// @notice DeedをNFTとして発行
    /// @param to 受取アドレス
    /// @param tokenURI_ メタデータURI（空文字も可）
    function issueDeed(address to, string memory tokenURI_) external onlyOwner returns (uint256) {
        deedCount += 1;
        uint256 id = deedCount;

        _safeMint(to, id);
        if (bytes(tokenURI_).length != 0) {
            _setTokenURI(id, tokenURI_);
        }

        emit DeedIssued(id, to, tokenURI_);
        return id;
    }

    /// @notice 旧来の「deedの所有者取得」相当
    function deedOwner(uint256 id) external view returns (address) {
        return ownerOf(id);
    }
}