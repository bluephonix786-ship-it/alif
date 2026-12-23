#!/usr/bin/env python3
"""ALIF miner for the BNB test network. Test ALIF has no money value.

This computer keeps a small wallet that only pays network fees. Rewards can go to any address you choose, so the key to
your rewards never needs to be here."""
import argparse, json, multiprocessing as mp, os, pathlib, queue, random, signal, sys, time, urllib.request

import puzzle

HOME = pathlib.Path(os.environ.get("ALIF_HOME", pathlib.Path.home() / ".alif"))
CONTRACT = "0x9f2bE314412ef01d9Da1bEA0CF6E51C09FbaC3De"  # ALIF mining on the BNB test network
NODES = ["https://data-seed-prebsc-1-s1.bnbchain.org:8545", "https://data-seed-prebsc-2-s1.bnbchain.org:8545",
         "https://bsc-testnet-rpc.publicnode.com"]
SEL = {k: puzzle.keccak256(k.encode())[:4].hex() for k in ("work()", "worlds()", "props()", "clauses()", "parities()",
                                                            "open()", "mine(address,uint64,uint256)")}


def say(*a):
    print(time.strftime("%H:%M:%S"), *a, flush=True)


class Refused(Exception):
    """The network answered, and the answer was no."""


class Chain:
    def __init__(self, nodes, contract):
        self.nodes, self.contract = list(nodes), contract

    def ask(self, method, *params):
        body = json.dumps(dict(jsonrpc="2.0", id=1, method=method, params=params)).encode()
        problem = None
        for _ in range(2 * len(self.nodes)):
            try:
                req = urllib.request.Request(self.nodes[0], body, {"Content-Type": "application/json", "User-Agent": "alif-miner"})
                with urllib.request.urlopen(req, timeout=15) as r:
                    out = json.load(r)
                if "result" in out:
                    return out["result"]
                problem = out.get("error")
                if "revert" in str(problem).lower() or "nonce" in str(problem).lower() or "funds" in str(problem).lower():
                    raise Refused(problem)
            except (OSError, ValueError) as e:
                problem = e
            self.nodes.append(self.nodes.pop(0))
            time.sleep(1)
        raise ConnectionError(f"no node answered: {problem}")

    def read(self, name):
        out = self.ask("eth_call", {"to": self.contract, "data": "0x" + SEL[name]}, "latest")[2:]
        if not out:
            raise SystemExit("There is no ALIF mining contract at that address on this network.")
        return [int(out[i:i + 64], 16) for i in range(0, len(out), 64)]

    def send(self, account, data):
        tx = {"from": account.address, "to": self.contract, "data": data}
        gas = int(self.ask("eth_estimateGas", tx), 16)  # also catches answers that are already too late, at no cost
        signed = account.sign_transaction(dict(
            to=self.contract, data=data, value=0, gas=gas * 5 // 4, gasPrice=int(self.ask("eth_gasPrice"), 16),
            nonce=int(self.ask("eth_getTransactionCount", account.address, "pending"), 16), chainId=int(self.ask("eth_chainId"), 16)))
        h = self.ask("eth_sendRawTransaction", "0x" + bytes(signed.raw_transaction).hex())
        for _ in range(60):
            r = self.ask("eth_getTransactionReceipt", h)
            if r:
                return int(r["status"], 16) == 1, h, int(r["gasUsed"], 16)
            time.sleep(1)
        return False, h, 0


def worker(size, miner, job, round_no, found, tried):
    signal.signal(signal.SIGINT, signal.SIG_IGN)
    signal.signal(signal.SIGTERM, signal.SIG_DFL)
    os.nice(10)
    while True:
        r = round_no.value
        with job.get_lock():
            challenge, target, epoch = bytes(job[:32]), int.from_bytes(bytes(job[32:64]), "big"), int.from_bytes(bytes(job[64:72]), "big")
        if not epoch:
            time.sleep(0.5)
            continue
        nonce = random.SystemRandom().randrange(2**64)
        n = 0
        for a, h in puzzle.answers(puzzle.make_seed(challenge, miner, epoch, nonce), *size, 2000):
            n += 1
            if h <= target:
                found.put((r, epoch, nonce, a))
            if round_no.value != r:
                break
        with tried.get_lock():
            tried.value += n


def load_wallet():
    from eth_account import Account
    path = HOME / "fee-wallet.json"
    if not path.exists():
        HOME.mkdir(mode=0o700, parents=True, exist_ok=True)
        fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
        with os.fdopen(fd, "w") as f:
            json.dump({"note": "Pays test network fees only. Do not send real money here.", "key": "0x" + os.urandom(32).hex()}, f)
    return Account.from_key(json.loads(path.read_text())["key"])


