// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {ReentrancyGuard} from "openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol";

contract CharityDonation is ReentrancyGuard {
    // STATE VARIABLES
    address public owner;
    uint256 public campaignGoal;
    uint256 public totalRaised;

    mapping(address => uint256) public donations;

    // EVENTS
    event DonationReceived(address indexed donor, uint256 amount);
    event Withdrawal(address indexed admin, uint256 amount);

    // ACCESS CONTROL
    modifier onlyOwner() {
        require(msg.sender == owner, "Not authorized");
        _;
    }

    // CONSTRUCTOR
    constructor(uint256 _campaignGoal) {
        require(_campaignGoal > 0, "Goal must be greater than zero");

        owner = msg.sender;
        campaignGoal = _campaignGoal;
    }

    // DONATION FUNCTION
    function donate() external payable {
        require(msg.value > 0, "Donation must be greater than zero");

        donations[msg.sender] += msg.value;
        totalRaised += msg.value;

        emit DonationReceived(msg.sender, msg.value);
    }

    // WITHDRAWAL FUNCTION
    function withdraw(uint256 amount) external nonReentrant onlyOwner {
        require(amount > 0, "Amount must be greater than zero");

        require(amount <= address(this).balance, "Insufficient balance");

        // Emit event before external interaction
        emit Withdrawal(msg.sender, amount);

        // Transfer ETH to contract owner
        (bool success,) = payable(owner).call{value: amount}("");

        require(success, "Withdrawal failed");
    }
}
