// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ProfileSystem {
    enum Role { GUEST, USER, ADMIN}
    struct UserProfile {
        string username;
        uint256 level;
        Role role;
        uint256 lastUpdated;
    }

    mapping(address => UserProfile) public profiles;

    error UserAlreadyExists(address userAddress);
    error EmptyUsername();
    error UserNotRegistered(address userAddress);

    event ProfileCreated(address indexed user, string username);
    event LevelUp(address indexed user, uint256 newLevel);


    modifier onlyRegistered() {
        if (profiles[msg.sender].level == 0) {
            revert UserNotRegistered(msg.sender);
        }
        _;
    }

    function createProfile(string calldata _username) external {
        if (bytes(_username).length == 0) {
            revert EmptyUsername();
        }
        if (profiles[msg.sender].role != Role.GUEST) {
            revert UserAlreadyExists(msg.sender);
        }
        profiles[msg.sender] = UserProfile({
            username: _username,
            level: 1,
            role: Role.USER,
            lastUpdated: block.timestamp
        });

        emit ProfileCreated(msg.sender, _username);
    }

    function levelUp() external onlyRegistered {
        profiles[msg.sender].level += 1;
        profiles[msg.sender].lastUpdated = block.timestamp;

        emit LevelUp(msg.sender, profiles[msg.sender].level);
    }


}
