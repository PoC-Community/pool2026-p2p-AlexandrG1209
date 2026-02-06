// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Vault.sol";
import "./mocks/MaliciousToken.sol";

contract VaultReentrancyTest is Test {
    Vault vault;
    MaliciousToken mal;

    address attacker = address(0xBEEF);

    function setUp() public {

        mal = new MaliciousToken();

        vault = new Vault(address(mal));

        mal.setVault(address(vault));

        mal.mint(attacker, 1000 ether);

        vm.prank(attacker);
        mal.approve(address(vault), type(uint256).max);
    }
        function testWithdrawIsProtectedFromReentrancy() public {
        
        vm.prank(attacker);
        vault.deposit(1000 ether);

        assertEq(vault.sharesOf(attacker), 1000 ether);

        mal.startAttack();

        vm.prank(attacker);

        vm.expectRevert();
        vault.withdrawAll();

        assertEq(vault.totalShares(), 1000 ether);
        assertEq(vault.totalAssets(), 1000 ether);

        assertEq(mal.balanceOf(attacker), 0);
    }


}
