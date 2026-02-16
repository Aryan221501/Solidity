// SPDX-License-Identifier: MIT
pragma solidity ^0.8.8;

import "./Storage.sol";

contract extra is simpleStorage{
    //uint favoriteNumber;
    function store(uint num)public override{
        favoriteNumber = num+5;
    } 
}