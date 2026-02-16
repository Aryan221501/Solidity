// SPDX-License-Identifier: MIT
pragma solidity ^0.8.8;

contract fundMe{
    function fund() public payable{
        require(msg.value> 1 ether,"Need to send atleast 1 ether!!!!");
    }
} 