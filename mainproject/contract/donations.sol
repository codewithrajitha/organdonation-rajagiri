// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract HospitalManagement {

    uint public organRequestCount = 0;
    uint public bloodRequestCount = 0;

    struct OrganRequest {
        uint id;
        uint organId;
        uint hospitalId;
        uint userId;
        string organName;
        string userName;
        string requestDetail;
        string status;
    }

    struct BloodRequest {
        uint id;
        uint bankId;
        uint userId;
        string bloodGroup;
        string quantity;
        string status;
    }

    mapping(uint => OrganRequest) public organRequests;
    mapping(uint => BloodRequest) public bloodRequests;

    event RequestAdded(
        uint indexed id,
        uint organId,
        uint hospitalId,
        uint userId,
        string organName,
        string userName,
        string requestDetail,
        string status
    );

    event BloodAdded(
        uint indexed id,
        uint bankId,
        uint userId,
        string bloodGroup,
        string quantity,
        string status
    );

    function addRequest(
        uint _id,
        uint _organId,
        uint _hospitalId,
        uint _userId,
        string memory _organName,
        string memory _userName,
        string memory _requestDetail,
        string memory _status
    ) public returns (uint) {
        organRequests[_id] = OrganRequest(
            _id,
            _organId,
            _hospitalId,
            _userId,
            _organName,
            _userName,
            _requestDetail,
            _status
        );

        emit RequestAdded(_id, _organId, _hospitalId, _userId, _organName, _userName, _requestDetail, _status);
        organRequestCount++;
        return _id;
    }

    function addBlood(
        uint _bankId,
        uint _userId,
        string memory _bloodGroup,
        string memory _quantity,
        string memory _status
    ) public returns (uint) {
        bloodRequests[bloodRequestCount] = BloodRequest(
            bloodRequestCount,
            _bankId,
            _userId,
            _bloodGroup,
            _quantity,
            _status
        );

        emit BloodAdded(bloodRequestCount, _bankId, _userId, _bloodGroup, _quantity, _status);
        bloodRequestCount++;
        return bloodRequestCount - 1;
    }
}