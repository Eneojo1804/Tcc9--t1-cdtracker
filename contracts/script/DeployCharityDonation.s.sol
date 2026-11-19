// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {CharityDonation} from "../src/CharityDonation.sol";

contract DeployCharityDonation is Script {

    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Set fundraising goal to 10 ETH
        CharityDonation charity = new CharityDonation(10 ether);

        vm.stopBroadcast();

        console.log(
            "CharityDonation deployed at:",
            address(charity)
        );
    }
}