// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {TrainTkt} from "../src/TrainTkt.sol";

contract DeployTrainTkt is Script {

    function run() external returns(TrainTkt) {

        uint256 deployerKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerKey);

        TrainTkt rail = new TrainTkt();

        vm.stopBroadcast();

        return rail;
    }
}
