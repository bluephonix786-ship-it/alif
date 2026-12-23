// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

interface IAlifToken {
    /// @notice Creates new ALIF. Only the mining and solver contracts can call it, each within its own fixed limit.
    function mint(address to, uint256 amount) external;
}
