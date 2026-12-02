
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {CharityDonationTracker} from "../src/CharityDonationTracker.sol";

contract RejectEther {
    receive() external payable {
        revert("Payment rejected");
    }
}

contract ReentrantAdministrator {
    CharityDonationTracker public immutable tracker;
    uint256 private attackAmount;
    bool public reentrySucceeded;

    constructor(CharityDonationTracker _tracker) {
        tracker = _tracker;
    }

    function attack(uint256 amount) external {
        attackAmount = amount;
        tracker.withdrawCharityFunds(amount);
    }

    receive() external payable {
        (bool success, ) = address(tracker).call(
            abi.encodeCall(
                tracker.withdrawCharityFunds,
                (attackAmount)
            )
        );

        reentrySucceeded = success;
    }
}

contract CharityDonationTrackerTest is Test {
    CharityDonationTracker tracker;

    address admin1;
    address admin2 = makeAddr("admin2");
    address admin3 = makeAddr("admin3");
    address admin4 = makeAddr("admin4");

    address donor = makeAddr("donor");
    address anotherDonor = makeAddr("anotherDonor");
    address recipient = makeAddr("recipient");

    event CharityDonationReceived(
        address indexed donor,
        uint256 amount,
        uint256 timestamp
    );

    event CharityFundsWithdrawn(
        address indexed administrator,
        uint256 amount,
        uint256 timestamp
    );

    event CharityFundsTransferred(
        address indexed administrator,
        address indexed recipient,
        uint256 amount,
        uint256 timestamp
    );

    event AdministratorAdded(
        address indexed newAdministrator,
        address indexed addedBy,
        uint256 timestamp
    );

    event AdministratorRemoved(
        address indexed removedAdministrator,
        address indexed removedBy,
        uint256 timestamp
    );

    function setUp() public {
        tracker = new CharityDonationTracker();
        admin1 = address(this);

        vm.deal(donor, 10 ether);
        vm.deal(anotherDonor, 10 ether);
        vm.deal(recipient, 10 ether);
    }

    receive() external payable {}

    // =========================================
    // DONATIONS
    // =========================================

    function testDeployerBecomesPrimaryAdministrator() public view {
        assertEq(tracker.primaryAdministrator(), admin1);
        assertTrue(tracker.isAdministrator(admin1));
        assertEq(tracker.administratorCount(), 1);
    }

    function testDirectDonationIsRecorded() public {
        vm.prank(donor);
        (bool success, ) = address(tracker).call{value: 1 ether}("");

        assertTrue(success);
        assertEq(address(tracker).balance, 1 ether);
    }

    function testDedicatedDonationIsRecorded() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 2 ether}();

        assertEq(address(tracker).balance, 2 ether);
    }

    function testMultipleDonationsAreAdded() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 1 ether}();

        vm.prank(anotherDonor);
        tracker.donateToCharity{value: 2 ether}();

        assertEq(address(tracker).balance, 3 ether);
    }

    function testZeroDonationReverts() public {
        vm.expectRevert(CharityDonationTracker.InvalidAmount.selector);
        vm.prank(donor);
        tracker.donateToCharity();
    }

    function testZeroValueDirectDonationReverts() public {
        vm.prank(donor);
        (bool success, ) = address(tracker).call("");

        assertFalse(success);
        assertEq(address(tracker).balance, 0);
    }

    function testDonationEventIsEmitted() public {
        vm.expectEmit(true, false, false, true, address(tracker));
        emit CharityDonationReceived(donor, 1 ether, block.timestamp);

        vm.prank(donor);
        tracker.donateToCharity{value: 1 ether}();
    }

    // =========================================
    // CHARITY BALANCE
    // =========================================

    function testAdministratorCanCheckBalance() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 2 ether}();

        assertEq(tracker.getCharityBalance(), 2 ether);
    }

    function testUnauthorizedWalletCannotCheckBalance() public {
        vm.expectRevert(CharityDonationTracker.UnauthorizedPersonnel.selector);
        vm.prank(donor);
        tracker.getCharityBalance();
    }

    function testBalanceIsCorrectAfterWithdrawalAndTransfer() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 5 ether}();

        tracker.withdrawCharityFunds(1 ether);
        tracker.transferCharityFunds(payable(recipient), 2 ether);

        assertEq(tracker.getCharityBalance(), 2 ether);
    }

    // =========================================
    // ADMINISTRATOR MANAGEMENT
    // =========================================

    function testAdministratorCanAddTwoOthers() public {
        tracker.addAdministrator(admin2);
        tracker.addAdministrator(admin3);

        assertTrue(tracker.isAdministrator(admin2));
        assertTrue(tracker.isAdministrator(admin3));
        assertEq(tracker.administratorCount(), 3);
    }

    function testAnotherAdministratorCanAddAdministrator() public {
        tracker.addAdministrator(admin2);

        vm.prank(admin2);
        tracker.addAdministrator(admin3);

        assertTrue(tracker.isAdministrator(admin3));
        assertEq(tracker.administratorCount(), 3);
    }

    function testUnauthorizedWalletCannotAddAdministrator() public {
        vm.expectRevert(CharityDonationTracker.UnauthorizedPersonnel.selector);
        vm.prank(donor);
        tracker.addAdministrator(admin2);
    }

    function testCannotAddZeroAddressAsAdministrator() public {
        vm.expectRevert(CharityDonationTracker.InvalidRecipient.selector);
        tracker.addAdministrator(address(0));
    }

    function testCannotAddDuplicateAdministrator() public {
        tracker.addAdministrator(admin2);

        vm.expectRevert(CharityDonationTracker.AdministratorAlreadyExists.selector);
        tracker.addAdministrator(admin2);
    }

    function testCannotAddMoreThanThreeAdministrators() public {
        tracker.addAdministrator(admin2);
        tracker.addAdministrator(admin3);

        vm.expectRevert(CharityDonationTracker.MaximumAdministratorsReached.selector);
        tracker.addAdministrator(admin4);
    }

    function testPrimaryAdministratorCanRemoveAnotherAdministrator() public {
        tracker.addAdministrator(admin2);

        tracker.removeAdministrator(admin2);

        assertFalse(tracker.isAdministrator(admin2));
        assertEq(tracker.administratorCount(), 1);
    }

    function testOtherAdministratorCannotRemoveAdministrator() public {
        tracker.addAdministrator(admin2);
        tracker.addAdministrator(admin3);

        vm.expectRevert(
            CharityDonationTracker.OnlyPrimaryAdministratorCanRemove.selector
        );

        vm.prank(admin2);
        tracker.removeAdministrator(admin3);

        assertTrue(tracker.isAdministrator(admin3));
        assertEq(tracker.administratorCount(), 3);
    }

    function testUnauthorizedWalletCannotRemoveAdministrator() public {
        tracker.addAdministrator(admin2);

        vm.expectRevert(CharityDonationTracker.UnauthorizedPersonnel.selector);
        vm.prank(donor);
        tracker.removeAdministrator(admin2);
    }

    function testCannotRemoveLastAdministrator() public {
        vm.expectRevert(CharityDonationTracker.CannotRemoveLastAdministrator.selector);
        tracker.removeAdministrator(admin1);
    }

    function testRemovedAdministratorCannotTransferFunds() public {
        tracker.addAdministrator(admin2);
        tracker.removeAdministrator(admin2);

        vm.deal(address(tracker), 1 ether);

        vm.expectRevert(CharityDonationTracker.UnauthorizedPersonnel.selector);
        vm.prank(admin2);
        tracker.transferCharityFunds(payable(recipient), 1 ether);
    }

    function testAdministratorCountRemainsCorrectAfterChanges() public {
        tracker.addAdministrator(admin2);
        tracker.addAdministrator(admin3);

        assertEq(tracker.administratorCount(), 3);

        tracker.removeAdministrator(admin2);

        assertEq(tracker.administratorCount(), 2);

        tracker.addAdministrator(admin4);

        assertEq(tracker.administratorCount(), 3);
    }

    function testAdministratorAddedEventIsEmitted() public {
        vm.expectEmit(true, true, false, true, address(tracker));
        emit AdministratorAdded(admin2, admin1, block.timestamp);

        tracker.addAdministrator(admin2);
    }

    function testAdministratorRemovedEventIsEmitted() public {
        tracker.addAdministrator(admin2);

        vm.expectEmit(true, true, false, true, address(tracker));
        emit AdministratorRemoved(admin2, admin1, block.timestamp);

        tracker.removeAdministrator(admin2);
    }

    // =========================================
    // WITHDRAWALS
    // =========================================

    function testPartialWithdrawal() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 3 ether}();

        uint256 balanceBefore = admin1.balance;
        tracker.withdrawCharityFunds(1 ether);

        assertEq(admin1.balance, balanceBefore + 1 ether);
        assertEq(address(tracker).balance, 2 ether);
    }

    function testFullWithdrawal() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 3 ether}();

        tracker.withdrawCharityFunds(3 ether);

        assertEq(address(tracker).balance, 0);
    }

    function testWithdrawalFromZeroBalanceReverts() public {
        vm.expectRevert(CharityDonationTracker.NothingToWithdraw.selector);
        tracker.withdrawCharityFunds(1 ether);
    }

    function testZeroWithdrawalReverts() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 1 ether}();

        vm.expectRevert(CharityDonationTracker.InvalidAmount.selector);
        tracker.withdrawCharityFunds(0);
    }

    function testWithdrawalExceedingBalanceReverts() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 1 ether}();

        vm.expectRevert(
            abi.encodeWithSelector(
                CharityDonationTracker.InsufficientFunds.selector,
                1 ether,
                2 ether
            )
        );

        tracker.withdrawCharityFunds(2 ether);
    }

    function testUnauthorizedWalletCannotWithdraw() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 1 ether}();

        vm.expectRevert(CharityDonationTracker.UnauthorizedPersonnel.selector);
        vm.prank(donor);
        tracker.withdrawCharityFunds(1 ether);
    }

    function testWithdrawalEventIsEmitted() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 2 ether}();

        vm.expectEmit(true, false, false, true, address(tracker));
        emit CharityFundsWithdrawn(admin1, 1 ether, block.timestamp);

        tracker.withdrawCharityFunds(1 ether);
    }

    // =========================================
    // TRANSFERS
    // =========================================

    function testPartialTransfer() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 3 ether}();

        uint256 recipientBefore = recipient.balance;
        tracker.transferCharityFunds(payable(recipient), 1 ether);

        assertEq(recipient.balance, recipientBefore + 1 ether);
        assertEq(address(tracker).balance, 2 ether);
    }

    function testFullTransfer() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 3 ether}();

        tracker.transferCharityFunds(payable(recipient), 3 ether);

        assertEq(recipient.balance, 13 ether);
        assertEq(address(tracker).balance, 0);
    }

    function testTransferFromZeroBalanceReverts() public {
        vm.expectRevert(CharityDonationTracker.NothingToWithdraw.selector);
        tracker.transferCharityFunds(payable(recipient), 1 ether);
    }

    function testZeroTransferReverts() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 1 ether}();

        vm.expectRevert(CharityDonationTracker.InvalidAmount.selector);
        tracker.transferCharityFunds(payable(recipient), 0);
    }

    function testTransferExceedingBalanceReverts() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 1 ether}();

        vm.expectRevert(
            abi.encodeWithSelector(
                CharityDonationTracker.InsufficientFunds.selector,
                1 ether,
                2 ether
            )
        );

        tracker.transferCharityFunds(payable(recipient), 2 ether);
    }

    function testUnauthorizedWalletCannotTransfer() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 1 ether}();

        vm.expectRevert(CharityDonationTracker.UnauthorizedPersonnel.selector);
        vm.prank(donor);
        tracker.transferCharityFunds(payable(recipient), 1 ether);
    }

    function testZeroAddressRecipientReverts() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 1 ether}();

        vm.expectRevert(CharityDonationTracker.InvalidRecipient.selector);
        tracker.transferCharityFunds(payable(address(0)), 1 ether);
    }

    function testContractCannotBeItsOwnRecipient() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 1 ether}();

        vm.expectRevert(CharityDonationTracker.InvalidRecipient.selector);
        tracker.transferCharityFunds(payable(address(tracker)), 1 ether);
    }

    function testTransferEventIsEmitted() public {
        vm.prank(donor);
        tracker.donateToCharity{value: 2 ether}();

        vm.expectEmit(true, true, false, true, address(tracker));
        emit CharityFundsTransferred(admin1, recipient, 1 ether, block.timestamp);

        tracker.transferCharityFunds(payable(recipient), 1 ether);
    }

    // =========================================
    // FAILED TRANSFERS
    // =========================================

    function testTransferFailureDoesNotLoseFunds() public {
        RejectEther rejector = new RejectEther();

        vm.prank(donor);
        tracker.donateToCharity{value: 2 ether}();

        vm.expectRevert(CharityDonationTracker.TransferFailed.selector);
        tracker.transferCharityFunds(payable(address(rejector)), 1 ether);

        assertEq(address(tracker).balance, 2 ether);
    }

    function testWithdrawalFailureDoesNotLoseFunds() public {
        RejectEther rejector = new RejectEther();

        vm.prank(donor);
        tracker.donateToCharity{value: 2 ether}();

        tracker.addAdministrator(address(rejector));

        vm.expectRevert(CharityDonationTracker.TransferFailed.selector);
        vm.prank(address(rejector));
        tracker.withdrawCharityFunds(1 ether);

        assertEq(address(tracker).balance, 2 ether);
    }

    function testTransferFailureDoesNotEmitSuccessEvent() public {
        RejectEther rejector = new RejectEther();

        vm.prank(donor);
        tracker.donateToCharity{value: 2 ether}();

        vm.recordLogs();

        vm.expectRevert(CharityDonationTracker.TransferFailed.selector);
        tracker.transferCharityFunds(payable(address(rejector)), 1 ether);

        Vm.Log[] memory entries = vm.getRecordedLogs();
        assertEq(entries.length, 0);
    }

    function testWithdrawalFailureDoesNotEmitSuccessEvent() public {
        RejectEther rejector = new RejectEther();

        vm.prank(donor);
        tracker.donateToCharity{value: 2 ether}();

        tracker.addAdministrator(address(rejector));

        vm.recordLogs();

        vm.expectRevert(CharityDonationTracker.TransferFailed.selector);
        vm.prank(address(rejector));
        tracker.withdrawCharityFunds(1 ether);

        Vm.Log[] memory entries = vm.getRecordedLogs();
        assertEq(entries.length, 0);
    }

    // =========================================
    // REENTRANCY PROTECTION
    // =========================================

    function testReentrancyAttackIsPrevented() public {
        ReentrantAdministrator attacker =
            new ReentrantAdministrator(tracker);

        tracker.addAdministrator(address(attacker));

        vm.prank(donor);
        tracker.donateToCharity{value: 3 ether}();

        attacker.attack(1 ether);

        assertFalse(attacker.reentrySucceeded());
        assertEq(address(attacker).balance, 1 ether);
        assertEq(address(tracker).balance, 2 ether);
    }
}
