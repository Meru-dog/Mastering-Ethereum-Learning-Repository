// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract FibonacciLib {
    uint256 public start;
    uint256 public calculatedFibNumber;

    function setStart(uint256 _start) public {
        start = _start;
    }

    function setFibonacci(uint256 n) public {
        calculatedFibNumber = fibonacci(n);
    }

    function fibonacci(uint256 n) internal view returns (uint256) {
        if (n == 0) return start;
        else if (n == 1) return start + 1;
        else return fibonacci(n - 1) + fibonacci(n - 2);
    }
}