// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {IAlifToken} from "./IAlifToken.sol";

/// @title AlifSolverRewards
/// @notice No paper, no reward. Holds the rules for the half of ALIF kept for people who solve published problems.
///
///         1. The Safe publishes a problem and its reward. The reward is set aside and can't be lowered.
///         2. When a solution is published in a journal and confirmed by experts at different universities, the Safe
///            proposes the payment. The paper and every confirmation are recorded here for anyone to check.
///         3. Everyone has 30 days to look. The Safe can cancel if something is wrong.
///         4. After that, anyone can trigger the payment. It can only go to the solvers who were named.
///
///         The contract can't tell whether a proof is correct or a statement is genuine. The Safe's signers must check
///         that. If they fail or their keys are stolen, the public 30 days, the limit for each problem and the yearly limit
///         keep the damage small and visible.
contract AlifSolverRewards {
    struct Problem {
        bytes32 statementHash;
        uint96 reward;
        uint64 retireAt; // 0 unless the Safe has announced that it will retire this problem
        Status status;
    }

    enum Status {
        None,
        Open,
        Proposed,
        Paid,
        Retired
    }

    struct Confirmation {
        string expert;
        string university;
        string url;
    }

    struct Evidence {
        string doi; // of the published paper, such as 10.1007/...
        bytes32 paperHash; // SHA-256 of the paper's file
        Confirmation[] confirmations;
    }

    struct Payment {
        uint64 payableFrom;
        address[] solvers;
        uint16[] shares; // out of 10,000
    }

    uint256 public constant LIMIT = 10_500_000e18;
    uint256 public constant MAX_REWARD = 525_000e18; // 5% of the pool for one problem
    uint256 public constant YEARLY_LIMIT = 1_050_000e18; // 10% of the pool in one year
    uint256 public constant REVIEW_TIME = 30 days;
    uint256 public constant RETIRE_NOTICE = 180 days;
    uint256 public constant MIN_CONFIRMATIONS = 2;
    uint256 public constant MAX_CONFIRMATIONS = 5;
    uint256 public constant MAX_SOLVERS = 20;
    uint256 private constant WHOLE = 10_000;

    IAlifToken public immutable token;
    address public immutable safe;
    uint256 public immutable start;

    uint256 public problemCount;
    /// @notice Rewards promised but not paid yet.
    uint256 public setAside;
    uint256 public totalPaid;
    mapping(uint256 id => Problem) public problems;
    mapping(bytes32 statementHash => uint256 id) public problemFor;
    mapping(uint256 year => uint256) public paidInYear;
    mapping(uint256 id => Payment) private _payments;

    error OnlySafe();
    error BadProblem();
    error BadReward();
    error BadSolvers();
    error BadEvidence();
    error NotReady();
    error PoolLimit();
    error YearLimit();

    event ProblemPublished(uint256 indexed id, bytes32 indexed statementHash, uint256 reward, string uri);
    event RetirementAnnounced(uint256 indexed id, uint256 retireAt);
    event RetirementWithdrawn(uint256 indexed id);
    event ProblemRetired(uint256 indexed id);
    event PaymentProposed(uint256 indexed id, address[] solvers, uint16[] shares, Evidence evidence, uint256 payableFrom);
    event PaymentCancelled(uint256 indexed id, string reason);
    event SolverPaid(uint256 indexed id, address indexed solver, uint256 amount);

    modifier onlySafe() {
        if (msg.sender != safe) revert OnlySafe();
        _;
    }

    constructor(address safe_) {
        token = IAlifToken(msg.sender);
        safe = safe_;
        start = block.timestamp;
    }

    // ---------------------------------------------------------------- problems

    /// @param statementHash  keccak256 of the exact statement to be proved. Each statement can be published once.
    /// @param uri            Where the full statement can be read.
    function publishProblem(bytes32 statementHash, uint256 reward, string calldata uri) external onlySafe returns (uint256 id) {
        if (statementHash == 0 || problemFor[statementHash] != 0 || bytes(uri).length == 0) revert BadProblem();
        if (reward == 0 || reward > MAX_REWARD) revert BadReward();
        if (totalPaid + setAside + reward > LIMIT) revert PoolLimit();
        id = ++problemCount;
        setAside += reward;
        problemFor[statementHash] = id;
        problems[id] = Problem(statementHash, uint96(reward), 0, Status.Open);
        emit ProblemPublished(id, statementHash, reward, uri);
    }

    /// @notice Announces that a problem will be withdrawn. Solvers keep 180 days in which they can still be paid.
    function announceRetirement(uint256 id) external onlySafe {
        Problem storage p = problems[id];
        if (p.status != Status.Open || p.retireAt != 0) revert BadProblem();
        p.retireAt = uint64(block.timestamp + RETIRE_NOTICE);
        emit RetirementAnnounced(id, p.retireAt);
    }

    function withdrawRetirement(uint256 id) external onlySafe {
        Problem storage p = problems[id];
        if (p.retireAt == 0 || p.status == Status.Paid || p.status == Status.Retired) revert BadProblem();
        p.retireAt = 0;
        emit RetirementWithdrawn(id);
    }

    /// @notice Completes a retirement after the notice. Not possible while a payment is under review.
    function retire(uint256 id) external onlySafe {
        Problem storage p = problems[id];
        if (p.status != Status.Open || p.retireAt == 0) revert BadProblem();
        if (block.timestamp < p.retireAt) revert NotReady();
        p.status = Status.Retired;
        setAside -= p.reward;
        emit ProblemRetired(id);
    }

    // ---------------------------------------------------------------- payments

    function proposePayment(uint256 id, address[] calldata solvers, uint16[] calldata shares, Evidence calldata evidence) external onlySafe {
        Problem storage p = problems[id];
        if (p.status != Status.Open) revert BadProblem();
        _checkSolvers(solvers, shares);
        _checkEvidence(evidence);
        p.status = Status.Proposed;
        uint64 payableFrom = uint64(block.timestamp + REVIEW_TIME);
        _payments[id] = Payment(payableFrom, solvers, shares);
        emit PaymentProposed(id, solvers, shares, evidence, payableFrom);
    }

    /// @notice Stops a payment before it is made. The problem opens again.
    function cancelPayment(uint256 id, string calldata reason) external onlySafe {
        Problem storage p = problems[id];
        if (p.status != Status.Proposed) revert BadProblem();
        p.status = Status.Open;
        delete _payments[id];
        emit PaymentCancelled(id, reason);
    }

    /// @notice Pays the named solvers after the 30 days. Anyone can call this, so nobody can hold a payment back except by
    ///         cancelling it in public.
    function pay(uint256 id) external {
        Problem storage p = problems[id];
        if (p.status != Status.Proposed) revert BadProblem();
        Payment memory m = _payments[id];
        if (block.timestamp < m.payableFrom) revert NotReady();
        uint256 reward = p.reward;
        uint256 year = currentYear();
        if (paidInYear[year] + reward > YEARLY_LIMIT) revert YearLimit();

        p.status = Status.Paid;
        paidInYear[year] += reward;
        setAside -= reward;
        totalPaid += reward;
        delete _payments[id];

        uint256 left = reward;
        uint256 last = m.solvers.length - 1;
        for (uint256 i; i <= last; ++i) {
            uint256 amount = i == last ? left : (reward * m.shares[i]) / WHOLE;
            left -= amount;
            token.mint(m.solvers[i], amount);
            emit SolverPaid(id, m.solvers[i], amount);
        }
    }

    // ---------------------------------------------------------------- reading

    function currentYear() public view returns (uint256) {
        return (block.timestamp - start) / 365 days;
    }

    function payment(uint256 id) external view returns (Payment memory) {
        return _payments[id];
    }

    // ---------------------------------------------------------------- checks

    function _checkSolvers(address[] calldata solvers, uint16[] calldata shares) private view {
        uint256 n = solvers.length;
        if (n == 0 || n > MAX_SOLVERS || shares.length != n) revert BadSolvers();
        uint256 sum;
        for (uint256 i; i < n; ++i) {
            if (solvers[i] == address(0) || solvers[i] == address(token) || solvers[i] == address(this) || shares[i] == 0) revert BadSolvers();
            for (uint256 j; j < i; ++j) if (solvers[j] == solvers[i]) revert BadSolvers();
            sum += shares[i];
        }
        if (sum != WHOLE) revert BadSolvers();
    }

    /// @dev Catches missing or repeated evidence. It can't tell whether the evidence is true.
    function _checkEvidence(Evidence calldata e) private pure {
        bytes calldata doi = bytes(e.doi);
        if (doi.length < 8 || doi[0] != "1" || doi[1] != "0" || doi[2] != "." || e.paperHash == 0) revert BadEvidence();
        uint256 n = e.confirmations.length;
        if (n < MIN_CONFIRMATIONS || n > MAX_CONFIRMATIONS) revert BadEvidence();
        bytes32[] memory names = new bytes32[](n);
        bytes32[] memory unis = new bytes32[](n);
        for (uint256 i; i < n; ++i) {
            Confirmation calldata c = e.confirmations[i];
            bytes calldata url = bytes(c.url);
            if (url.length < 12 || bytes8(url[:8]) != "https://") revert BadEvidence();
            (names[i], unis[i]) = (_plain(c.expert), _plain(c.university));
            for (uint256 j; j < i; ++j) if (names[j] == names[i] || unis[j] == unis[i]) revert BadEvidence();
        }
    }

    /// @dev Hash of a name with capitals and spaces ignored, so "Oxford" and "oxford " count as the same.
    function _plain(string calldata s) private pure returns (bytes32) {
        bytes memory b = bytes(s);
        uint256 k;
        for (uint256 i; i < b.length; ++i) {
            bytes1 ch = b[i];
            if (ch == " ") continue;
            b[k++] = ch >= "A" && ch <= "Z" ? bytes1(uint8(ch) + 32) : ch;
        }
        if (k < 3) revert BadEvidence();
        assembly ("memory-safe") {
            mstore(b, k)
        }
        return keccak256(b);
    }
}
