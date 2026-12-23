// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {VestingWallet} from "@openzeppelin/contracts/finance/VestingWallet.sol";

/// @title AlifVault
/// @notice Locks a share of ALIF. Nothing unlocks for 90 days. From then on it unlocks evenly, second by second, until day
///         730. There is no jump on day 90, so no large amount can reach the market at once. Anyone may call release, but
///         only the owner is paid. This is OpenZeppelin's VestingWallet with ALIF's fixed dates.
contract AlifVault is VestingWallet {
    uint64 public constant LOCKED_FOR = 90 days;
    uint64 public constant ALL_UNLOCKED_AFTER = 730 days;

    error CannotRenounce();

    constructor(address owner_, uint64 created)
        VestingWallet(owner_, created + LOCKED_FOR, ALL_UNLOCKED_AFTER - LOCKED_FOR)
    {}

    /// @dev Without an owner the ALIF inside could never be released.
    function renounceOwnership() public pure override {
        revert CannotRenounce();
    }
}
