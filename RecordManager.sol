// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.20;

contract RecordManager {
    address public owner;

    mapping(address => bool) public admins;

    struct Record {
        uint256 id;
        string description;
        address author;
        bool active;
        uint256 createdAt;
    }

    mapping(uint256 => Record) private records;
    uint256 public recordCounter;

    event AdminAdded(address indexed admin);
    event AdminRemoved(address indexed admin);
    event RecordCreated(uint256 indexed id, string description, address indexed author);
    event RecordUpdated(uint256 indexed id, string newDescription);
    event RecordDeactivated(uint256 indexed id);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }

    modifier onlyAdmin() {
        require(admins[msg.sender], "Only admin can perform this action");
        _;
    }

    modifier recordExists(uint256 id) {
        require(id > 0 && id <= recordCounter, "Record does not exist");
        _;
    }

    modifier recordIsActive(uint256 id) {
        require(records[id].active, "Record is not active");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function addAdmin(address admin) public onlyOwner {
        require(admin != address(0), "Invalid admin address");
        require(!admins[admin], "Address is already admin");

        admins[admin] = true;

        emit AdminAdded(admin);
    }

    function removeAdmin(address admin) public onlyOwner {
        require(admins[admin], "Address is not admin");

        admins[admin] = false;

        emit AdminRemoved(admin);
    }

    function createRecord(string memory description) public onlyAdmin {
        require(bytes(description).length > 0, "Description cannot be empty");

        recordCounter++;

        records[recordCounter] = Record(
            recordCounter,
            description,
            msg.sender,
            true,
            block.timestamp
        );

        emit RecordCreated(recordCounter, description, msg.sender);
    }

    function updateRecord(uint256 id, string memory newDescription)
        public
        onlyAdmin
        recordExists(id)
        recordIsActive(id)
    {
        require(bytes(newDescription).length > 0, "Description cannot be empty");

        records[id].description = newDescription;

        emit RecordUpdated(id, newDescription);
    }

    function deactivateRecord(uint256 id)
        public
        onlyAdmin
        recordExists(id)
        recordIsActive(id)
    {
        records[id].active = false;

        emit RecordDeactivated(id);
    }

    function getRecord(uint256 id)
        public
        view
        recordExists(id)
        returns (
            uint256,
            string memory,
            address,
            bool,
            uint256
        )
    {
        Record memory record = records[id];

        return (
            record.id,
            record.description,
            record.author,
            record.active,
            record.createdAt
        );
    }
}