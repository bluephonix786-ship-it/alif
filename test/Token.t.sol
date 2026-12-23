// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "./Base.sol";
import {IERC20Errors} from "@openzeppelin/contracts/interfaces/draft-IERC6093.sol";

contract TokenTest is Base {
    function test_SharesAddUpAndOnlyVaultsAreFilled() public view {
        assertEq(token.SOLVER_LIMIT() + token.MINING_LIMIT() + token.PROJECT_SHARE() + token.FOUNDER_SHARE(), token.MAX_SUPPLY());
        assertEq(token.SOLVER_LIMIT(), solver.LIMIT());
        assertEq(token.MINING_LIMIT(), mining.LIMIT());
        assertEq(token.totalSupply(), 4_200_000e18);
        assertEq(token.totalCreated(), 4_200_000e18);
        assertEq(token.balanceOf(address(token.projectVault())), 2_100_000e18);
        assertEq(token.balanceOf(address(token.founderVault())), 2_100_000e18);
        assertEq(token.projectVault().owner(), safe);
        assertEq(token.founderVault().owner(), founder);
        assertEq(address(mining.token()), address(token));
        assertEq(address(solver.token()), address(token));
        assertEq(solver.safe(), safe);
    }

    function testFuzz_NobodyElseCanMint(address who, uint256 amount) public {
        vm.assume(who != address(mining) && who != address(solver));
        vm.prank(who);
        vm.expectRevert(AlifToken.NotAllowed.selector);
        token.mint(who, amount);
    }

    function test_EachPoolHasItsOwnLimit() public {
        vm.startPrank(address(mining));
        token.mint(miner, 6_300_000e18);
        vm.expectRevert(AlifToken.LimitReached.selector);
        token.mint(miner, 1);
        vm.stopPrank();
        vm.startPrank(address(solver));
        token.mint(miner, 10_500_000e18);
        vm.expectRevert(AlifToken.LimitReached.selector);
        token.mint(miner, 1);
        vm.stopPrank();
        assertEq(token.totalSupply(), token.MAX_SUPPLY());
        assertEq(token.totalCreated(), token.MAX_SUPPLY());
    }

    function test_BurnedTokensNeverComeBack() public {
        vm.prank(address(mining));
        token.mint(miner, 6_300_000e18);
        vm.prank(miner);
        token.burn(6_300_000e18);
        assertEq(token.totalSupply(), 4_200_000e18);
        assertEq(token.totalCreated(), 10_500_000e18);
        vm.prank(address(mining));
        vm.expectRevert(AlifToken.LimitReached.selector);
        token.mint(miner, 1);
    }

    function test_BurnForVerification() public {
        vm.prank(address(mining));
        token.mint(miner, 5e18);
        vm.startPrank(miner);
        vm.expectRevert(AlifToken.ZeroAmount.selector);
        token.burnForVerification("t", 0);
        vm.expectEmit();
        emit AlifToken.VerificationRequested(miner, "t", 2e18);
        token.burnForVerification("t", 2e18);
        vm.expectPartialRevert(IERC20Errors.ERC20InsufficientBalance.selector);
        token.burnForVerification("t", 4e18);
        assertEq(token.balanceOf(miner), 3e18);
    }

    function test_BadSetupIsRefused() public {
        AlifMining.Puzzle memory p = easy();
        vm.expectRevert(AlifToken.BadAddress.selector);
        new AlifToken(makeAddr("not a contract"), founder, start, p, 1 << 200);
        vm.expectRevert(AlifToken.BadAddress.selector);
        new AlifToken(safe, address(0), start, p, 1 << 200);
        vm.expectRevert(AlifToken.BadAddress.selector);
        new AlifToken(safe, safe, start, p, 1 << 200);
    }

    function test_Permit() public {
        (address owner, uint256 key) = makeAddrAndKey("holder");
        bytes32 inner = keccak256(
            abi.encode(keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)"), owner, miner, 7e18, 0, block.timestamp)
        );
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(key, keccak256(abi.encodePacked("\x19\x01", token.DOMAIN_SEPARATOR(), inner)));
        token.permit(owner, miner, 7e18, block.timestamp, v, r, s);
        assertEq(token.allowance(owner, miner), 7e18);
        vm.expectRevert();
        token.permit(owner, miner, 7e18, block.timestamp, v, r, s);
    }

    // ------------------------------------------------------------ vaults

    function test_VaultHasNoJump() public {
        AlifVault v = token.founderVault();
        uint256 t0 = block.timestamp;
        vm.warp(t0 + 90 days);
        assertEq(v.releasable(address(token)), 0);
        v.release(address(token));
        assertEq(token.balanceOf(founder), 0);
        vm.warp(t0 + 91 days);
        assertEq(v.releasable(address(token)), 2_100_000e18 / uint256(640)); // about 3,281 ALIF a day
        vm.warp(t0 + 730 days);
        v.release(address(token)); // sent by a stranger, still pays the founder
        assertEq(token.balanceOf(founder), 2_100_000e18);
    }

    function testFuzz_VaultNeverPaysEarly(uint32[8] memory steps) public {
        AlifVault v = token.founderVault();
        uint256 t0 = block.timestamp;
        for (uint256 i; i < 8; ++i) {
            skip(steps[i] % 120 days);
            v.release(address(token));
            uint256 age = block.timestamp - t0;
            uint256 allowed = age <= 90 days ? 0 : age >= 730 days ? 2_100_000e18 : (2_100_000e18 * (age - 90 days)) / 640 days;
            assertEq(token.balanceOf(founder), allowed);
        }
    }

    function test_VaultOwnerCannotRenounceAndStrangerCannotTake() public {
        AlifVault v = token.founderVault();
        vm.prank(founder);
        vm.expectRevert(AlifVault.CannotRenounce.selector);
        v.renounceOwnership();
        vm.expectRevert();
        v.transferOwnership(address(this));
    }
}
