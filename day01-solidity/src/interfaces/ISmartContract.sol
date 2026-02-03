// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;


interface ISmartContract {
    error InsufficientBalance(uint256 available, uint256 requested);

    event BalanceUpdated(address indexed user, uint256 newBalance);

    function getHalfAnswerOfLife() external view returns (uint256);

    function getPoCIsWhat() external view returns (string memory);

    function editMyCity(string calldata _newCity) external;

    function getMyFullName() external view returns (string memory);

    function comlpeteHalfAnswerOfLife() external;

    function hashMyMessage(string calldata _message) external pure returns (bytes32);

    function getMyBalance() external view returns (uint256);

    function addToBalance() external payable;

    function withdrawFromBalance(uint256 _amount) external;

}