def main():
    signal.signal(signal.SIGTERM, signal.default_int_handler)  # so docker stop and systemctl stop end it cleanly
    p = argparse.ArgumentParser(description="Mine ALIF on the BNB test network.")
    p.add_argument("--contract", default=os.environ.get("ALIF_MINING", CONTRACT), help="address of the mining contract")
    p.add_argument("--pay-to", default=os.environ.get("ALIF_PAY_TO"), help="address that receives the ALIF (default: this computer's fee wallet)")
    p.add_argument("--workers", type=int, default=int(os.environ.get("ALIF_WORKERS") or max(1, (os.cpu_count() or 2) - 1)))
    p.add_argument("--node", action="append", help="network address to use instead of the public ones")
    p.add_argument("--show-wallet", action="store_true", help="print the fee wallet address and stop")
    p.add_argument("--epochs", type=int, default=0, help="stop after this many rewards")
    o = p.parse_args()
    account = load_wallet()
    if o.show_wallet:
        return print(account.address)
    pay_to = o.pay_to or account.address
    raw = bytes.fromhex(pay_to.removeprefix("0x"))
    if len(raw) != 20 or not any(raw):
        p.error("--pay-to must be a full address")
    chain = Chain(o.node or NODES, o.contract)
    if int(chain.ask("eth_chainId"), 16) not in (97, 31337):
        sys.exit("This miner works on the BNB test network only.")
    size = [chain.read(k)[0] for k in ("worlds()", "props()", "clauses()", "parities()")]
    say(f"Fees paid by {account.address}. Rewards go to {pay_to}. Using {o.workers} processor threads.")
    while int(chain.ask("eth_getBalance", account.address, "latest"), 16) == 0:
        say("This wallet needs a little free test BNB: https://www.bnbchain.org/en/testnet-faucet")
        say(f"Paste this address there: {account.address}   Checking again in 30 seconds.")
        time.sleep(30)

    job, round_no, found, tried = mp.Array("B", 72), mp.Value("L", 0), mp.Queue(), mp.Value("Q", 0)
    team = [mp.Process(target=worker, args=(size, raw, job, round_no, found, tried), daemon=True) for _ in range(o.workers)]
    for w in team:
        w.start()
    current, rewards, answer, shown, count = None, 0, None, 0, 0
    try:
        while True:
            try:
                epoch, challenge, target, reward, opens = chain.read("work()")
                now = int(chain.ask("eth_getBlockByNumber", "latest", False)["timestamp"], 16)
                if not challenge:
                    if now >= opens:
                        say("Opening mining for everyone.")
                        chain.send(account, "0x" + SEL["open()"])
                    else:
                        say(f"Mining opens in {(opens - now) // 60 + 1} minutes.")
                        time.sleep(min(600 if opens - now > 900 else 60, max(1, opens - now)))
                    continue
                with job.get_lock():
                    job[:] = challenge.to_bytes(32, "big") + target.to_bytes(32, "big") + epoch.to_bytes(8, "big")
                if (epoch, challenge) != current:
                    if current and answer:
                        say(f"Epoch {current[0]} went to someone else.")
                    shown = shown or time.time()
                    current, answer = (epoch, challenge), None
                    round_no.value += 1
                    say(f"Epoch {epoch}: reward {reward / 1e18:.4f} ALIF, about {2**256 // (target + 1):,} answers needed on average.")
                try:
                    while answer is None:
                        r, e, nonce, a = found.get(timeout=2)
                        if r == round_no.value and e == epoch:
                            answer = (nonce, a)
                except queue.Empty:
                    pass
                if answer and now >= opens:
                    data = "0x" + SEL["mine(address,uint64,uint256)"] + raw.rjust(32, b"\0").hex() + "%064x%064x" % answer
                    try:
                        ok, h, gas = chain.send(account, data)
                        if ok:
                            rewards += 1
                            say(f"Epoch {epoch} is yours: {reward / 1e18:.4f} ALIF. Fee {gas:,} gas. {h}")
                        else:
                            say(f"Epoch {epoch}: someone else was first.")
                    except Refused as x:
                        if "funds" in str(x).lower():
                            say(f"The fee wallet is empty. Add free test BNB to {account.address}")
                            time.sleep(30)
                            continue
                        say(f"Epoch {epoch}: not accepted ({str(x)[:90]}).")
                    answer = None
                    if o.epochs and rewards >= o.epochs:
                        return
                elif answer:
                    time.sleep(min(2, opens - now))
                if shown and time.time() - shown > 60:
                    say(f"{(tried.value - count) / (time.time() - shown):,.0f} answers a second.")
                    shown, count = time.time(), tried.value
            except ConnectionError as x:
                say(x)
                time.sleep(10)
    except KeyboardInterrupt:
        say("Stopped.")
    finally:
        for w in team:
            w.terminate()


if __name__ == "__main__":
    main()
