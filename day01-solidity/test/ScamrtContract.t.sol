// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "..//src/SmartContract.sol";

contract SmartContractHelper is Test {
	SmartContract smartcontract;

	function setUp() public {
		smartcontract = new SmartContract();
	}

	function testGetHalfAnswerOfLife() public {
		uint256 halfAnswer = smartcontract.getHalfAnswerOfLife();
		assertEq(halfAnswer, 21);
	}
}

		
