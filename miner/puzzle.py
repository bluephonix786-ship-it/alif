"""The ALIF mining puzzle. Must match AlifMining.sol exactly; test/vectors.json proves that it does."""
from Crypto.Hash import keccak
from pysat.solvers import Solver


def keccak256(b):
    return keccak.new(digest_bits=256, data=b).digest()


def make_seed(challenge, miner, epoch, nonce):
    return keccak256(challenge + miner + epoch.to_bytes(8, "big") + nonce.to_bytes(8, "big"))


def _positions(raw, n):
    out = []
    for b in raw:
        v = b % n
        while v in out:
            v = (v + 1) % n
        out.append(v)
    return out


def rules(seed, worlds, props, clauses, parities):
    """The puzzle as clauses for a SAT solver. Statement v is variable v+1."""
    n = worlds * props
    cnf = [[w * props + 1] for w in range(worlds)]
    for i in range(clauses):
        if i % 8 == 0:
            h = keccak256(seed + b"C" + (i // 8).to_bytes(4, "big"))
        o = i % 8 * 4
        cnf.append([-(v + 1) if h[o + 3] >> k & 1 else v + 1 for k, v in enumerate(_positions(h[o:o + 3], n))])
    for i in range(parities):
        if i % 6 == 0:
            h = keccak256(seed + b"X" + (i // 6).to_bytes(4, "big"))
        o = i % 6 * 5
        xs = _positions(h[o:o + 4], n)
        for bits in range(16):
            if bin(bits).count("1") & 1 != h[o + 4] & 1:
                cnf.append([-(x + 1) if bits >> k & 1 else x + 1 for k, x in enumerate(xs)])
    return cnf


def worlds_ok(a, worlds, props):
    mask = (1 << props) - 1
    ws = [a >> i * props & mask for i in range(worlds)]
    every, some = mask, 0
    for w in ws:
        every &= w
        some |= w
    return len(set(ws)) == worlds and every & 1 == 1 and bin(some & ~every).count("1") >= (props - 1) // 4


def answers(seed, worlds, props, clauses, parities, limit):
    """Yields (answer, hash) for each valid answer to this puzzle, up to `limit`."""
    with Solver("cadical153", bootstrap_with=rules(seed, worlds, props, clauses, parities)) as s:
        if not s.solve():
            return
    with Solver("glucose4", bootstrap_with=rules(seed, worlds, props, clauses, parities)) as s:
        for i, model in enumerate(s.enum_models()):
            if i >= limit:
                return
            a = sum(1 << v - 1 for v in model if v > 0)
            if worlds_ok(a, worlds, props):
                yield a, int.from_bytes(keccak256(seed + a.to_bytes(32, "big")), "big")
