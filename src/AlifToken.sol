// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {ERC20Permit} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {AlifMining} from "./AlifMining.sol";
import {AlifSolverRewards} from "./AlifSolverRewards.sol";
import {AlifVault} from "./AlifVault.sol";
import {IAlifToken} from "./IAlifToken.sol";

/// @title ALIF
/// @notice At most 21,000,000 ALIF can ever be created:
///           50%  people whose solutions to published problems are confirmed   (AlifSolverRewards)
///           30%  miners                                                       (AlifMining)
///           10%  the project, locked in a vault                               (AlifVault)
///           10%  the founder, locked in a vault                               (AlifVault)
///
///         Creating this contract creates the other four in the same transaction, so there is no setup step to get wrong
///         or to attack. There is no owner, no pause, no blacklist, no transfer fee and no way to upgrade or change it.
///         Burned ALIF is gone: the limits count every token ever created, so a burn never makes room for new ones.
contract AlifToken is ERC20, ERC20Burnable, ERC20Permit, IAlifToken {
    uint256 public constant MAX_SUPPLY = 21_000_000e18;
    uint256 public constant SOLVER_LIMIT = 10_500_000e18;
    uint256 public constant MINING_LIMIT = 6_300_000e18;
    uint256 public constant PROJECT_SHARE = 2_100_000e18;
    uint256 public constant FOUNDER_SHARE = 2_100_000e18;

    AlifMining public immutable mining;
    AlifSolverRewards public immutable solverRewards;
    AlifVault public immutable projectVault;
    AlifVault public immutable founderVault;

    /// @notice All ALIF ever created, including what was burned later.
    uint256 public totalCreated;
    uint256 public createdByMining;
    uint256 public createdForSolvers;

    error NotAllowed();
    error LimitReached();
    error BadAddress();
    error ZeroAmount();

    event VerificationRequested(address indexed from, bytes32 indexed taskId, uint256 burned);

    /// @param safe         Multisig that owns the project vault and approves solver rewards. Must already be a contract.
    /// @param founder      Owner of the founder vault.
    /// @param miningStart  When mining can open. Publish it well ahead, so nobody gets a head start.
    /// @param puzzle       Size of the mining puzzle, fixed for good.
    /// @param firstTarget  Starting difficulty. A lower number is harder.
    constructor(address safe, address founder, uint64 miningStart, AlifMining.Puzzle memory puzzle, uint256 firstTarget)
        ERC20("ALIF", "ALIF")
        ERC20Permit("ALIF")
    {
        if (safe.code.length == 0 || founder == address(0) || founder == safe) revert BadAddress();
        mining = new AlifMining(miningStart, puzzle, firstTarget);
        solverRewards = new AlifSolverRewards(safe);
        projectVault = new AlifVault(safe, uint64(block.timestamp));
        founderVault = new AlifVault(founder, uint64(block.timestamp));
        totalCreated = PROJECT_SHARE + FOUNDER_SHARE;
        _mint(address(projectVault), PROJECT_SHARE);
        _mint(address(founderVault), FOUNDER_SHARE);
    }

    /// @inheritdoc IAlifToken
    function mint(address to, uint256 amount) external {
        if (msg.sender == address(mining)) {
            if ((createdByMining += amount) > MINING_LIMIT) revert LimitReached();
        } else if (msg.sender == address(solverRewards)) {
            if ((createdForSolvers += amount) > SOLVER_LIMIT) revert LimitReached();
        } else {
            revert NotAllowed();
        }
        totalCreated += amount; // can't pass MAX_SUPPLY: the limits and the two vault shares add up to it exactly
        _mint(to, amount);
    }

    /// @notice Burns ALIF and records a request to check a proof. It only records the request; checking happens elsewhere.
    function burnForVerification(bytes32 taskId, uint256 amount) external {
        if (amount == 0) revert ZeroAmount();
        _burn(msg.sender, amount);
        emit VerificationRequested(msg.sender, taskId, amount);
    }
}
