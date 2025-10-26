// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

contract EventManagement{

    struct Event{
        address organizer;
        string name;
        uint date;
        uint price;
        uint ticketCount;
        uint ticketRemaining;
    }

    mapping(uint => Event) public events;
    // mapping from int type to Event type Structure
    mapping(address => mapping(uint => uint)) public tickets;
    // a nested mapping from address type to mapping of int to int type

    uint public nextID;

    function createEvent(string calldata name, uint date, uint price, uint ticketCount) public{
        // function to create an Event of given information
        require(block.timestamp < date, "You can not create a Event with old date");
        require(ticketCount > 0, "Ticket count can not be 0");
        events[nextID] = Event(msg.sender, name, date, price, ticketCount, ticketCount);
        nextID++;
    }

    function buyTickets(uint id, uint quantity) public payable{
        // function to buy tickets of the Events
        require(events[id].date
         != 0, "Event does not exist");
         require(events[id].date > block.timestamp, "Event has been ended");

         Event storage _event = events[id];
         require(msg.value == (_event.price * quantity), "Amount is not enough to buy tickets");
         require(_event.ticketRemaining >= quantity, "Not enough tickets left to buy");
         _event.ticketRemaining -= quantity;
         tickets[msg.sender][id] += quantity;
    }

    function transferTicket(uint id, uint quantity, address to) public{
        // function to transfer the tickets to particular user address
        require(events[id].date != 0, "Event does not exist");
        require(events[id].date > block.timestamp, "Event has been ended");
        require(tickets[msg.sender][id] > quantity, "You do not have enough tickets to transfer");

        tickets[msg.sender][id] -= quantity;
        tickets[to][id] += quantity;
    }

}