pragma solidity ^0.8.10;

contract testing{
    mapping(string=>uint) val;
    
    function set(string memory key, uint _id)public {
        val[key]=_id;
    }

    function clear()public view returns(uint){
        // delete val[key];
        return val["a"];
    }  
    
}