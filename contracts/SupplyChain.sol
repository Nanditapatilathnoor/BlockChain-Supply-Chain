// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract SupplyChain {
    struct Batch {
        string batchId;
        string cropName;
        address currentOwner;
        string originHash; // Hash of initial details
        uint256 timestamp;
        bool isRegistered;
        uint8 approvalCount;
        bool isApproved;
        bool isRecalled;
        bool hasFraudFlag;
        bool hasColdChainViolation;
        uint256 carbonScore; // Distance in km
    }

    struct Inspection {
        string imageHash;
        string qualityGrade;
        string inspectorId;
        uint256 timestamp;
    }

    struct Checkpoint {
        string locationHash;
        uint256 timestamp;
    }

    struct ColdChainReading {
        int256 temperature;
        uint256 humidity;
        uint256 timestamp;
    }

    mapping(string => Batch) public batches;
    mapping(string => Inspection[]) public batchInspections;
    mapping(string => Checkpoint[]) public batchCheckpoints;
    mapping(string => address[]) public ownershipHistory;
    mapping(string => mapping(address => bool)) public hasApproved;
    mapping(string => ColdChainReading[]) public batchColdChainReadings;

    event BatchCreated(string batchId, string cropName, address farmer, uint256 timestamp);
    event InspectionAdded(string batchId, string qualityGrade, string inspectorId, uint256 timestamp);
    event CheckpointAdded(string batchId, string locationHash, uint256 timestamp);
    event OwnershipTransferred(string batchId, address from, address to, uint256 timestamp);
    event BatchApproved(string batchId, address approver, uint8 totalApprovals, uint256 timestamp);
    event BatchRecalled(string batchId, address initiator, uint256 timestamp);
    event ColdChainReadingAdded(string batchId, int256 temperature, uint256 humidity, uint256 timestamp);
    event FraudFlagged(string batchId, string reason, uint256 timestamp);
    event ColdChainViolationFlagged(string batchId, uint256 timestamp);

    function createBatch(string memory _batchId, string memory _cropName, string memory _originHash) public {
        require(!batches[_batchId].isRegistered, "Batch already exists");
        
        batches[_batchId] = Batch({
            batchId: _batchId,
            cropName: _cropName,
            currentOwner: msg.sender,
            originHash: _originHash,
            timestamp: block.timestamp,
            isRegistered: true,
            approvalCount: 0,
            isApproved: false,
            isRecalled: false,
            hasFraudFlag: false,
            hasColdChainViolation: false,
            carbonScore: 0
        });

        ownershipHistory[_batchId].push(msg.sender);
        emit BatchCreated(_batchId, _cropName, msg.sender, block.timestamp);
    }

    function approveBatch(string memory _batchId) public {
        require(batches[_batchId].isRegistered, "Batch does not exist");
        require(!hasApproved[_batchId][msg.sender], "Already approved by this user");

        hasApproved[_batchId][msg.sender] = true;
        batches[_batchId].approvalCount++;

        if (batches[_batchId].approvalCount >= 3) {
            batches[_batchId].isApproved = true;
        }

        emit BatchApproved(_batchId, msg.sender, batches[_batchId].approvalCount, block.timestamp);
    }

    function recallBatch(string memory _batchId) public {
        require(batches[_batchId].isRegistered, "Batch does not exist");
        batches[_batchId].isRecalled = true;
        emit BatchRecalled(_batchId, msg.sender, block.timestamp);
    }

    function addColdChainReading(string memory _batchId, int256 _temperature, uint256 _humidity) public {
        require(batches[_batchId].isRegistered, "Batch does not exist");
        
        ColdChainReading memory reading = ColdChainReading({
            temperature: _temperature,
            humidity: _humidity,
            timestamp: block.timestamp
        });

        batchColdChainReadings[_batchId].push(reading);
        emit ColdChainReadingAdded(_batchId, _temperature, _humidity, block.timestamp);

        // Cold chain rules
        if (_temperature > 8 || _temperature < -15 || _humidity > 85) {
            if (!batches[_batchId].hasColdChainViolation) {
                batches[_batchId].hasColdChainViolation = true;
                emit ColdChainViolationFlagged(_batchId, block.timestamp);
            }
        }
    }

    function addInspection(string memory _batchId, string memory _imageHash, string memory _qualityGrade, string memory _inspectorId) public {
        require(batches[_batchId].isRegistered, "Batch does not exist");

        Inspection memory newInspection = Inspection({
            imageHash: _imageHash,
            qualityGrade: _qualityGrade,
            inspectorId: _inspectorId,
            timestamp: block.timestamp
        });

        batchInspections[_batchId].push(newInspection);
        emit InspectionAdded(_batchId, _qualityGrade, _inspectorId, block.timestamp);
    }

    function addCheckpoint(string memory _batchId, string memory _locationHash, uint256 _distanceAdded) public {
        require(batches[_batchId].isRegistered, "Batch does not exist");

        Checkpoint memory newCheckpoint = Checkpoint({
            locationHash: _locationHash,
            timestamp: block.timestamp
        });

        batchCheckpoints[_batchId].push(newCheckpoint);
        batches[_batchId].carbonScore += _distanceAdded;

        // Fraud detection: moving a batch that is recalled
        if (batches[_batchId].isRecalled && !batches[_batchId].hasFraudFlag) {
            batches[_batchId].hasFraudFlag = true;
            emit FraudFlagged(_batchId, "Moved while recalled", block.timestamp);
        }

        emit CheckpointAdded(_batchId, _locationHash, block.timestamp);
    }

    function transferOwnership(string memory _batchId, address _newOwner) public {
        require(batches[_batchId].isRegistered, "Batch does not exist");

        // Fraud detection: transfer without any inspections
        if (batchInspections[_batchId].length == 0 && !batches[_batchId].hasFraudFlag) {
            batches[_batchId].hasFraudFlag = true;
            emit FraudFlagged(_batchId, "Transferred without inspection", block.timestamp);
        }

        address previousOwner = batches[_batchId].currentOwner;
        batches[_batchId].currentOwner = _newOwner;
        ownershipHistory[_batchId].push(_newOwner);

        emit OwnershipTransferred(_batchId, previousOwner, _newOwner, block.timestamp);
    }

    // Getters for arrays
    function getInspections(string memory _batchId) public view returns (Inspection[] memory) {
        return batchInspections[_batchId];
    }

    function getCheckpoints(string memory _batchId) public view returns (Checkpoint[] memory) {
        return batchCheckpoints[_batchId];
    }

    function getOwnershipHistory(string memory _batchId) public view returns (address[] memory) {
        return ownershipHistory[_batchId];
    }

    function getColdChainReadings(string memory _batchId) public view returns (ColdChainReading[] memory) {
        return batchColdChainReadings[_batchId];
    }
}
