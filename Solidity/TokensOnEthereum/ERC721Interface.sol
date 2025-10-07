// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/// @title ERC721 Non-Fungible Token Standard, basic interface
/// @dev See https://eips.ethereum.org/EIPS/eip-721
interface ERC721 /* is ERC165 */ {
    /// @dev This emits when ownership of any NFT changes by any mechanism.
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);

    /// @dev This emits when the approved address for an NFT is changed or reaffirmed.
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);

    /// @dev This emits when an operator is enabled or disabled for an owner.
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    /// @notice Count all NFTs assigned to an owner.
    function balanceOf(address owner) external view returns (uint256 balance);

    /// @notice Find the owner of an NFT.
    function ownerOf(uint256 tokenId) external view returns (address owner);

    /// @notice Transfers the ownership of an NFT.
    function safeTransferFrom(address from, address to, uint256 tokenId) external;

    /// @notice Transfers the ownership of an NFT (with data parameter).
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes calldata data) external;

    /// @notice Transfer ownership of an NFT (unsafe).
    function transferFrom(address from, address to, uint256 tokenId) external;

    /// @notice Change or reaffirm the approved address for an NFT.
    function approve(address to, uint256 tokenId) external;

    /// @notice Enable or disable approval for a third party ("operator") to manage all of caller's assets.
    function setApprovalForAll(address operator, bool approved) external;

    /// @notice Get the approved address for a single NFT.
    function getApproved(uint256 tokenId) external view returns (address operator);

    /// @notice Query if an operator is approved by a given owner.
    function isApprovedForAll(address owner, address operator) external view returns (bool);

    /// @dev ERC165: query if a contract implements an interface
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}