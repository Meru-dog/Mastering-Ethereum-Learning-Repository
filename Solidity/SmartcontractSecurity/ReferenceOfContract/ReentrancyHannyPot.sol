// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract Private_Bank {
    mapping(address => uint256) public balances;
    uint256 public MinDeposit = 1 ether;
    Log public TransferLog;

    // 0.8系のコンストラクタ記法
    constructor(address _log) {
        TransferLog = Log(_log);
    }

    function Deposit() public payable {
        if (msg.value >= MinDeposit) {
            balances[msg.sender] += msg.value;
            TransferLog.AddMessage(msg.sender, msg.value, "Deposit");
        }
    }

    // ※元コードのロジックを尊重し、外部送金→残高減算の順序（再入の危険あり）は維持
    function CashOut(uint256 _am) public {
        if (_am <= balances[msg.sender]) {
            (bool ok, ) = payable(msg.sender).call{value: _am}("");
            if (ok) {
                balances[msg.sender] -= _am;
                TransferLog.AddMessage(msg.sender, _am, "CashOut");
            }
        }
    }

    // 受け取り用（旧fallback相当）
    receive() external payable {}
}

contract Log {
    struct Message {
        address Sender;
        string Data;
        uint256 Val;
        uint256 Time;
    }

    Message[] public History;

    function AddMessage(address _adr, uint256 _val, string memory _data) public {
        History.push(Message({
            Sender: _adr,
            Data: _data,
            Val: _val,
            Time: block.timestamp
        }));
    }
}