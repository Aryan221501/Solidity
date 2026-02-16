//SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

contract todo{
    enum status{
        pending,
        shipped,
        accepted
    }

    struct order{
        uint id;
        address buyer;
        status curr;
    }

    order public o1;
    function createOrder(uint _id)public{
        o1=order({
            id:_id,
            buyer: msg.sender,
            curr: status.pending
        });
    }

    function getStatus() public view returns(status){
        return o1.curr;
    }

    function setStatus(status _status) public{
        o1.curr=_status;
    }

    function resetStatus() public{
        delete o1.curr;
    }

}