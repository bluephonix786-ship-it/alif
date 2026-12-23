// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "./Base.sol";

/// @dev Performs random actions in random order, the way a chaotic public would.
contract Actor is Base {
    uint256 public burned;
    uint256 public opened;
    uint256 public minedCount;
    uint256 public paidCount;

    constructor(AlifToken t, address safe_) {
        token = t;
        (mining, solver, safe) = (t.mining(), t.solverRewards(), safe_);
        opened = block.timestamp;
    }

    function setUp() public override {}

    function mineStep(uint256 wait, uint256 who) external {
        mineOne(address(uint160(bound(who, 1000, 1005))), bound(wait, 60, 1 days));
        ++minedCount;
    }

    function publishStep(uint256 reward) external {
        reward = bound(reward, 1, 525_000e18);
        if (solver.totalPaid() + solver.setAside() + reward <= solver.LIMIT()) publish(reward);
    }

    function pick(uint256 seed) internal view returns (uint256 id, Solver.Status st) {
        uint256 n = solver.problemCount();
        if (n == 0) return (0, Solver.Status.None);
        id = 1 + seed % n;
        (,,, st) = solver.problems(id);
    }

    function proposeStep(uint256 seed, uint256 who) external {
        (uint256 id, Solver.Status st) = pick(seed);
        if (st == Solver.Status.Open) propose(id, address(uint160(bound(who, 1000, 1005))));
    }

    function cancelStep(uint256 seed) external {
        (uint256 id, Solver.Status st) = pick(seed);
        if (st != Solver.Status.Proposed || seed % 4 != 0) return;
        vm.prank(safe);
        solver.cancelPayment(id, "");
    }

    function payStep(uint256 seed, uint256 wait) external {
        (uint256 id, Solver.Status st) = pick(seed);
        if (st != Solver.Status.Proposed) return;
        skip(bound(wait, 30 days, 90 days));
        (, uint96 r,,) = solver.problems(id);
        if (solver.paidInYear(solver.currentYear()) + r > solver.YEARLY_LIMIT()) return;
        solver.pay(id);
        ++paidCount;
    }

    function retireStep(uint256 seed) external {
        (uint256 id, Solver.Status st) = pick(seed);
        if (st != Solver.Status.Open || seed % 5 != 0) return;
        (,, uint64 at,) = solver.problems(id);
        vm.startPrank(safe);
        if (at == 0) solver.announceRetirement(id);
        skip(180 days);
        solver.retire(id);
        vm.stopPrank();
    }

    function burnStep(uint256 who, uint256 amount) external {
        address a = address(uint160(bound(who, 1000, 1005)));
        amount = bound(amount, 0, token.balanceOf(a));
        vm.prank(a);
        token.burn(amount);
        burned += amount;
    }

    function releaseStep(bool f) external {
        (f ? token.founderVault() : token.projectVault()).release(address(token));
    }
}

contract InvariantTest is Base {
    Actor actor;

    function setUp() public override {
        super.setUp();
        openMining();
        actor = new Actor(token, safe);
        targetContract(address(actor));
        bytes4[] memory s = new bytes4[](8);
        (s[0], s[1], s[2], s[3]) = (Actor.mineStep.selector, Actor.publishStep.selector, Actor.proposeStep.selector, Actor.cancelStep.selector);
        (s[4], s[5], s[6], s[7]) = (Actor.payStep.selector, Actor.retireStep.selector, Actor.burnStep.selector, Actor.releaseStep.selector);
        targetSelector(FuzzSelector(address(actor), s));
    }

    function invariant_Everything() public view {
        uint256 created = token.totalCreated();
        assertLe(created, token.MAX_SUPPLY());
        assertEq(created, 4_200_000e18 + token.createdByMining() + token.createdForSolvers());
        assertEq(token.totalSupply(), created - actor.burned());
        assertEq(token.createdByMining(), mining.totalMined());
        assertEq(token.createdForSolvers(), solver.totalPaid());
        assertLe(solver.totalPaid() + solver.setAside(), solver.LIMIT());

        uint256 promised;
        for (uint256 i = 1; i <= solver.problemCount(); ++i) {
            (, uint96 r,, Solver.Status st) = solver.problems(i);
            if (st == Solver.Status.Open || st == Solver.Status.Proposed) promised += r;
        }
        assertEq(promised, solver.setAside());

        uint256 yearly;
        for (uint256 y; y <= solver.currentYear(); ++y) {
            assertLe(solver.paidInYear(y), solver.YEARLY_LIMIT());
            yearly += solver.paidInYear(y);
        }
        assertEq(yearly, solver.totalPaid());
        assertLe((mining.epoch() - 1) * 60, block.timestamp - start);
    }
}
