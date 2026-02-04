// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/// @title TokenVault
/// @notice Custody vault that lets users deposit and withdraw ERC20 tokens.
/// @dev
/// - `balances[user][token]` tracks each user's credited deposits per token.
/// - `totalDeposits[token]` tracks the aggregate credited balance per token.
/// - Deposits support fee-on-transfer tokens by crediting the actual balance delta.
/// - The owner can only pause/unpause; there are no admin withdrawals.
contract TokenVault is Ownable, Pausable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    /// @notice User balances per token.
    mapping(address => mapping(address => uint256)) private balances;

    /// @notice Aggregate deposits credited to this vault per token.
    mapping(address => uint256) private totalDeposits;

    /// @notice Emitted when a user deposits tokens into the vault.
    /// @param user The depositor whose balance is credited.
    /// @param token The ERC20 token deposited.
    /// @param amount The actual amount received (supports fee-on-transfer tokens).
    /// @param timestamp The block timestamp when the deposit was credited.
    event Deposited(address indexed user, address indexed token, uint256 amount, uint256 timestamp);

    /// @notice Emitted when a user withdraws tokens from the vault.
    /// @param user The withdrawer whose balance is debited.
    /// @param token The ERC20 token withdrawn.
    /// @param amount The amount withdrawn (sent from the vault).
    /// @param timestamp The block timestamp when the withdrawal was executed.
    event Withdrawn(address indexed user, address indexed token, uint256 amount, uint256 timestamp);

    error ZeroTokenAddress();
    error ZeroAmount();
    error InsufficientBalance(uint256 available, uint256 required);

    constructor() Ownable(msg.sender) {}

    /// @notice Deposit an ERC20 token into the vault.
    /// @dev Credits the user with the actual received amount to support fee-on-transfer tokens.
    /// @param token ERC20 token address.
    /// @param amount Amount to transfer from the caller (input amount, may differ from received).
    function deposit(address token, uint256 amount) external nonReentrant whenNotPaused {
        if (token == address(0)) revert ZeroTokenAddress();
        if (amount == 0) revert ZeroAmount();

        IERC20 erc20 = IERC20(token);
        uint256 balanceBefore = erc20.balanceOf(address(this));

        erc20.safeTransferFrom(msg.sender, address(this), amount);

        uint256 balanceAfter = erc20.balanceOf(address(this));
        uint256 received = balanceAfter - balanceBefore;

        balances[msg.sender][token] += received;
        totalDeposits[token] += received;

        emit Deposited(msg.sender, token, received, block.timestamp);
    }

    /// @notice Withdraw a previously deposited ERC20 token from the vault.
    /// @dev Uses checks-effects-interactions and does not allow owner/admin withdrawals.
    /// @param token ERC20 token address.
    /// @param amount Amount to withdraw.
    function withdraw(address token, uint256 amount) external nonReentrant whenNotPaused {
        if (token == address(0)) revert ZeroTokenAddress();
        if (amount == 0) revert ZeroAmount();

        uint256 available = balances[msg.sender][token];
        if (available < amount) revert InsufficientBalance(available, amount);

        balances[msg.sender][token] = available - amount;
        totalDeposits[token] -= amount;

        IERC20(token).safeTransfer(msg.sender, amount);

        emit Withdrawn(msg.sender, token, amount, block.timestamp);
    }

    /// @notice Pause deposits and withdrawals.
    /// @dev Only callable by the owner. Does not grant any withdrawal privileges.
    function pause() external onlyOwner {
        _pause();
    }

    /// @notice Unpause deposits and withdrawals.
    /// @dev Only callable by the owner.
    function unpause() external onlyOwner {
        _unpause();
    }

    /// @notice Get a user's credited balance for a token.
    /// @param user User address.
    /// @param token ERC20 token address.
    /// @return The user's credited deposit balance for the token.
    function getUserBalance(address user, address token) external view returns (uint256) {
        return balances[user][token];
    }

    /// @notice Get the aggregate credited vault balance for a token.
    /// @param token ERC20 token address.
    /// @return The total credited deposits for the token.
    function getTotalDeposits(address token) external view returns (uint256) {
        return totalDeposits[token];
    }
}
