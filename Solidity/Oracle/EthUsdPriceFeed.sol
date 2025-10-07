// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

/// @title On-chain market data (ETH/USD) via Chainlink Data Feeds
/// @notice Feed アドレスはネットワーク毎に異なるため constructor で注入
contract EthUsdPriceFeed {
    AggregatorV3Interface public immutable priceFeed;

    /// @param feedAddr 例: Ethereum Mainnet ETH/USD = 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419
    ///                 (各ネットワークのアドレスは公式一覧を参照)
    constructor(address feedAddr) {
        require(feedAddr != address(0), "invalid feed");
        priceFeed = AggregatorV3Interface(feedAddr);
    }

    /// @return price ETH/USD (通常 8 decimals)
    /// @return updatedAt 価格の最終更新UNIX時刻
    function latestPrice() external view returns (int256 price, uint256 updatedAt) {
        (, int256 answer,, uint256 timeStamp,) = priceFeed.latestRoundData();
        return (answer, timeStamp);
    }

    /// @return decimals フィードの小数桁（多くは 8）
    function decimals() external view returns (uint8) {
        return priceFeed.decimals();
    }
}