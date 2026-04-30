/**
 * This is an integration test script for our FundMe contract. In this script,
 *      we will interact with the most recently deployed FundMe contract and test its functions.
 */

// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundToContract is Script {
    uint256 constant SEND_AMOUNT = 0.01 ether;

    function fundToContract(address mostRecentlyDeployed) external {
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).fund{value: SEND_AMOUNT}();
        console.log("Contract funded with %s ETH", SEND_AMOUNT);
        vm.stopBroadcast();
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        FundToContract(payable(address(this))).fundToContract(mostRecentlyDeployed); // Funds the contract with 0.01 ETH
    }
}

contract RemoveFundsFromContract is Script {
    function withdrawFundsFromContract(address mostRecentlyDeployed) external {
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).withdraw();
        vm.stopBroadcast();
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        RemoveFundsFromContract(payable(address(this))).withdrawFundsFromContract(mostRecentlyDeployed); // Withdraws all funds from the contract
    }
}
