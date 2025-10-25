// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

contract CrowdFunding{
    
    struct Request{
        string description;
        address payable recipient;
        uint value;
        bool completed;
        uint noOfVoters;
        mapping(address => bool) voters;
    }

    mapping(address => uint) public contributors;
    mapping(uint => Request) public requests;
    uint public numRequests;
    address public manager;
    uint public miniminContribution;
    uint public deadline;
    uint public target;
    uint public raisedAmount;
    uint public noOfContributors;  

    constructor(uint _target, uint _deadline){
        target = _target;
        deadline = block.timestamp + _deadline;
        miniminContribution = 1000 gwei;
        manager = msg.sender;
    }

    modifier onlyManager(){
        require(msg.sender == manager, "Yuo are not manager");
        _;
    }

    function createRequest(string calldata _description, address payable _recipient, uint _value) public onlyManager {
        Request storage newRequest = requests[numRequests];
        numRequests++;

        newRequest.description = _description;
        newRequest.recipient = _recipient;
        newRequest.value = _value;
        newRequest.completed = false;
        newRequest.noOfVoters = 0;
    }

    function contribution() public payable{
        require(block.timestamp < deadline, "Deadline has passed");
        require(msg.value >= miniminContribution, "Minimum contributiion required is 10 wei");

        if(contributors[msg.sender] == 0){
            noOfContributors++;
        }

        contributors[msg.sender] += msg.value;
        raisedAmount += msg.value;
    }

    function getContractBalance() public view returns(uint){
        return address(this).balance;
    }

    function refund() public {
        require(block.timestamp > deadline && raisedAmount < target, "You are not eligible for refund");
        require(contributors[msg.sender] > 0, "You are not a contributor");
        payable(msg.sender).transfer(contributors[msg.sender]);
        contributors[msg.sender] = 0;
    }

    function voteRequest(uint _requestID) public{
        require(contributors[msg.sender] > 0, "You are not contributor");
        Request storage thisRequest = requests[_requestID];
        require(thisRequest.voters[msg.sender] == false
        , "You are already voted");
        thisRequest.voters[msg.sender] = true;
        thisRequest.noOfVoters++;
    }

    function makePayment(uint _requestID) public onlyManager{
        require(raisedAmount >= target, "Target is not achieved");
        Request storage thisRequest = requests[_requestID];
        require(thisRequest.completed == false, "The Request is already done");
        require(thisRequest.noOfVoters > noOfContributors / 2, "Majority does not support this Request");
        thisRequest.recipient.transfer(thisRequest.value);
        thisRequest.completed = true;
    }

}