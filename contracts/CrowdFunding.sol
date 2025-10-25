// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

contract CrowdFunding{
    
    struct Request{  
        // structure to create a new Request
        string description;
        address payable recipient;
        uint value;
        bool completed;
        uint noOfVoters;
        mapping(address => bool) voters;
    }

    mapping(address => uint) public contributors;
    // a mapping of contributors from contributor address to integer type
    mapping(uint => Request) public requests;
    // a mapping of contributors from integer/ ID type to Request Structure
    uint public numRequests;
    // number of Requests maid to fund
    address public manager;
    // address of the manager of the contract
    uint public miniminContribution;
    // minimum amount of amount to be contributed
    uint public deadline;
     // deadline of maid Request
    uint public target;
    // the target amount to be raised for a particular Request
    uint public raisedAmount;
    // the amount raised so far 
    uint public noOfContributors;  
    // number of contributors

    constructor(uint _target, uint _deadline){
        // initiated when the contract is deployed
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
        // it's a Request, made by the Contributor, with the required details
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

        // condition, checking whether a particular Contributor, making calling this function, already contributed or not, 
        // if not contributed, then the 'noOfContributors' will incremented, 
        // else it will not incremented

        contributors[msg.sender] += msg.value;
        // add the Contributor's address, and the amount they are contributing
        raisedAmount += msg.value;
        // add the amount to the 'raisedAmount' variable
    }

    function getContractBalance() public view returns(uint){
        return address(this).balance;
    }

    function refund() public {
        // refund the amount, if the conditions will not fulfilled
        require(block.timestamp > deadline && raisedAmount < target, "You are not eligible for refund");
        require(contributors[msg.sender] > 0, "You are not a contributor");
        payable(msg.sender).transfer(contributors[msg.sender]);
        contributors[msg.sender] = 0;
    }

    function voteRequest(uint _requestID) public{
        // this function will call to vote against a particular Request
        require(contributors[msg.sender] > 0, "You are not contributor");
        Request storage thisRequest = requests[_requestID];
        // fetching the particular Request from 'requests' mapping to vote against it
        require(thisRequest.voters[msg.sender] == false
        , "You are already voted");
        thisRequest.voters[msg.sender] = true;
        thisRequest.noOfVoters++;
    }

    function makePayment(uint _requestID) public onlyManager{
        // this is the final function, use to give all the deposited amount to a particular Request, if it fulfilled all the conditions
        require(raisedAmount >= target, "Target is not achieved");
        Request storage thisRequest = requests[_requestID];
        // fetching the particular Request from 'requests' mapping to transfer the deposited amount against it
        require(thisRequest.completed == false, "The Request is already done");
        require(thisRequest.noOfVoters > noOfContributors / 2, "Majority does not support this Request");
        thisRequest.recipient.transfer(thisRequest.value);
        thisRequest.completed = true;
    }

}