// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "./mocks/MockERC20.sol";
import "../src/Vault.sol";

contract VaultTest is Test {
    Vault vault;
    MockERC20 token;

    address alice = address(0x1);
    address owner = address(this);

    function setUp() public {
        // deploy mock token
        token = new MockERC20();
        vault = new Vault(address(token));

        token.mint(alice, 1000 ether);
        token.mint(owner, 100 ether);

        vm.prank(alice);
        token.approve(address(vault), type(uint256).max);
         vm.prank(owner);
        token.approve(address(vault), type(uint256).max);

    }

    function testRewardFlow() public {
        vm.prank(alice);
        vault.deposit(1000 ether);


        assertEq(vault.sharesOf(alice), 1000 ether);
        assertEq(vault.totalShares(), 1000 ether);

        vm.prank(owner);
        vault.addReward(100 ether);

        uint256 ratio = vault.currentRatio();
        assertEq(ratio, 1.1e18);

        vm.prank(alice);
        uint256 assets = vault.withdrawAll();

        assertEq(assets, 1100 ether);
        assertEq(token.balanceOf(alice), 1100 ether);
    }

    function testCannotAddRewardToEmptyVault() public {
        vm.expectRevert(Vault.ZeroShares.selector);
        vault.addReward(100 ether);
    }
}