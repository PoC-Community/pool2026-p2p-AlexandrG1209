// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract Vault is ReentrancyGuard, Ownable {
    using SafeERC20 for IERC20;
    IERC20 public immutable asset;
    uint256 public totalShares;
    mapping(address => uint256) public sharesOf;

    error ZeroAmount();
    error InsufficientShares();
    error ZeroShares();

    event Deposit (address indexed user, uint256 assets, uint256 shares);
    event Withdraw(address indexed user, uint256 assets, uint256 shares);
    event RewardAdded(uint256 amount);


    constructor(address _asset) Ownable(msg.sender) {
        asset = IERC20(_asset);
    }

    function _convertToShares(uint256 assets) internal view returns (uint256) {
        uint256 _totalAssets = asset.balanceOf(address(this));
        if (totalShares == 0 || _totalAssets == 0) {
            return assets;
        }
        return (assets * totalShares) / _totalAssets;
        }

    function _convertToAssets(uint256 shares) internal view returns (uint256) {
        if (totalShares == 0) {
            return 0;
        }
         uint256 _totalAssets = asset.balanceOf(address(this));
         return (shares * _totalAssets) / totalShares;
    }


    function deposit(uint256 assets) external nonReentrant returns (uint256 shares) {
        if (assets == 0) {
            revert ZeroAmount();
        }
        shares = _convertToShares(assets);
        sharesOf[msg.sender] += shares;
        totalShares += shares;
        
        asset.safeTransferFrom(msg.sender, address(this), assets);
        emit Deposit(msg.sender, assets, shares);
    }

    function withdraw(uint256 shares) public nonReentrant returns (uint256 assets) {
        if (shares == 0) {
            revert ZeroShares();
        }

        if (sharesOf[msg.sender] < shares) {
            revert InsufficientShares();
        }

        assets = _convertToAssets(shares);
        sharesOf[msg.sender] -= shares;
        totalShares -= shares;

        asset.safeTransfer(msg.sender, assets);
        emit Withdraw(msg.sender, assets, shares);
    }

    function withdrawAll() public returns (uint256 assets) {
        return withdraw(sharesOf[msg.sender]);
    }

    function previewDeposit(uint256 assets) external view returns (uint256 shares) {
        return _convertToShares(assets);
    }

    function previewWithdraw(uint256 shares) external view returns (uint256 assets) {
        return _convertToAssets(shares);
    }
    
    function totalAssets() public view returns (uint256) {
        return asset.balanceOf(address(this));
    }

    function currentRatio() external view returns (uint256) {
        if (totalShares == 0) {
            return 1e18;
        }
        return (totalAssets() * 1e18) / totalShares;
    }

    function assetOf(address user) external view returns (uint256) {
        return _convertToAssets(sharesOf[user]);
    }

    function addReward(uint256 amount) external onlyOwner nonReentrant {
        if (amount == 0) {
            revert ZeroAmount();
        }
        if (totalShares == 0) {
            revert ZeroShares();
        }
        asset.safeTransferFrom(msg.sender, address(this), amount);
        emit RewardAdded(amount);
    }
}