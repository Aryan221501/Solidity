//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/utils/Strings.sol";


contract OverloadExample {
    // Overloaded function: no parameters
    function add() public pure returns (uint256) {
        return 0;
    }

    // Overloaded: two uint256 parameters
    function add(uint256 a, uint256 b) public pure returns (uint256) {
        return a + b;
    }

    // Overloaded: uint256 and address (different types)
    function add(uint256 a, uint b,uint c) public pure returns (string memory) {
        return string(abi.encodePacked("Added: ", Strings.toString(a + b + c)));
    }
}