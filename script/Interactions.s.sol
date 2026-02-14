// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "src/FundMe.sol";

contract FundFundMe is Script {
    uint256 constant SEND_VALUE = 5 ether;

    function run() external {
        address mostRecentDeployedContract = DevOpsTools
            .get_most_recent_deployment("FundMe", block.chainid);
        vm.startBroadcast();
        fundFundMe(mostRecentDeployedContract);
        vm.stopBroadcast();
    }

    function fundFundMe(address mostRecentDeployedContract) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentDeployedContract)).fund{value: SEND_VALUE}();
        vm.stopBroadcast();
    }
}

contract WithdrawFundMe is Script {
    uint256 constant SEND_VALUE = 5 ether;

    function run() external {
        address mostRecentDeployedContract = DevOpsTools
            .get_most_recent_deployment("FundMe", block.chainid);
        vm.startBroadcast();
        withdrawFundMe(mostRecentDeployedContract);
        vm.stopBroadcast();
    }

    function withdrawFundMe(address mostRecentDeployedContract) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentDeployedContract)).withdraw();
        vm.stopBroadcast();
    }
}
