// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

contract Add{
    uint public num;

    function setValue(uint _num) public{
        num = _num;
    }

    function getVal() public view returns(uint){
        return num;
    }
}