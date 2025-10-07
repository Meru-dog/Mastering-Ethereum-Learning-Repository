// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract AuctionRepository is ReentrancyGuard {
    struct Auction {
        address seller;
        IERC721 token;
        uint256 tokenId;
        uint256 reservePrice;   // 最低落札価格（wei）
        uint64  endTime;        // UNIX秒
        address highestBidder;
        uint256 highestBid;
        bool    settled;
    }

    uint256 public auctionCount;
    mapping(uint256 => Auction) public auctions;

    event AuctionCreated(
        uint256 indexed auctionId,
        address indexed seller,
        address indexed token,
        uint256 tokenId,
        uint256 reservePrice,
        uint64 endTime
    );
    event BidPlaced(uint256 indexed auctionId, address indexed bidder, uint256 amount);
    event AuctionCancelled(uint256 indexed auctionId);
    event AuctionSettled(uint256 indexed auctionId, address winner, uint256 amount);

    /// @notice 出品（NFTはこのコントラクトにエスクロー）
    function createAuction(
        IERC721 token,
        uint256 tokenId,
        uint256 reservePrice,
        uint64  durationSeconds
    ) external returns (uint256 auctionId) {
        require(durationSeconds > 0, "duration=0");
        auctionId = ++auctionCount;

        // NFTをエスクロー（事前に approve しておく必要あり）
        token.transferFrom(msg.sender, address(this), tokenId);

        auctions[auctionId] = Auction({
            seller: msg.sender,
            token: token,
            tokenId: tokenId,
            reservePrice: reservePrice,
            endTime: uint64(block.timestamp) + durationSeconds,
            highestBidder: address(0),
            highestBid: 0,
            settled: false
        });

        emit AuctionCreated(auctionId, msg.sender, address(token), tokenId, reservePrice, uint64(block.timestamp) + durationSeconds);
    }

    /// @notice 入札（ETH同伴）
    function bid(uint256 auctionId) external payable nonReentrant {
        Auction storage a = auctions[auctionId];
        require(a.seller != address(0), "no auction");
        require(block.timestamp < a.endTime, "ended");
        require(msg.value > a.highestBid, "bid too low");
        require(msg.value >= a.reservePrice, "below reserve");

        // 前の最高入札者へ返金
        if (a.highestBid > 0) {
            (bool ok, ) = payable(a.highestBidder).call{value: a.highestBid}("");
            require(ok, "refund failed");
        }

        a.highestBidder = msg.sender;
        a.highestBid = msg.value;

        emit BidPlaced(auctionId, msg.sender, msg.value);
    }

    /// @notice 最初の入札前のみキャンセル可（NFTを売り手に戻す）
    function cancel(uint256 auctionId) external nonReentrant {
        Auction storage a = auctions[auctionId];
        require(a.seller == msg.sender, "not seller");
        require(a.highestBid == 0, "already bidden");
        require(!a.settled, "settled");

        a.settled = true; // 再実行防止
        a.token.transferFrom(address(this), a.seller, a.tokenId);

        emit AuctionCancelled(auctionId);
    }

    /// @notice 終了後に確定（NFT→最高入札者 / ETH→売り手）
    function settle(uint256 auctionId) external nonReentrant {
        Auction storage a = auctions[auctionId];
        require(a.seller != address(0), "no auction");
        require(block.timestamp >= a.endTime, "not ended");
        require(!a.settled, "settled already");

        a.settled = true;

        if (a.highestBidder == address(0)) {
            // 入札なし：NFTを売り手に戻す
            a.token.transferFrom(address(this), a.seller, a.tokenId);
            emit AuctionSettled(auctionId, address(0), 0);
            return;
        }

        // 送金→NFT移転（CEI順）
        (bool ok, ) = payable(a.seller).call{value: a.highestBid}("");
        require(ok, "payout fail");

        a.token.transferFrom(address(this), a.highestBidder, a.tokenId);

        emit AuctionSettled(auctionId, a.highestBidder, a.highestBid);
    }

    /// @notice 残余ETHの受け取り口（返金等で使う場合）
    receive() external payable {}
}