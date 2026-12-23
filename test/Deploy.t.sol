// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {stdJson} from "forge-std/StdJson.sol";
import {Deploy} from "../script/Deploy.s.sol";
import {AlifToken} from "../src/AlifToken.sol";

contract MockSafe {
    address[] public owners;
    uint256 public getThreshold;

    constructor(uint256 n, uint256 t, address extra) {
        for (uint160 i = 1; i < n; ++i) owners.push(address(i + 100));
        owners.push(extra);
        getThreshold = t;
    }

    function getOwners() external view returns (address[] memory) {
        return owners;
    }
}

contract DeployTest is Test {
    using stdJson for string;

    Deploy d = new Deploy();
    address deployer = makeAddr("deployer");
    address founder = makeAddr("founder");
    address good = address(new MockSafe(5, 3, address(200)));
    uint64 start = uint64(block.timestamp + 2 hours);

    function test_Works() public {
        AlifToken t = d.deploy(deployer, good, founder, start);
        assertEq(t.solverRewards().safe(), good);
        assertEq(t.founderVault().owner(), founder);
        assertEq(t.mining().miningStart(), start);
        assertEq(t.mining().clauses(), 480);
    }

    function test_RefusesMainNetworks() public {
        uint256[3] memory ids = [uint256(56), 1, 8453];
        for (uint256 i; i < 3; ++i) {
            vm.chainId(ids[i]);
            vm.expectRevert(Deploy.TestNetworksOnly.selector);
            d.deploy(deployer, good, founder, start);
        }
    }

    function test_RefusesWeakSetups() public {
        address weak = address(new MockSafe(5, 2, address(200)));
        address few = address(new MockSafe(4, 3, address(200)));
        address own = address(new MockSafe(5, 3, deployer));
        vm.expectRevert(Deploy.SafeTooWeak.selector);
        d.deploy(deployer, weak, founder, start);
        vm.expectRevert(Deploy.SafeTooWeak.selector);
        d.deploy(deployer, few, founder, start);
        vm.expectRevert(Deploy.DeployerIsSigner.selector);
        d.deploy(deployer, own, founder, start);
        vm.expectRevert(Deploy.FounderMustBeSeparate.selector);
        d.deploy(deployer, good, deployer, start);
        vm.expectRevert(Deploy.StartTooSoon.selector);
        d.deploy(deployer, good, founder, uint64(block.timestamp + 59 minutes));
    }
}
