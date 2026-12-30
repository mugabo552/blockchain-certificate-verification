
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CertificateVerification {

    address public owner;

    struct Certificate {
        bytes32 certificateHash;
        uint256 issueDate;
        bool isRevoked;
    }

    mapping(bytes32 => Certificate) public certificates;

    event CertificateIssued(
        bytes32 indexed certificateId,
        bytes32 certificateHash
    );

    event CertificateRevoked(bytes32 indexed certificateId);

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only institution can perform this action");
        _;
    }

    function issueCertificate(
        bytes32 certificateId,
        bytes32 certificateHash
    ) public onlyOwner {

        require(
            certificates[certificateId].issueDate == 0,
            "Certificate already exists"
        );

        require(certificateHash != bytes32(0), "Invalid certificate hash");

        certificates[certificateId] = Certificate(
            certificateHash,
            block.timestamp,
            false
        );

        emit CertificateIssued(certificateId, certificateHash);
    }

    function verifyCertificate(
        bytes32 certificateId,
        bytes32 certificateHash
    ) public view returns (bool) {

        Certificate memory cert = certificates[certificateId];

        return (
            cert.issueDate != 0 &&
            cert.certificateHash == certificateHash &&
            !cert.isRevoked
        );
    }

    function revokeCertificate(
        bytes32 certificateId
    ) public onlyOwner {

        require(
            certificates[certificateId].issueDate != 0,
            "Certificate does not exist"
        );

        require(
            !certificates[certificateId].isRevoked,
            "Certificate already revoked"
        );

        certificates[certificateId].isRevoked = true;

        emit CertificateRevoked(certificateId);
    }
}
