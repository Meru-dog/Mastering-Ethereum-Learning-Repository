// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

contract EthUsdPrice {
    AggregatorV3Interface internal priceFeed;

    // Ethereum Mainnet の ETH/USD Aggregator
    // （ネットワークによってアドレスは異なる）
    constructor() {
        // Mainnet ETH/USD の Chainlink Price Feed アドレス
        // 参考: https://docs.chain.link/data-feeds/price-feeds/addresses
        priceFeed = AggregatorV3Interface(
            0x5f4ec3df9cbd43714fe2740f5e3616155c5b8419
        );
    }

    /// @notice 最新の ETH/USD 価格を取得
    /// @return price ETH/USD レート（8 decimals）
    function getLatestPrice() public view returns (int256 price) {
        (
            , // roundID
            int256 answer,
            , // startedAt
            , // updatedAt
            // answeredInRound
        ) = priceFeed.latestRoundData();
        return answer;
    }

    /// @notice デシマル数を確認（通常は 8）
    function getDecimals() public view returns (uint8) {
        return priceFeed.decimals();
    }
}