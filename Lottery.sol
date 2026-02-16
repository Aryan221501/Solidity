// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SimpleLottery {
    address public owner;
    address[] public participants;
    address public winner;
    uint256 public entryFee = 1;
    uint256 public prizePool;

    event WinnerPicked(address winner, uint256 prize);

    constructor() {
        owner = msg.sender;
    }

    function enter() public payable {
        require(msg.value == entryFee, "Must send exact entry fee");
        require(participants.length < 8, "Lottery is full");
        require(msg.sender!=owner,"Owner cannot take part in the lottery");
        participants.push(msg.sender);
        prizePool += msg.value;
    }

    function random() private view returns (uint256) {
        return uint256(
            keccak256(
                abi.encodePacked(
                    block.prevrandao,
                    block.timestamp,
                    participants.length
                )
            )
        ) % participants.length;
    }

    function pickWinner() public {
        require(msg.sender == owner, "Only owner can pick winner");
        require(participants.length > 0, "No participants yet");

        uint256 index = random();
        winner = participants[index];

        payable(winner).transfer(prizePool);
        emit WinnerPicked(winner, prizePool);

        delete participants;
        prizePool = 0;
    }

    function getParticipants() public view returns (address[] memory) {
        return participants;
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
