// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "./Base.sol";
import {stdJson} from "forge-std/StdJson.sol";

contract MiningTest is Base {
    using stdStorage for StdStorage;
    using stdJson for string;

    function setChallenge(AlifMining m, bytes32 c, uint256 e) internal {
        stdstore.target(address(m)).sig("challenge()").checked_write(c);
        stdstore.enable_packed_slots().target(address(m)).sig("epoch()").checked_write(e);
    }

    // ------------------------------------------------------------ Python and Solidity agree

    function _vectors(string memory name, AlifMining.Puzzle memory p) internal {
        deploy(p, 1 << 200);
        string memory j = vm.readFile("test/vectors.json");
        string memory k = string.concat(".", name);
        bytes32[] memory c = j.readBytes32Array(string.concat(k, ".challenge"));
        address[] memory m = j.readAddressArray(string.concat(k, ".miner"));
        uint256[] memory e = j.readUintArray(string.concat(k, ".epoch"));
        uint256[] memory n = j.readUintArray(string.concat(k, ".nonce"));
        uint256[] memory a = j.readUintArray(string.concat(k, ".answer"));
        bytes32[] memory h = j.readBytes32Array(string.concat(k, ".hash"));
        assertGt(c.length, 0);
        for (uint256 i; i < c.length; ++i) {
            setChallenge(mining, c[i], e[i]);
            assertEq(mining.check(m[i], uint64(n[i]), a[i]), h[i]);
            // The same answer is worthless for anyone else, any other nonce and any other epoch.
            vm.expectRevert();
            mining.check(address(uint160(m[i]) ^ 1), uint64(n[i]), a[i]);
        }
    }

    function test_VectorsReal() public {
        _vectors("real", AlifMining.Puzzle(4, 32, 480, 16));
    }

    function test_VectorsSmall() public {
        _vectors("small", AlifMining.Puzzle(2, 16, 80, 4));
    }

    function test_VectorsLarge() public {
        _vectors("large", AlifMining.Puzzle(4, 64, 850, 32));
    }

    /// @dev Flips every bit of a real answer. Whatever still passes must have a different hash, so no answer has two forms.
    function test_ChangedAnswersAreCaught() public {
        deploy(AlifMining.Puzzle(4, 32, 480, 16), 1 << 200);
        string memory j = vm.readFile("test/vectors.json");
        setChallenge(mining, j.readBytes32Array(".real.challenge")[0], j.readUintArray(".real.epoch")[0]);
        address m = j.readAddressArray(".real.miner")[0];
        uint64 n = uint64(j.readUintArray(".real.nonce")[0]);
        uint256 a = j.readUintArray(".real.answer")[0];
        bytes32 h = mining.check(m, n, a);
        uint256 passed;
        for (uint256 b; b < 256; ++b) {
            try mining.check(m, n, a ^ (1 << b)) returns (bytes32 x) {
                assertTrue(x != h);
                assertLt(b, 128);
                ++passed;
            } catch {
                if (b >= 128) {
                    vm.expectRevert(AlifMining.UnusedBitsSet.selector);
                    mining.check(m, n, a ^ (1 << b));
                }
            }
        }
        assertLt(passed, 40);
    }

    /// @dev Compares the packed rule code with a slow, plain version for random answers.
    function testFuzz_RulesMatchPlainVersion(bytes32 c, uint64 n, uint256 a) public {
        deploy(AlifMining.Puzzle(3, 20, 5, 3), 1 << 200);
        setChallenge(mining, c, 1);
        a &= (1 << 60) - 1;
        bool ok = plain(keccak256(abi.encodePacked(c, miner, uint64(1), n)), a, 3, 20, 5, 3);
        try mining.check(miner, n, a) {
            assertTrue(ok);
        } catch {
            assertFalse(ok);
        }
    }

    function testFuzz_RulesMatchPlainVersionPassingWorlds(bytes32 c, uint64 n, uint256 a) public {
        testFuzz_RulesMatchPlainVersion(c, n, a | 1 | (1 << 20) | (1 << 40));
    }

    function plain(bytes32 seed, uint256 a, uint256 w, uint256 p, uint256 m, uint256 k) internal pure returns (bool) {
        uint256 n = w * p;
        bool[] memory v = new bool[](n);
        for (uint256 i; i < n; ++i) v[i] = (a >> i) % 2 == 1;
        for (uint256 i; i < w; ++i) if (!v[i * p]) return false;
        for (uint256 i; i < w; ++i) {
            for (uint256 j = i + 1; j < w; ++j) {
                bool same = true;
                for (uint256 q; q < p; ++q) if (v[i * p + q] != v[j * p + q]) same = false;
                if (same) return false;
            }
        }
        uint256 mixed;
        for (uint256 q = 1; q < p; ++q) {
            for (uint256 i = 1; i < w; ++i) {
                if (v[i * p + q] != v[q]) {
                    ++mixed;
                    break;
                }
            }
        }
        if (mixed < (p - 1) / 4) return false;
        for (uint256 i; i < m; ++i) {
            bytes32 h = keccak256(abi.encodePacked(seed, "C", uint32(i / 8)));
            uint256[] memory x = spots(h, (i % 8) * 4, 3, n);
            uint8 f = uint8(h[(i % 8) * 4 + 3]);
            if (!((v[x[0]] != (f % 2 == 1)) || (v[x[1]] != ((f / 2) % 2 == 1)) || (v[x[2]] != ((f / 4) % 2 == 1)))) return false;
        }
        for (uint256 i; i < k; ++i) {
            bytes32 h = keccak256(abi.encodePacked(seed, "X", uint32(i / 6)));
            uint256[] memory x = spots(h, (i % 6) * 5, 4, n);
            uint256 sum;
            for (uint256 q; q < 4; ++q) if (v[x[q]]) ++sum;
            if (sum % 2 != uint8(h[(i % 6) * 5 + 4]) % 2) return false;
        }
        return true;
    }

    function spots(bytes32 h, uint256 at, uint256 count, uint256 n) internal pure returns (uint256[] memory x) {
        x = new uint256[](count);
        for (uint256 i; i < count; ++i) {
            x[i] = uint8(h[at + i]) % n;
            for (uint256 j; j < i;) {
                if (x[j] == x[i]) {
                    x[i] = (x[i] + 1) % n;
                    j = 0;
                } else {
                    ++j;
                }
            }
        }
    }

    // ------------------------------------------------------------ opening

    function test_NobodyCanStartEarly() public {
        vm.expectRevert(AlifMining.NotOpenYet.selector);
        mining.open();
        vm.expectRevert(AlifMining.NotOpenYet.selector);
        mining.mine(miner, 0, ANSWER);
        assertEq(mining.challenge(), 0);
        vm.warp(start - 1);
        vm.expectRevert(AlifMining.NotOpenYet.selector);
        mining.open();
        openMining();
        assertTrue(mining.challenge() != 0);
        vm.expectRevert(AlifMining.AlreadyOpen.selector);
        mining.open();
    }

    // ------------------------------------------------------------ attacks

    /// @dev The old contract lost 550 ALIF to this. The next puzzle now changes with the block, so it can't be prepared.
    function test_CannotPrepareTheNextPuzzle() public {
        openMining();
        skip(60);
        uint64 n = find(miner);
        uint256 snap = vm.snapshotState();
        vm.setBlockhash(block.number - 1, keccak256("one possible block"));
        mining.mine(miner, n, ANSWER);
        bytes32 a = mining.challenge();
        vm.revertToState(snap);
        vm.setBlockhash(block.number - 1, keccak256("another possible block"));
        mining.mine(miner, n, ANSWER);
        assertTrue(mining.challenge() != a);
    }

    function test_AtMostOneEpochAMinute() public {
        openMining();
        mineOne(miner, 60);
        skip(59);
        uint64 n = find(miner);
        vm.expectRevert(AlifMining.TooSoon.selector);
        mining.mine(miner, n, ANSWER);
        skip(1);
        mining.mine(miner, n, ANSWER);
        vm.expectRevert(AlifMining.TooSoon.selector);
        mining.mine(miner, n, ANSWER);
    }

    function test_CopyingATransactionOnlyHelpsTheMiner() public {
        openMining();
        skip(60);
        uint64 n = find(miner);
        uint256 due = mining.rewardAt(1);
        vm.prank(makeAddr("copycat"));
        mining.mine(miner, n, ANSWER);
        assertEq(token.balanceOf(miner), due);
        assertEq(token.balanceOf(makeAddr("copycat")), 0);
    }

    function test_AnswersAreCheckedInFull() public {
        openMining();
        skip(60);
        vm.expectRevert(AlifMining.BadMiner.selector);
        mining.mine(address(0), 0, ANSWER);
        vm.expectRevert(AlifMining.UnusedBitsSet.selector);
        mining.mine(miner, 0, ANSWER | (1 << 32));
        vm.expectRevert(AlifMining.WorldRuleBroken.selector);
        mining.mine(miner, 0, 0x0001 | (0x0001 << 16)); // the same world twice
        vm.expectRevert(AlifMining.WorldRuleBroken.selector);
        mining.mine(miner, 0, 0x0001 | (0xFFFE << 16)); // first statement false
        vm.expectRevert(AlifMining.WorldRuleBroken.selector);
        mining.mine(miner, 0, 0x0001 | (0x0007 << 16)); // too few differences
        uint64 bad;
        while (uint256(mining.check(miner, bad, ANSWER)) <= mining.currentTarget()) ++bad;
        vm.expectRevert(AlifMining.AboveTarget.selector);
        mining.mine(miner, bad, ANSWER);
    }

    function test_TheCurrentTargetIsTheOneThatCounts() public {
        deploy(easy(), 1 << 252);
        openMining();
        skip(60);
        uint64 n;
        while (uint256(mining.check(miner, n, ANSWER)) <= 1 << 252 || uint256(mining.check(miner, n, ANSWER)) > 1 << 253) ++n;
        vm.expectRevert(AlifMining.AboveTarget.selector);
        mining.mine(miner, n, ANSWER);
        vm.warp(start + 3601); // eased once, so the same answer is good enough now
        mining.mine(miner, n, ANSWER);
    }

    // ------------------------------------------------------------ rewards

    function test_RewardSchedule() public view {
        assertEq(mining.rewardAt(0), 0);
        assertEq(mining.rewardAt(1), uint256(15e18) / 2016);
        assertEq(mining.rewardAt(1008), 7.5e18);
        assertEq(mining.rewardAt(2016), 15e18);
        assertEq(mining.rewardAt(210_000), 15e18);
        assertEq(mining.rewardAt(210_001), 7.5e18);
        assertEq(mining.rewardAt(420_001), 3.75e18);
        assertEq(mining.rewardAt(210_000 * 64 + 1), 0);
        assertEq(mining.rewardAt(type(uint256).max), 0);
    }

    function test_AllRewardsFitTheLimit() public view {
        uint256 sum;
        for (uint256 e = 1; e < 2016; ++e) sum += mining.rewardAt(e);
        sum += (210_000 - 2015) * 15e18;
        for (uint256 h = 1; h < 64; ++h) sum += 210_000 * mining.rewardAt(h * 210_000 + 1);
        assertLe(sum, mining.LIMIT());
        assertGt(sum, 6_284_000e18);
    }

    function test_EndsCleanly() public {
        openMining();
        stdstore.enable_packed_slots().target(address(mining)).sig("epoch()").checked_write(uint256(210_000 * 64 + 1));
        skip(60);
        vm.expectRevert(AlifMining.Finished.selector);
        mining.mine(miner, 0, ANSWER);
    }

    // ------------------------------------------------------------ difficulty

    function testFuzz_TargetMovesOnlyALittle(uint256 wait) public {
        deploy(easy(), 1 << 254);
        openMining();
        wait = bound(wait, 60, 30 days);
        uint256 before = mining.target();
        mineOne(miner, wait);
        uint256 clamped = wait > 3600 ? 3600 : wait;
        assertEq(mining.target(), before / 28_800 * (28_200 + clamped) + (before % 28_800) * (28_200 + clamped) / 28_800);
        if (wait < 600) assertLt(mining.target(), before);
        if (wait > 600) assertGt(mining.target(), before);
    }

    function test_EasingNeverGetsStuckAndIsNotKept() public {
        deploy(easy(), 1 << 200);
        assertEq(mining.currentTarget(), 1 << 200);
        openMining();
        skip(3600);
        assertEq(mining.currentTarget(), 1 << 200);
        skip(1);
        assertEq(mining.currentTarget(), 1 << 201);
        skip(1799);
        assertEq(mining.currentTarget(), 1 << 202);
        skip(1000 days);
        assertEq(mining.currentTarget(), type(uint256).max >> 1);
        mining.mine(miner, find(miner), ANSWER);
        assertLt(mining.target(), 1 << 201);
    }

    function testFuzz_CurrentTargetIsSafe(uint256 t, uint256 wait) public {
        deploy(easy(), bound(t, 1 << 64, type(uint256).max >> 1));
        openMining();
        skip(wait % 1000 days);
        uint256 c = mining.currentTarget();
        assertGe(c, mining.target());
        assertLe(c, type(uint256).max >> 1);
    }

    function test_BoundsHold() public {
        openMining();
        mineOne(miner, 1 hours); // already the easiest
        assertEq(mining.target(), type(uint256).max >> 1);
        stdstore.target(address(mining)).sig("target()").checked_write(uint256(1 << 64));
        skip(100 days);
        mining.mine(miner, find(miner), ANSWER);
        assertGt(mining.target(), 1 << 64);
    }

    function test_BadPuzzleSizesAreRefused() public {
        AlifMining.Puzzle[6] memory bad = [
            AlifMining.Puzzle(1, 32, 0, 0),
            AlifMining.Puzzle(5, 32, 0, 0),
            AlifMining.Puzzle(2, 15, 0, 0),
            AlifMining.Puzzle(2, 65, 0, 0),
            AlifMining.Puzzle(2, 16, 1201, 0),
            AlifMining.Puzzle(2, 16, 0, 65)
        ];
        for (uint256 i; i < 6; ++i) {
            vm.expectRevert(AlifMining.BadPuzzle.selector);
            new AlifMining(0, bad[i], 1 << 200);
        }
        vm.expectRevert(AlifMining.BadPuzzle.selector);
        new AlifMining(0, easy(), (1 << 64) - 1);
        vm.expectRevert(AlifMining.BadPuzzle.selector);
        new AlifMining(0, easy(), 1 << 255);
        vm.expectRevert(AlifMining.BadPuzzle.selector);
        new AlifMining(0, AlifMining.Puzzle(2, 16, 0, 30), 1 << 200);
    }

    function test_WorkGivesMinersEverything() public {
        (, bytes32 c,,, uint256 opens) = mining.work();
        assertEq(c, 0);
        assertEq(opens, start);
        openMining();
        (uint64 e, bytes32 c2, uint256 t, uint256 r, uint256 opens2) = mining.work();
        assertEq(e, 1);
        assertEq(c2, mining.challenge());
        assertEq(t, mining.currentTarget());
        assertEq(r, mining.rewardAt(1));
        assertEq(opens2, start + 60);
    }
}
