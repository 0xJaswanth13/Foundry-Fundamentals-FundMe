// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.19;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {
    function run() external returns (FundMe) {
        // Before broadcast not at real transaction
        HelperConfig helperConfig = new HelperConfig();
        address ethUsdpriceFeed = helperConfig.activeNetworkConfig();

        vm.startBroadcast();
        FundMe fundMe = new FundMe(ethUsdpriceFeed); // 0x694AA1769357215DE4FAC081bf1f309aDC325306
        vm.stopBroadcast();
        return fundMe;
    }
}
