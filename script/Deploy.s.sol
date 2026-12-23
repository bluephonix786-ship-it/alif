// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Script, console} from "forge-std/Script.sol";
import {AlifToken} from "../src/AlifToken.sol";
import {AlifMining} from "../src/AlifMining.sol";

interface ISafe {
    function getOwners() external view returns (address[] memory);
    function getThreshold() external view returns (uint256);
}

/// @notice Deploys ALIF in one transaction, on BNB test network or a local test chain only.
contract Deploy is Script {
    error TestNetworksOnly();
    error SafeTooWeak();
    error DeployerIsSigner();
    error FounderMustBeSeparate();
    error StartTooSoon();

    function puzzle() public pure returns (AlifMining.Puzzle memory) {
        return AlifMining.Puzzle({worlds: 4, props: 32, clauses: 480, parities: 16});
    }

    uint256 public constant FIRST_TARGET = 1 << 232;

    function run() external returns (AlifToken) {
        return deploy(msg.sender, vm.envAddress("SAFE"), vm.envAddress("FOUNDER"), uint64(vm.envUint("MINING_START")));
    }

    function deploy(address deployer, address safe, address founder, uint64 miningStart) public returns (AlifToken token) {
        if (block.chainid != 97 && block.chainid != 31337) revert TestNetworksOnly();
        address[] memory owners = ISafe(safe).getOwners();
        if (owners.length < 5 || ISafe(safe).getThreshold() < 3) revert SafeTooWeak();
        for (uint256 i; i < owners.length; ++i) if (owners[i] == deployer) revert DeployerIsSigner();
        if (founder == deployer) revert FounderMustBeSeparate();
        if (miningStart < block.timestamp + 1 hours) revert StartTooSoon();

        vm.broadcast(deployer);
        token = new AlifToken(safe, founder, miningStart, puzzle(), FIRST_TARGET);

        console.log("token          ", address(token));
        console.log("mining         ", address(token.mining()));
        console.log("solver rewards ", address(token.solverRewards()));
        console.log("project vault  ", address(token.projectVault()));
        console.log("founder vault  ", address(token.founderVault()));
    }
}
