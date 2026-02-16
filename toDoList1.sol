// SPDX-License-Identifier: MIT
pragma solidity ^0.8.8;

contract toDoList{
    struct tasks{
        uint id;
        string descrip;
        bool status;
    }

    tasks[] public task;
    uint public nextId=1;
    
    event taskAdded(uint id,string desciption);
    event TaskCompleted(uint id);

    function addTask(string memory _descrip)public{
        require(bytes(_descrip).length>0,"Description cannot be empty!!!");
        task.push(tasks(nextId,_descrip,false));

        emit taskAdded(nextId,_descrip);
        nextId++;
    }

    function completeTask(uint _id)public{
        require(_id>0 && _id<nextId,"Invalid Task Id!!");
        task[_id-1].status=true;

        emit TaskCompleted(_id);
    }

    function getTask(uint _id) public view returns(tasks memory){
        return task[_id-1];
    }

    function getAllTasks()public view returns(tasks[] memory){
        return task;
    }

    // function pendingTasks()public view returns(tasks[] memory){
    //     tasks[] memory t;
    //     uint index=0;
    //     for(uint i=0;i<task.length;i++){
    //         if(task[i].status==false){
    //             t[index]=task[i];
    //             index++;     0x76tr2374572614t76
    //         }
    //     }    
    //     return t; 
    // }

    function pendingTasks()public view returns(string[] memory){
        uint count=0;
        for(uint i=0;i<task.length;i++){
            if(task[i].status==false) count++;
        }
        string[] memory t=new string[](count);
        uint index=0;
        for(uint i=0;i<task.length;i++){
            if(task[i].status==false){
                t[index]=task[i].descrip;
                index++;
            }
        }
        return t;
    }
}