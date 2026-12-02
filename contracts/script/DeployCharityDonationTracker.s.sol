
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {CharityDonationTracker} from "../src/CharityDonationTracker.sol";

contract DeployCharityDonationTracker is Script {
    function run() external returns (CharityDonationTracker) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        CharityDonationTracker tracker = new CharityDonationTracker();

        vm.stopBroadcast();

        console2.log(
            "CharityDonationTracker deployed at:",
            address(tracker)
        );

        return tracker;
    }
}
