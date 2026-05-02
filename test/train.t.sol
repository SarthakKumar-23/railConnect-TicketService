// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import "../src/TrainTkt.sol";

contract TrainTktTest is Test {
    TrainTkt public rail;

    function setUp() public {
        address owner = vm.addr(1);
        // address user1 = vm.addr(2);
        // address user2 = vm.addr(3);
        // address attacker = vm.addr(4);

        vm.prank(owner);
        rail = new TrainTkt();
    }

    function testAddTrain() public {
        address owner = vm.addr(1);
        vm.prank(owner);

        rail.addTrain(1, "Express", 20, 1 ether);

        (string memory trainName, uint256 totalSeats, uint256 bookedSeats, uint256 price) = rail.trains(1);

        assertEq(trainName, "Express");
        assertEq(totalSeats, 20);
        assertEq(bookedSeats, 0);
        assertEq(price, 1 ether);
    }

    function testUserCanBookTicket() public {
        address owner = vm.addr(1);
        address user1 = vm.addr(2);
        address user2 = vm.addr(3);

        vm.prank(owner);
        rail.addTrain(1, "Avantika", 10, 0.01 ether);

        vm.deal(user1, 0.01 ether);
        vm.deal(user2, 0.01 ether);

        vm.prank(user1);
        rail.bookTicket{value: 0.01 ether}(1, "Indore", "Ratlam", block.timestamp + 1 days, block.timestamp + 2 days);

        vm.prank(user2);
        rail.bookTicket{value: 0.01 ether}(1, "Ratlam", "Indore", block.timestamp + 1 days, block.timestamp + 2 days);

        assertEq(rail.s_ticketCounter(), 2);
        (,, uint256 bookedSeats,) = rail.trains(1);
        assertEq(bookedSeats, 2);
    }

    function testUserCanCancelTicket() public {
        address owner = vm.addr(1);
        address user1 = vm.addr(2);
        address user2 = vm.addr(3);

        vm.prank(owner);
        rail.addTrain(1, "Avantika", 10, 0.01 ether);

        vm.deal(user1, 0.01 ether);
        vm.deal(user2, 0.01 ether);

        vm.prank(user1);
        rail.bookTicket{value: 0.01 ether}(1, "Indore", "Ratlam", block.timestamp + 1 days, block.timestamp + 2 days);

        vm.prank(user2);
        rail.bookTicket{value: 0.01 ether}(1, "Ratlam", "Indore", block.timestamp + 1 days, block.timestamp + 2 days);

        vm.prank(user1);
        rail.cancelTicket(1);

        vm.prank(user2);
        rail.cancelTicket(2);

        vm.expectRevert();
        rail.getTicketDetails(2);

        (,, uint256 bookedSeats,) = rail.trains(1);
        assertEq(bookedSeats, 0);
    }

    ///////// Invariant tests /////////

    function invariantNonOwnerCannotAddTrain() public {
        address user1 = vm.addr(2);

        vm.prank(user1);

        vm.expectRevert(abi.encodeWithSelector(TrainTkt.NotOwner.selector));

        rail.addTrain(1, "Rajdhani", 20, 1e15);
    }

    function invariantOwnerAddTrainWithZeroSeats() public {
        address owner = vm.addr(1);

        vm.prank(owner);

        vm.expectRevert(abi.encodeWithSelector(TrainTkt.InvalidSeats.selector));

        rail.addTrain(1, "veerBhumi", 0, 1e16);
    }

    function invariantOwnerAddTrainWithZeroPrice() public {
        address owner = vm.addr(1);

        vm.prank(owner);

        vm.expectRevert(abi.encodeWithSelector(TrainTkt.InvalidAmount.selector));

        rail.addTrain(1, "Demu", 10, 0);
    }

    function testOwnerCannotAddDuplicateTrain() public {
        address owner = vm.addr(1);

        vm.prank(owner);

        rail.addTrain(1, "Express", 20, 1 ether);

        vm.prank(owner);

        vm.expectRevert(abi.encodeWithSelector(TrainTkt.AlreadyTrainExists.selector));

        rail.addTrain(1, "Express", 20, 1 ether);
    }
}
