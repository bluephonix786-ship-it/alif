// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "./Base.sol";

contract SolverTest is Base {
    address alice = makeAddr("alice");

    function test_FullPath() public {
        uint256 id = publish(100_000e18);
        assertEq(solver.setAside(), 100_000e18);
        propose(id, alice);
        skip(30 days - 1);
        vm.expectRevert(Solver.NotReady.selector);
        solver.pay(id);
        skip(1);
        vm.prank(makeAddr("anyone"));
        solver.pay(id);
        assertEq(token.balanceOf(alice), 100_000e18);
        assertEq(solver.setAside(), 0);
        assertEq(solver.totalPaid(), 100_000e18);
        vm.expectRevert(Solver.BadProblem.selector);
        solver.pay(id);
        (address[] memory s, uint16[] memory h) = one(alice);
        vm.prank(safe);
        vm.expectRevert(Solver.BadProblem.selector);
        solver.proposePayment(id, s, h, evidence());
    }

    function testFuzz_OnlyTheSafeDecides(address who) public {
        vm.assume(who != safe);
        uint256 id = publish(1e18);
        (address[] memory s, uint16[] memory h) = one(who);
        Solver.Evidence memory e = evidence();
        vm.startPrank(who);
        vm.expectRevert(Solver.OnlySafe.selector);
        solver.publishProblem("x", 1, "u");
        vm.expectRevert(Solver.OnlySafe.selector);
        solver.proposePayment(id, s, h, e);
        vm.expectRevert(Solver.OnlySafe.selector);
        solver.cancelPayment(id, "");
        vm.expectRevert(Solver.OnlySafe.selector);
        solver.announceRetirement(id);
        vm.expectRevert(Solver.OnlySafe.selector);
        solver.withdrawRetirement(id);
        vm.expectRevert(Solver.OnlySafe.selector);
        solver.retire(id);
        vm.stopPrank();
    }

    function test_ProblemRules() public {
        vm.startPrank(safe);
        vm.expectRevert(Solver.BadProblem.selector);
        solver.publishProblem(0, 1, "u");
        vm.expectRevert(Solver.BadProblem.selector);
        solver.publishProblem("a", 1, "");
        vm.expectRevert(Solver.BadReward.selector);
        solver.publishProblem("a", 0, "u");
        vm.expectRevert(Solver.BadReward.selector);
        solver.publishProblem("a", 525_000e18 + 1, "u");
        solver.publishProblem("a", 525_000e18, "u");
        vm.expectRevert(Solver.BadProblem.selector);
        solver.publishProblem("a", 1, "u");
        vm.stopPrank();
    }

    function test_CannotPromiseMoreThanThePool() public {
        for (uint256 i; i < 20; ++i) publish(525_000e18);
        assertEq(solver.setAside(), solver.LIMIT());
        vm.prank(safe);
        vm.expectRevert(Solver.PoolLimit.selector);
        solver.publishProblem("more", 1, "u");
        propose(1, alice);
        skip(30 days);
        solver.pay(1); // what has been paid still counts
        vm.prank(safe);
        vm.expectRevert(Solver.PoolLimit.selector);
        solver.publishProblem("more", 1, "u");
    }

    /// @dev Someone who steals three signers' keys still can't take more than a tenth of the pool in a year.
    function test_StolenSafeIsLimited() public {
        for (uint256 i; i < 20; ++i) propose(publish(525_000e18), alice);
        assertEq(token.balanceOf(alice), 0);
        skip(30 days);
        solver.pay(1);
        solver.pay(2);
        for (uint256 i = 3; i <= 20; ++i) {
            vm.expectRevert(Solver.YearLimit.selector);
            solver.pay(i);
        }
        assertEq(token.balanceOf(alice), 1_050_000e18);
        skip(365 days); // the rest isn't lost, only delayed
        solver.pay(3);
        assertEq(token.balanceOf(alice), 1_575_000e18);
    }

    function test_CancelOpensTheProblemAgain() public {
        uint256 id = publish(10e18);
        vm.prank(safe);
        vm.expectRevert(Solver.BadProblem.selector);
        solver.cancelPayment(id, "nothing to cancel");
        propose(id, alice);
        vm.prank(safe);
        solver.cancelPayment(id, "the paper was withdrawn");
        skip(31 days);
        vm.expectRevert(Solver.BadProblem.selector);
        solver.pay(id);
        assertEq(solver.payment(id).solvers.length, 0);
        assertEq(solver.setAside(), 10e18);
        propose(id, miner);
        vm.expectRevert(Solver.NotReady.selector);
        solver.pay(id);
        skip(30 days);
        solver.pay(id);
        assertEq(token.balanceOf(miner), 10e18);
        assertEq(token.balanceOf(alice), 0);
    }

    function test_RetiringTakesSixMonthsAndNeverCutsOffAPayment() public {
        uint256 id = publish(10e18);
        vm.startPrank(safe);
        vm.expectRevert(Solver.BadProblem.selector);
        solver.retire(id);
        solver.announceRetirement(id);
        vm.expectRevert(Solver.BadProblem.selector);
        solver.announceRetirement(id);
        skip(180 days - 1);
        vm.expectRevert(Solver.NotReady.selector);
        solver.retire(id);
        vm.stopPrank();
        propose(id, alice);
        skip(1);
        vm.prank(safe);
        vm.expectRevert(Solver.BadProblem.selector);
        solver.retire(id);
        skip(30 days);
        solver.pay(id);
        assertEq(token.balanceOf(alice), 10e18);

        uint256 other = publish(7e18);
        vm.startPrank(safe);
        solver.announceRetirement(other);
        solver.withdrawRetirement(other);
        skip(200 days);
        vm.expectRevert(Solver.BadProblem.selector);
        solver.retire(other);
        solver.announceRetirement(other);
        skip(180 days);
        solver.retire(other);
        vm.expectRevert(Solver.BadProblem.selector);
        solver.withdrawRetirement(other);
        vm.stopPrank();
        assertEq(solver.setAside(), 0);
    }

    function testFuzz_SharesAlwaysAddUp(uint256 reward, uint16 a, uint16 b) public {
        reward = bound(reward, 1e18, 525_000e18);
        a = uint16(bound(a, 1, 9_998));
        b = uint16(bound(b, 1, 9_999 - a));
        address[] memory s = new address[](3);
        uint16[] memory h = new uint16[](3);
        (s[0], s[1], s[2]) = (alice, miner, founder);
        (h[0], h[1], h[2]) = (a, b, 10_000 - a - b);
        uint256 id = publish(reward);
        vm.prank(safe);
        solver.proposePayment(id, s, h, evidence());
        skip(30 days);
        solver.pay(id);
        assertEq(token.balanceOf(alice) + token.balanceOf(miner) + token.balanceOf(founder), reward);
        assertEq(token.balanceOf(alice), reward * a / 10_000);
    }

    function refuse(address[] memory s, uint16[] memory h, Solver.Evidence memory e, bytes4 why) internal {
        vm.prank(safe);
        vm.expectRevert(why);
        solver.proposePayment(1, s, h, e);
    }

    function test_BadSolversAreRefused() public {
        publish(1e18);
        Solver.Evidence memory e = evidence();
        bytes4 why = Solver.BadSolvers.selector;
        refuse(new address[](0), new uint16[](0), e, why);
        refuse(new address[](21), new uint16[](21), e, why);
        (address[] memory s, uint16[] memory h) = one(alice);
        refuse(s, new uint16[](2), e, why);
        h[0] = 9_999;
        refuse(s, h, e, why);
        h[0] = 10_000;
        s[0] = address(0);
        refuse(s, h, e, why);
        s[0] = address(token);
        refuse(s, h, e, why);
        s[0] = address(solver);
        refuse(s, h, e, why);
        s = new address[](2);
        h = new uint16[](2);
        (s[0], s[1], h[0], h[1]) = (alice, alice, 5_000, 5_000);
        refuse(s, h, e, why);
        (s[1], h[0], h[1]) = (miner, 10_000, 0);
        refuse(s, h, e, why);
    }

    function test_NoPaperNoReward() public {
        publish(1e18);
        (address[] memory s, uint16[] memory h) = one(alice);
        bytes4 why = Solver.BadEvidence.selector;
        string[5] memory dois = ["", "10.1/ab", "11.1007/abcdef", "https://doi.org/10.1", "x0.1007/abcd"];
        for (uint256 i; i < 5; ++i) {
            Solver.Evidence memory d = evidence();
            d.doi = dois[i];
            refuse(s, h, d, why);
        }
        Solver.Evidence memory e = evidence();
        e.paperHash = 0;
        refuse(s, h, e, why);
        e = evidence();
        e.confirmations = new Solver.Confirmation[](1);
        e.confirmations[0] = evidence().confirmations[0];
        refuse(s, h, e, why);
        e.confirmations = new Solver.Confirmation[](6);
        refuse(s, h, e, why);
        e = evidence();
        e.confirmations[1].university = "UNIVERSITY  one"; // the same one, typed differently
        refuse(s, h, e, why);
        e = evidence();
        e.confirmations[1].expert = "firstexpert";
        refuse(s, h, e, why);
        e = evidence();
        e.confirmations[1].expert = "  ";
        refuse(s, h, e, why);
        e = evidence();
        e.confirmations[0].url = "http://one.example/letter";
        refuse(s, h, e, why);
        e.confirmations[0].url = "https://";
        refuse(s, h, e, why);
    }
}
