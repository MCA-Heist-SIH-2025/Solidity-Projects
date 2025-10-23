// this is our very first project named Lottery Winner Project, built using Solidity Language


// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

contract Lottery{
    address public manager; // manages the activity of the game
    address payable[] public players; // the persons, who will participate
    address payable public winner; // the final winner

    constructor(){
        manager = msg.sender; // initilized, when the contract will start
    }

    function participate() public payable { // for participating the users
        require(msg.value == 100 wei, "Pay 1000 gwei to partcipate"); // to participate, use must submit 10000 gwei
        players.push(payable(msg.sender));
    }

    function getBalance() public view returns(uint){ // to get the balance of ether present
        require(manager == msg.sender, "You are not manager"); // checking the current address is of magager's or not
        return address(this).balance;
    }

    function random() public view returns (uint){ // randomly selecting the user
        return uint(keccak256(abi.encodePacked(block.difficulty, block.timestamp,  players.length)));
    }

    function pickWinner() public { // picking the winner form the winners array 
        require(manager == msg.sender, "You are not manager");
        require(players.length >= 3, "Players should be >= 3");

        uint r = random();
        uint index = r % players.length;
        winner = players[index];
        winner.transfer(getBalance());
        players = new address payable[](0);
    }

}


// basically, in this Lottery game, their are some assumptions, like:

// their will be a manager to manage,

// to participate, you have to submit 10000 gwei,

// the announce the winner, atleast three members should participate,

// winner choosen will be random

// all the submitted Ether will be transfer to winner's account