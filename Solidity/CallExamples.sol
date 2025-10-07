// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract CalledContract {
    event CallEvent(address sender, address origin, address from);

    function calledFunction() public {
        emit CallEvent(msg.sender, tx.origin, address(this));
    }
}

library CalledLibrary {
    event CallEvent(address sender, address origin, address from);

    // libraryのpublic関数は実行時にDELEGATECALLで呼ばれ、文脈は呼び出し元コントラクト
    function calledFunction() public {
        emit CallEvent(msg.sender, tx.origin, address(this));
    }
}

contract Caller {
    function make_calls(CalledContract _calledContract) public {
        // 1 直接呼び出し（通常の外部呼び出し）
        _calledContract.calledFunction();

        // 2 ライブラリ呼び出し（DELEGATECALLで呼ばれ、文脈＝このcontract）
        CalledLibrary.calledFunction();

        // 3 低レベル call（from＝_calledContractのアドレスで実行）
        (bool ok1, ) = address(_calledContract).call(
            abi.encodeWithSignature("calledFunction()")
        );
        require(ok1, "low-level call failed");

        // 4 低レベル delegatecall（コードは_calledContractだが文脈＝このcontract）
        (bool ok2, ) = address(_calledContract).delegatecall(
            abi.encodeWithSignature("calledFunction()")
        );
        require(ok2, "delegatecall failed");
    }
}