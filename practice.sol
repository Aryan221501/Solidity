// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract practice{
    string public a="abcd";
    address public test=msg.sender;
    string public s;
    function access(uint i) public view returns(string memory){
        return string(bytes(a)[i]);
    }

    function acc()public view returns(uint){
        return address(this).balance;
    }

}