// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

contract TrainTkt {
    error NotOwner();
    error AlreadyTrainExists();
    error InvalidSeats();
    error InvalidAmount();
    error TrainNotExists();
    error TrainFull();
    error TicketNotFound();
    error InvalidWallet();
    error RefundFailed();
    error RefundTimeOver();
    error WithdrawFailed();
    error InvalidAddress();
    error TrainDeparted();
    error NotBeforeArrival();
    error YouAlreadyTheirWhereYouWantToReach();

    // this is an event ti added train with their route details
    event TrainAdded(uint256 indexed trainId, string trainName, uint256 totalSeats, uint256 price);

    event TicketBooked(uint256 indexed ticketId, uint256 indexed trainId, address owner);

    // this is an event for cancel ticket only tickets owners called him
    event TicketCancelled(uint256 indexed ticketId);

    // this is a global ticket Counter where all tickets stored
    uint256 public s_ticketCounter;

    address public immutable s_owner;

    constructor() {
        s_owner = msg.sender;
    }

    modifier onlyOwner() {
        if (msg.sender != s_owner) {
            revert NotOwner();
        }
        _;
    }

    // here we make structure of train that we know how many seats are available and how many seats are already booked by others
    struct Train {
        string trainName;
        uint256 totalSeats;
        uint256 bookedSeats;
        uint256 price;
    }

    // now we want map all trains with their train Id number
    mapping(uint256 => Train) public trains;

    // now we struct train ticket which help to store journey details of every single user
    struct TrainTicket {
        uint256 ticketId;
        uint256 trainId;
        address owner;
        string origin;
        string destination;
        uint256 departureTime;
        uint256 arrivalTime;
        uint256 price;
    }

    // map tickets
    mapping(uint256 => TrainTicket) public tickets;

    // now we check that train exsists by true and false
    mapping(uint256 => bool) public trainExists;

    function addTrain(uint256 trainId, string memory trainName, uint256 totalSeats, uint256 price) public onlyOwner {
        if (trainExists[trainId]) {
            revert AlreadyTrainExists();
        }

        if (totalSeats == 0) {
            revert InvalidSeats();
        }

        if (price == 0) {
            revert InvalidAmount();
        }

        trains[trainId] = Train({trainName: trainName, totalSeats: totalSeats, bookedSeats: 0, price: price});

        trainExists[trainId] = true;

        emit TrainAdded(trainId, trainName, totalSeats, price);
    }

    function bookTicket(
        uint256 trainId,
        string memory origin,
        string memory destination,
        uint256 departureTime,
        uint256 arrivalTime
    ) public payable {
        if (!trainExists[trainId]) {
            revert TrainNotExists();
        }

        Train storage train = trains[trainId];

        if (train.bookedSeats >= train.totalSeats) {
            revert TrainFull();
        }

        if (msg.value != train.price) {
            revert InvalidAmount();
        }

        if (departureTime <= block.timestamp) {
            revert TrainDeparted();
        }

        if (arrivalTime <= departureTime) {
            revert NotBeforeArrival();
        }

        if (keccak256(bytes(origin)) == keccak256(bytes(destination))) {
            revert YouAlreadyTheirWhereYouWantToReach();
        }

        s_ticketCounter++;

        uint256 ticketId = s_ticketCounter;

        tickets[ticketId] = TrainTicket({
            ticketId: ticketId,
            trainId: trainId,
            owner: msg.sender,
            origin: origin,
            destination: destination,
            departureTime: departureTime,
            arrivalTime: arrivalTime,
            price: train.price
        });

        train.bookedSeats++;

        emit TicketBooked(ticketId, trainId, msg.sender);
    }

    function cancelTicket(uint256 ticketId) public {
        address owner = tickets[ticketId].owner;

        if (owner == address(0)) {
            revert TicketNotFound();
        }

        if (msg.sender != owner) {
            revert NotOwner();
        }

        TrainTicket storage ticket = tickets[ticketId];

        if (block.timestamp >= ticket.departureTime) {
            revert RefundTimeOver();
        }

        // this is a redundant and unreachable and extra gas with extra bytecode
        // if (block.timestamp >= ticket.arrivalTime){
        //     revert RefundTimeOver();
        // }

        trains[ticket.trainId].bookedSeats--;
        uint256 refundAmount = (ticket.price * 90) / 100;

        delete tickets[ticketId];

        (bool success,) = payable(owner).call{value: refundAmount}("");
        if (!success) {
            revert RefundFailed();
        }

        emit TicketCancelled(ticketId);
    }

    function getTicketDetails(uint256 ticketId) public view returns (TrainTicket memory) {
        if (tickets[ticketId].ticketId == 0) {
            revert TicketNotFound();
        }
        return tickets[ticketId];
    }

    function withdraw() public onlyOwner {
        (bool success,) = payable(s_owner).call{value: address(this).balance}("");
        if (!success) revert WithdrawFailed();
    }
}
