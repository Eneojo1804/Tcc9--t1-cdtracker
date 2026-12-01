
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ReentrancyGuard} from
    "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract CharityDonationTracker is ReentrancyGuard {
    uint256 public constant MAX_ADMINISTRATORS = 3;

    address public immutable primaryAdministrator;

    mapping(address => bool) private administrators;
    uint256 public administratorCount;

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

    error UnauthorizedPersonnel();
    error OnlyPrimaryAdministratorCanRemove();
    error InvalidAmount();
    error InvalidRecipient();
    error InsufficientFunds(uint256 available, uint256 requested);
    error NothingToWithdraw();
    error AdministratorAlreadyExists();
    error AdministratorDoesNotExist();
    error MaximumAdministratorsReached();
    error CannotRemoveLastAdministrator();
    error TransferFailed();

    constructor() {
        primaryAdministrator = msg.sender;

        administrators[msg.sender] = true;
        administratorCount = 1;

        emit AdministratorAdded(
            msg.sender,
            msg.sender,
            block.timestamp
        );
    }

    modifier onlyAdministrator() {
        if (!administrators[msg.sender]) {
            revert UnauthorizedPersonnel();
        }
        _;
    }

    receive() external payable {
        if (msg.value == 0) revert InvalidAmount();

        emit CharityDonationReceived(
            msg.sender,
            msg.value,
            block.timestamp
        );
    }

    function donateToCharity() external payable {
        if (msg.value == 0) revert InvalidAmount();

        emit CharityDonationReceived(
            msg.sender,
            msg.value,
            block.timestamp
        );
    }

    function isAdministrator(
        address wallet
    ) external view returns (bool) {
        return administrators[wallet];
    }

    function getCharityBalance()
        external
        view
        onlyAdministrator
        returns (uint256)
    {
        return address(this).balance;
    }

    function addAdministrator(
        address newAdministrator
    ) external onlyAdministrator {
        if (newAdministrator == address(0)) {
            revert InvalidRecipient();
        }

        if (administrators[newAdministrator]) {
            revert AdministratorAlreadyExists();
        }

        if (administratorCount >= MAX_ADMINISTRATORS) {
            revert MaximumAdministratorsReached();
        }

        administrators[newAdministrator] = true;
        administratorCount++;

        emit AdministratorAdded(
            newAdministrator,
            msg.sender,
            block.timestamp
        );
    }

    function removeAdministrator(
        address administrator
    ) external onlyAdministrator {
        if (msg.sender != primaryAdministrator) {
            revert OnlyPrimaryAdministratorCanRemove();
        }

        if (!administrators[administrator]) {
            revert AdministratorDoesNotExist();
        }

        if (administratorCount <= 1) {
            revert CannotRemoveLastAdministrator();
        }

        administrators[administrator] = false;
        administratorCount--;

        emit AdministratorRemoved(
            administrator,
            msg.sender,
            block.timestamp
        );
    }

    // forge-lint: disable-next-item(reentrancy-events)
    function withdrawCharityFunds(
        uint256 amount
    ) external nonReentrant onlyAdministrator {
        _validateCharityFunds(amount);

        _sendCharityFunds(payable(msg.sender), amount);

        emit CharityFundsWithdrawn(
            msg.sender,
            amount,
            block.timestamp
        );
    }

    // forge-lint: disable-next-item(reentrancy-events)
    function transferCharityFunds(
        address payable recipient,
        uint256 amount
    ) external nonReentrant onlyAdministrator {
        if (
            recipient == address(0) ||
            recipient == address(this)
        ) {
            revert InvalidRecipient();
        }

        _validateCharityFunds(amount);

        _sendCharityFunds(recipient, amount);

        emit CharityFundsTransferred(
            msg.sender,
            recipient,
            amount,
            block.timestamp
        );
    }

    function _validateCharityFunds(
        uint256 amount
    ) internal view {
        uint256 availableBalance = address(this).balance;

        if (availableBalance == 0) {
            revert NothingToWithdraw();
        }

        if (amount == 0) {
            revert InvalidAmount();
        }

        if (amount > availableBalance) {
            revert InsufficientFunds(
                availableBalance,
                amount
            );
        }
    }

    function _sendCharityFunds(
        address payable recipient,
        uint256 amount
    ) internal {
        // forge-lint: disable-next-line(arbitrary-send-eth)
        (bool success, ) = recipient.call{value: amount}("");

        if (!success) {
            revert TransferFailed();
        }
    }
}
