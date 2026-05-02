// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {TrainTkt} from "../../src/TrainTkt.sol";

contract Handler is Test {
    TrainTkt public rail;

    address public owner;
    address public user1;
    address public user2;

    constructor(TrainTkt _rail) {
        rail = _rail;

        owner = address(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        user1 = address(0x70997970C51812dc3A010C7d01b50e0d17dc79C8);
        user2 = address(0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC);

        vm.deal(user1, 2 ether);
        vm.deal(user2, 2 ether);

        vm.prank(owner);
        rail.addTrain(1, "ExpressX", 10, 0.01 ether);
    }

    function book(uint256 seed) public {
        user1 = address(0x70997970C51812dc3A010C7d01b50e0d17dc79C8);
        user2 = address(0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC);

        address user = seed % 2 == 0 ? user1 : user2;

        vm.prank(user);
        try rail.bookTicket{value: 0.01 ether}(
            1, "Chandigarh", "Ludhiyana", block.timestamp + 3600, block.timestamp + 10800
        ) {}
            catch {}
    }

    function cancelTicket(uint256 ticketId, uint256 seed) public {
        user1 = address(0x70997970C51812dc3A010C7d01b50e0d17dc79C8);
        user2 = address(0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC);

        address user = seed % 2 == 0 ? user1 : user2;

        vm.prank(user);
        try rail.cancelTicket(ticketId) {} catch {}
    }
}
