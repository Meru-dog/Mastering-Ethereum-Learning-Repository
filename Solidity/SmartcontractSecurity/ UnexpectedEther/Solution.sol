// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract EtherGame {
    uint256 public payoutMileStone1 = 3 ether;
    uint256 public mileStone1Reward = 2 ether;
    uint256 public payoutMileStone2 = 5 ether;
    uint256 public mileStone2Reward = 3 ether;
    uint256 public finalMileStone   = 10 ether;
    uint256 public finalReward      = 5 ether;
    uint256 public depositedWei;

    mapping(address => uint256) public redeemableEther;

    function play() public payable {
        require(msg.value == 0.5 ether, "send exactly 0.5 ether");

        // 強制送金の影響を受けない内部カウンタで判定
        uint256 currentBalance = depositedWei + msg.value;

        // ゲーム終了後に新規参加を拒否
        require(currentBalance <= finalMileStone, "game finished");

        // ぴったり到達したときだけ報酬付与
        if (currentBalance == payoutMileStone1) {
            redeemableEther[msg.sender] += mileStone1Reward;
        } else if (currentBalance == payoutMileStone2) {
            redeemableEther[msg.sender] += mileStone2Reward;
        } else if (currentBalance == finalMileStone) {
            redeemableEther[msg.sender] += finalReward;
        }

        depositedWei += msg.value;
    }

    function claimReward() public {
        // ゲーム完了を確認（内部カウンタ基準）
        require(depositedWei == finalMileStone, "not finished");

        uint256 amount = redeemableEther[msg.sender];
        require(amount > 0, "no reward");

        // CEI: 先に状態更新
        redeemableEther[msg.sender] = 0;

        // 送金（戻り値チェック必須）
        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        require(ok, "send failed");
    }
}