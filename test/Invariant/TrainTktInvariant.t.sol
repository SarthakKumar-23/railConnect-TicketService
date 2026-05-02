// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {TrainTkt} from "../../src/TrainTkt.sol";
import {Handler} from "./Handler.t.sol";

contract TrainTktInvariant is Test {
    TrainTkt public rail;
    Handler public handler;

    function setUp() public {
        address owner = address(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);

        vm.prank(owner);
        rail = new TrainTkt();

        handler = new Handler(rail);

        targetContract(address(handler));
    }

    function invariant_BookedSeatsNeverExceedTotal() public view {
        (, uint256 totalSeats, uint256 bookedSeats,) = rail.trains(1);
        assertLe(bookedSeats, totalSeats);
    }

    function invariant_BookedSeatsMatchesTicket() public view {
        uint256 counter = rail.s_ticketCounter();
        uint256 active;

        for (uint256 i = 0; i <= counter; i++) {
            (,, address owner,,,,,) = rail.tickets(i);

            if (owner != address(0)) {
                active++;
            }
        }

        (,, uint256 bookedSeats,) = rail.trains(1);
        assertEq(bookedSeats, active);
    }

    function invariant_TicketOwnerShouldNotBeZero() public {
        uint256 counter = rail.s_ticketCounter();

        for (uint256 i = 1; i <= counter; i++) {
            try rail.getTicketDetails(i) returns (TrainTkt.TrainTicket memory t) {
                assertTrue(t.owner != address(0));
            } catch {}
        }
    }

    function invariant_ContractBalanceNotBeNegative() public {
        assertGe(address(rail).balance, 0);
    }

    function testFuzzAddTrain(uint256 trainId, uint256 seats, uint256 price) public {

        address owner = address(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);

        // bound values
        trainId = bound(trainId, 2, type(uint64).max);
        seats = bound(seats, 1, 900);
        price = bound(price, 1 wei, 100 ether);

        vm.prank(owner);

        rail.addTrain(trainId, "Avantika", seats, price);

        (
            string memory trainName,
            uint256 totalSeats,
            ,
            uint256 Price
        ) = rail.trains(trainId);

        assertEq(trainName, "Avantika");
        assertEq(totalSeats, seats);
        assertEq(Price, price);
    }

    function testFuzzBookAllTickets(uint256 seats) public {
        address owner = address(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        address user1 = address(0x70997970C51812dc3A010C7d01b50e0d17dc79C8);

        seats = bound(seats, 1, 50);

        vm.prank(owner);
        rail.addTrain(3, "Memoo", seats, 1e16);

        for(uint256 i = 0; i < seats; i++){
            address user = vm.addr(i + 20);

            vm.deal(user, 1e16);

            vm.prank(user);

            rail.bookTicket{value: 1e16}(3, "Kolkata", "vadodra", block.timestamp + 3600, block.timestamp + 10800);
        }

        (, uint256 totalSeats, uint256 bookedSeats, ) = rail.trains(3);

        assertEq(bookedSeats, totalSeats);

        address extraUser = vm.addr(999);

        vm.deal(extraUser, 1e16);

        vm.prank(extraUser);

        vm.expectRevert(abi.encodeWithSelector(TrainTkt.TrainFull.selector));

        rail.bookTicket{value: 1e16}(3, "Kolkata", "vadodra", block.timestamp + 3600, block.timestamp + 10800);
    }

    function testFuzzCancelTicket(uint256 trainId) public {
        address owner = address(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        address user1 = address(0x70997970C51812dc3A010C7d01b50e0d17dc79C8);
        trainId = bound(trainId, 2, 1000);

        vm.prank(owner);
        rail.addTrain(trainId, "Demoo", 100, 1 ether);

        vm.deal(user1, 1 ether);

        vm.prank(user1);
        rail.bookTicket{value: 1 ether}(trainId, "Kolkata", "vadodra", block.timestamp + 3600, block.timestamp + 10800);

        uint256 before = user1.balance;

        vm.prank(user1);
        rail.cancelTicket(1);

        uint256 afterBal = user1.balance;

        assertEq(afterBal, before + 0.9 ether);

        (, , uint256 bookedSeats, ) = rail.trains(trainId);
        assertEq(bookedSeats, 0);
    }
}
