// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {Test} from "forge-std/Test.sol";
import {CharityDonation} from "../src/CharityDonation.sol";

contract CharityDonationTest is Test {
    CharityDonation public charity;

    address public owner;
    address public donor;
    address public anotherUser;

    function setUp() public {
        owner = address(this);
        donor = makeAddr("donor");
        anotherUser = makeAddr("anotherUser");

        charity = new CharityDonation(10 ether);
    }

    // TEST 1: Contract owner is correctly assigned
    function test_OwnerIsCorrect() public view {
        assertEq(charity.owner(), owner);
    }

    // TEST 2: Donor can successfully donate
    function test_Donate() public {
        vm.deal(donor, 2 ether);

        vm.prank(donor);
        charity.donate{value: 1 ether}();

        assertEq(charity.donations(donor), 1 ether);
        assertEq(charity.totalRaised(), 1 ether);
        assertEq(address(charity).balance, 1 ether);
    }

    // TEST 3: Zero donations are rejected
    function test_RevertWhenDonationIsZero() public {
        vm.expectRevert("Donation must be greater than zero");

        vm.prank(donor);
        charity.donate();
    }

    // TEST 4: Only owner can withdraw
    function test_RevertWhenNonOwnerWithdraws() public {
        vm.deal(donor, 1 ether);

        vm.prank(donor);
        charity.donate{value: 1 ether}();

        vm.expectRevert("Not authorized");

        vm.prank(anotherUser);
        charity.withdraw(0.5 ether);
    }

    // TEST 5: Owner can withdraw partially
    function test_PartialWithdrawal() public {
        vm.deal(donor, 2 ether);

        vm.prank(donor);
        charity.donate{value: 2 ether}();

        uint256 ownerBalanceBefore = address(this).balance;

        charity.withdraw(0.5 ether);

        assertEq(address(charity).balance, 1.5 ether);
        assertEq(address(this).balance, ownerBalanceBefore + 0.5 ether);
    }

    // TEST 6: Cannot withdraw more than available
    function test_RevertWhenWithdrawalExceedsBalance() public {
        vm.deal(donor, 1 ether);

        vm.prank(donor);
        charity.donate{value: 1 ether}();

        vm.expectRevert("Insufficient balance");

        charity.withdraw(2 ether);
    }

    // TEST 7: Cannot withdraw zero
    function test_RevertWhenWithdrawalIsZero() public {
        vm.expectRevert("Amount must be greater than zero");

        charity.withdraw(0);
    }

    // Allows this test contract to receive ETH
    receive() external payable {}
}
