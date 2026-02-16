// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

library MathLib {

    function add(uint a, uint b) internal pure returns (uint) {
        return a + b;
    }

    function sub(uint a, uint b) internal pure returns (uint) {
        require(b <= a, "Underflow");
        return a - b;
    }
}

contract Calculator {

    function add(uint x, uint y) public pure returns (uint) {
        return MathLib.add(x, y);
    }
}
