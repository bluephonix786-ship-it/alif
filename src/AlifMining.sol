// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Math} from "@openzeppelin/contracts/utils/math/Math.sol";
import {IAlifToken} from "./IAlifToken.sol";

/// @title AlifMining
/// @notice Pays ALIF for solving logic puzzles, about one every ten minutes. Nobody controls this contract.
///
///         A puzzle has 3-SAT clauses, 4-way parity rules and a "worlds" rule. An answer is a set of true/false values that
///         satisfies all of them and whose hash is at or below the target. Checking an answer is cheap; finding one is not.
///
///         Protections:
///         * Each puzzle contains the miner's address. A copied answer pays the original miner, so copying is pointless.
///         * The next puzzle depends on a block hash from when the last one was solved. Nobody can work ahead, before launch
///           or later.
///         * At least one minute must pass between epochs, and rewards start low and grow over the first 2,016 epochs, so
///           nobody can take a large share while the difficulty is still settling.
///         * The difficulty changes a little after every epoch, and eases if nobody succeeds for over an hour, so mining
///           can't get stuck when miners leave.
contract AlifMining {
    struct Puzzle {
        uint8 worlds; // 2 to 4
        uint8 props; // 16 to 64 for each world
        uint16 clauses;
        uint16 parities;
    }

    uint256 public constant LIMIT = 6_300_000e18;
    uint256 public constant FULL_REWARD = 15e18;
    uint256 public constant HALVING = 210_000; // epochs, about four years
    uint256 public constant SLOW_START = 2_016; // epochs, about two weeks

    uint256 public constant EPOCH_TIME = 600;
    uint256 public constant MIN_GAP = 60;
    uint256 public constant EASE_AFTER = 3_600;
    uint256 public constant EASE_STEP = 1_800;
    uint256 public constant SMOOTHING = 48; // epochs
    uint256 public constant MAX_TARGET = type(uint256).max >> 1;
    uint256 public constant MIN_TARGET = 1 << 64;

    IAlifToken public immutable token;
    uint64 public immutable miningStart;
    uint8 public immutable worlds;
    uint8 public immutable props;
    uint16 public immutable clauses;
    uint16 public immutable parities;

    /// @notice The epoch being solved now. The first is 1.
    uint64 public epoch = 1;
    /// @notice When the last epoch was solved, or when mining opened.
    uint64 public lastSolved;
    /// @notice The puzzle's starting value. Zero until mining opens.
    bytes32 public challenge;
    /// @notice The difficulty before any easing. A lower number is harder.
    uint256 public target;
    uint256 public totalMined;

    error BadPuzzle();
    error NotOpenYet();
    error AlreadyOpen();
    error TooSoon();
    error Finished();
    error BadMiner();
    error UnusedBitsSet();
    error WorldRuleBroken();
    error ClauseBroken(uint256 index);
    error ParityBroken(uint256 index);
    error AboveTarget();

    event Opened(bytes32 challenge);
    event Mined(uint64 indexed epoch, address indexed miner, uint64 nonce, uint256 answer, uint256 reward, uint256 nextTarget);

    constructor(uint64 miningStart_, Puzzle memory p, uint256 firstTarget) {
        uint256 n = uint256(p.worlds) * p.props;
        if (p.worlds < 2 || p.worlds > 4 || p.props < 16 || p.props > 64 || p.clauses > 1_200 || p.parities > 64) revert BadPuzzle();
        if (firstTarget < MIN_TARGET || firstTarget > MAX_TARGET || uint256(p.parities) + p.worlds >= n) revert BadPuzzle();
        token = IAlifToken(msg.sender);
        miningStart = miningStart_;
        (worlds, props, clauses, parities) = (p.worlds, p.props, p.clauses, p.parities);
        target = firstTarget;
    }

    // ---------------------------------------------------------------- mining

    /// @notice Opens mining. Anyone can call it once the start time has passed.
    function open() external {
        if (challenge != 0) revert AlreadyOpen();
        if (block.timestamp < miningStart) revert NotOpenYet();
        lastSolved = uint64(block.timestamp);
        challenge = keccak256(abi.encode(block.chainid, address(this), blockhash(block.number - 1)));
        emit Opened(challenge);
    }

    /// @notice Hands in an answer. The reward always goes to `miner`, whoever sends the transaction, so a miner's key can stay
    ///         offline and someone else can pay the network fee.
    function mine(address miner, uint64 nonce, uint256 answer) external returns (uint256 reward) {
        if (challenge == 0) revert NotOpenYet();
        if (miner == address(0)) revert BadMiner();
        uint256 waited = block.timestamp - lastSolved;
        if (waited < MIN_GAP) revert TooSoon();

        uint64 solved = epoch;
        reward = rewardAt(solved);
        if (reward == 0) revert Finished();
        bytes32 h = check(miner, nonce, answer);
        if (uint256(h) > currentTarget()) revert AboveTarget();

        if (waited > EASE_AFTER) waited = EASE_AFTER;
        // Moves 1/48th of the way for each epoch: harder if this one was quick, easier if it was slow.
        uint256 next = Math.mulDiv(target, (SMOOTHING - 1) * EPOCH_TIME + waited, SMOOTHING * EPOCH_TIME);
        next = Math.min(Math.max(next, MIN_TARGET), MAX_TARGET);

        target = next;
        epoch = solved + 1;
        lastSolved = uint64(block.timestamp);
        totalMined += reward;
        challenge = keccak256(abi.encode(h, blockhash(block.number - 1)));

        token.mint(miner, reward);
        emit Mined(solved, miner, nonce, answer, reward, next);
    }

    // ---------------------------------------------------------------- reading

    /// @notice The reward for an epoch: 15 ALIF, halved every 210,000 epochs and smaller during the slow start.
    function rewardAt(uint256 e) public pure returns (uint256) {
        if (e == 0) return 0;
        uint256 halvings = (e - 1) / HALVING;
        if (halvings >= 64) return 0;
        uint256 full = FULL_REWARD >> halvings;
        return e < SLOW_START ? (full * e) / SLOW_START : full;
    }

    /// @notice The target an answer must meet now. It doubles after an hour without a solution, then every half hour.
    function currentTarget() public view returns (uint256) {
        uint256 waited = block.timestamp - lastSolved;
        if (challenge == 0 || waited <= EASE_AFTER) return target;
        uint256 doublings = (waited - EASE_AFTER) / EASE_STEP + 1;
        return doublings >= 256 || target > MAX_TARGET >> doublings ? MAX_TARGET : target << doublings;
    }

    /// @notice Everything a miner needs, in one call.
    function work() external view returns (uint64 epoch_, bytes32 challenge_, uint256 target_, uint256 reward, uint256 opensAt) {
        return (epoch, challenge, currentTarget(), rewardAt(epoch), challenge == 0 ? miningStart : lastSolved + MIN_GAP);
    }

    /// @notice Checks an answer against every rule except the target, and returns its hash. Fails if a rule is broken.
    function check(address miner, uint64 nonce, uint256 answer) public view returns (bytes32) {
        uint256 w = worlds;
        uint256 p = props;
        uint256 n = w * p;
        if (n < 256 && answer >> n != 0) revert UnusedBitsSet();
        _checkWorlds(answer, w, p);
        bytes32 seed = keccak256(abi.encodePacked(challenge, miner, epoch, nonce));
        _checkClauses(seed, answer, n);
        _checkParities(seed, answer, n);
        return keccak256(abi.encodePacked(seed, answer));
    }

    // ---------------------------------------------------------------- the rules

    /// @dev The first statement is true in every world, no two worlds are the same, and at least a quarter of the other
    ///      statements are true in one world and false in another.
    function _checkWorlds(uint256 answer, uint256 w, uint256 p) private pure {
        unchecked {
            uint256 mask = (1 << p) - 1;
            uint256 all = mask;
            uint256 any;
            for (uint256 i; i < w; ++i) {
                uint256 a = (answer >> (i * p)) & mask;
                for (uint256 j; j < i; ++j) if ((answer >> (j * p)) & mask == a) revert WorldRuleBroken();
                all &= a;
                any |= a;
            }
            if (all & 1 == 0) revert WorldRuleBroken();
            uint256 mixed = any & ~all;
            uint256 count;
            for (; mixed != 0; mixed &= mixed - 1) ++count;
            if (count < (p - 1) / 4) revert WorldRuleBroken();
        }
    }

    /// @dev Eight clauses from each hash, four bytes each: three positions and three signs. n is at least 32.
    function _checkClauses(bytes32 seed, uint256 answer, uint256 n) private view {
        unchecked {
            uint256 m = clauses;
            uint256 h;
            for (uint256 i; i < m; ++i) {
                if (i & 7 == 0) h = uint256(keccak256(abi.encodePacked(seed, bytes1("C"), uint32(i >> 3))));
                uint256 a = (h >> 248) % n;
                uint256 b = ((h >> 240) & 0xff) % n;
                if (b == a) b = (b + 1) % n;
                uint256 c = ((h >> 232) & 0xff) % n;
                while (c == a || c == b) c = (c + 1) % n;
                uint256 f = h >> 224;
                h <<= 32;
                if ((((answer >> a) ^ f) | ((answer >> b) ^ (f >> 1)) | ((answer >> c) ^ (f >> 2))) & 1 == 0) revert ClauseBroken(i);
            }
        }
    }

    /// @dev Six parity rules from each hash, five bytes each: four positions and the parity they must have.
    function _checkParities(bytes32 seed, uint256 answer, uint256 n) private view {
        unchecked {
            uint256 k = parities;
            uint256 h;
            for (uint256 i; i < k; ++i) {
                if (i % 6 == 0) h = uint256(keccak256(abi.encodePacked(seed, bytes1("X"), uint32(i / 6))));
                uint256 a = (h >> 248) % n;
                uint256 b = ((h >> 240) & 0xff) % n;
                if (b == a) b = (b + 1) % n;
                uint256 c = ((h >> 232) & 0xff) % n;
                while (c == a || c == b) c = (c + 1) % n;
                uint256 d = ((h >> 224) & 0xff) % n;
                while (d == a || d == b || d == c) d = (d + 1) % n;
                if (((answer >> a) ^ (answer >> b) ^ (answer >> c) ^ (answer >> d) ^ (h >> 216)) & 1 != 0) revert ParityBroken(i);
                h <<= 40;
            }
        }
    }
}
