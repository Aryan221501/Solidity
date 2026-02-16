//SPDX-License-Identifier: MIT
pragma solidity ^0.8.8;
import "./Storage.sol";


contract factory{
    simpleStorage[] public fact;

    function createStorage()public{
        simpleStorage f1=new simpleStorage();
        fact.push(f1);
    }

    function sfStore(uint storage_index,uint storage_num) public{
        // simpleStorage s=fact[storage_index];  
        // s.store(storage_num);
        return fact[storage_index].store(storage_num);   // above two lines and this line is doing same thing only
    }
    
    
    function sfGet(uint storage_index)public view returns(uint){
    //     simpleStorage s=fact[storage_index];
    //    return s.retrieve();
          return fact[storage_index].retrieve();   //  above two lines and this line is doing same thing only
    }

    function sfNumSum()public view returns(uint){
       uint sum;
       for(uint i=0;i<fact.length;i++){
            simpleStorage s=fact[i];
            sum+=s.retrieve();
       }
       return sum;
    }
    
}