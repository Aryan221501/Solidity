// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TodoList {
    struct Task {
        uint256 id;
        string description;
        bool completed;
    }

    Task[] public tasks;
    uint256 public nextId = 1;

    event TaskAdded(uint256 id, string description);
    event TaskCompleted(uint256 id);

    function addTask(string memory _description) public {
        require(bytes(_description).length > 0, "Description cannot be empty");
        tasks.push(Task(nextId, _description, false));
        emit TaskAdded(nextId, _description);
        nextId++;
    }

    function completeTask(uint256 _id) public {
        require(_id > 0 && _id < nextId, "Invalid task ID");
        tasks[_id - 1].completed = true;
        emit TaskCompleted(_id);
    }

    function getTask(uint256 _id) public view returns (Task memory) {
        require(_id > 0 && _id < nextId, "Invalid task ID");
        return tasks[_id - 1];
    }

    function getAllTasks() public view returns (Task[] memory) {
        return tasks;
    }
}