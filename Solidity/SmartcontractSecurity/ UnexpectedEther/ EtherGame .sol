// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract EtherGame {
    uint256 public payoutMileStone1 = 3 ether;
    uint256 public mileStone1Reward = 2 ether;
    uint256 public payoutMileStone2 = 5 ether;
    uint256 public mileStone2Reward = 3 ether;
    uint256 public finalMileStone   = 10 ether;
    uint256 public finalReward      = 5 ether;

    mapping(address => uint256) private redeemableEther;

    // 利用者は 0.5 ether を支払う。特定のマイルストーンで自分のアカウントに入金する
    function play() public payable {
        require(msg.value == 0.5 ether, "must send 0.5 ether");

        // ^0.8 では、この時点の address(this).balance に今の msg.value も含まれる
        uint256 currentBalance = address(this).balance;

        // ゲーム終了後にプレイヤーがいないことを確認する
        require(currentBalance <= finalMileStone, "game finished");

        // マイルストーンになったら、プレイヤーのアカウントに入金する
        if (currentBalance == payoutMileStone1) {
            redeemableEther[msg.sender] += mileStone1Reward;
        } else if (currentBalance == payoutMileStone2) {
            redeemableEther[msg.sender] += mileStone2Reward;
        } else if (currentBalance == finalMileStone) {
            redeemableEther[msg.sender] += finalReward;
        }
    }

    function claimReward() public {
        // ゲームが完了したことを確認する
        require(address(this).balance == finalMileStone, "not finished");

        // 報酬があることを確認する
        uint256 amount = redeemableEther[msg.sender];
        require(amount > 0, "no reward");

        // 先にゼロ化してから送金（CEI）
        redeemableEther[msg.sender] = 0;

        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        require(ok, "send failed");
    }
}