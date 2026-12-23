"""Makes test/vectors.json with the Python puzzle code, so the Solidity tests can prove both agree."""
import json, random, sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent.parent / "miner"))
import puzzle as P
random.seed(2026)
out = {}
for name, size, count in (("small", (2, 16, 80, 4), 24), ("real", (4, 32, 480, 16), 24), ("large", (4, 64, 850, 32), 6)):
    c, m, e, n, a, h = [], [], [], [], [], []
    while len(a) < count:
        ch, mi, ep, no = random.randbytes(32), random.randbytes(20), random.randrange(1, 2**40), random.randrange(2**64)
        got = next(P.answers(P.make_seed(ch, mi, ep, no), *size, 50), None)
        if got:
            c.append("0x" + ch.hex()); m.append("0x" + mi.hex()); e.append(ep); n.append(str(no)); a.append(str(got[0])); h.append("0x%064x" % got[1])
    out[name] = dict(challenge=c, miner=m, epoch=e, nonce=n, answer=a, hash=h)
pathlib.Path(__file__).with_name("vectors.json").write_text(json.dumps(out, indent=1))
