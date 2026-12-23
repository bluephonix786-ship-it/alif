// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {stdStorage, StdStorage} from "forge-std/StdStorage.sol";
import {AlifToken} from "../src/AlifToken.sol";
import {AlifMining} from "../src/AlifMining.sol";
import {AlifSolverRewards as Solver} from "../src/AlifSolverRewards.sol";
import {AlifVault} from "../src/AlifVault.sol";

contract FakeSafe {}

contract Base is Test {
    AlifToken token;
    AlifMining mining;
    Solver solver;
    address safe;
    address founder = makeAddr("founder");
    address miner = makeAddr("miner");
    uint64 start;

    // No clauses and no parities: only the worlds rule and the target, so answers can be made inside a test.
    function easy() internal pure returns (AlifMining.Puzzle memory) {
        return AlifMining.Puzzle(2, 16, 0, 0);
    }

    function deploy(AlifMining.Puzzle memory p, uint256 target) internal {
        safe = address(new FakeSafe());
        start = uint64(block.timestamp + 1 days);
        token = new AlifToken(safe, founder, start, p, target);
        mining = token.mining();
        solver = token.solverRewards();
    }

    function setUp() public virtual {
        vm.warp(1_800_000_000);
        vm.roll(1000);
        deploy(easy(), type(uint256).max >> 1);
    }

    function openMining() internal {
        vm.warp(start);
        mining.open();
    }

    uint256 constant ANSWER = 0x0001 | (0xFFFF << 16); // world 1: only the first statement; world 2: all of them

    function find(address who) internal view returns (uint64 nonce) {
        uint256 t = mining.currentTarget();
        while (uint256(mining.check(who, nonce, ANSWER)) > t) ++nonce;
    }

    function mineOne(address who, uint256 wait) internal {
        skip(wait);
        vm.roll(block.number + 1);
        mining.mine(who, find(who), ANSWER);
    }

    // ------------------------------------------------------------ solver helpers

    function evidence() internal pure returns (Solver.Evidence memory e) {
        e.doi = "10.1007/s00222-026-00001-1";
        e.paperHash = keccak256("paper");
        e.confirmations = new Solver.Confirmation[](2);
        e.confirmations[0] = Solver.Confirmation("First Expert", "University One", "https://one.example/letter");
        e.confirmations[1] = Solver.Confirmation("Second Expert", "University Two", "https://two.example/letter");
    }

    function one(address a) internal pure returns (address[] memory s, uint16[] memory h) {
        s = new address[](1);
        h = new uint16[](1);
        (s[0], h[0]) = (a, 10_000);
    }

    function publish(uint256 reward) internal returns (uint256) {
        bytes32 statement = keccak256(abi.encode(solver.problemCount()));
        vm.prank(safe);
        return solver.publishProblem(statement, reward, "https://alif.example/p");
    }

    function propose(uint256 id, address to) internal {
        (address[] memory s, uint16[] memory h) = one(to);
        vm.prank(safe);
        solver.proposePayment(id, s, h, evidence());
    }
}
