# ALIF

A test network token for problems that are hard to solve and easy to check. Half of all ALIF is kept for people whose
solutions to published problems are confirmed by independent experts.

**ALIF runs on the BNB test network only. Test ALIF has no money value and is not for sale. The contracts have not been
independently audited.**

[Website](https://alif.avyron.cloud) · [Whitepaper](https://alif.avyron.cloud/whitepaper/) · [Security notes](SECURITY.md)

## Mine

With Docker:
```
docker run -d --name alif-miner --restart unless-stopped -v alif-wallet:/data \
  ghcr.io/bluephonix786-ship-it/alif-miner --pay-to YOUR_ADDRESS
docker logs -f alif-miner
```
Without Docker, on Linux or macOS with Python 3.9 or newer:
```
git clone https://github.com/bluephonix786-ship-it/alif && bash alif/miner/start.sh --pay-to YOUR_ADDRESS
```
The miner makes a small wallet for network fees and prints its address. Send it a little free test BNB from the
[official faucet](https://www.bnbchain.org/en/testnet-faucet). The key to your rewards never needs to be on the mining
computer. Add `--workers 4` to use four processor threads. Mining uses a lot of electricity.

## Contracts

| Contract | What it does | Most ALIF it can create |
|---|---|---|
| `AlifToken` | The token. Creates the other four in the same transaction. No owner, pause, blacklist, fee or upgrade. | 21,000,000 in total |
| `AlifSolverRewards` | Pays people whose solutions are published and confirmed | 10,500,000 (50%) |
| `AlifMining` | Pays miners | 6,300,000 (30%) |
| `AlifVault` (project) | Locked project share, owned by the multisig | 2,100,000 (10%) |
| `AlifVault` (founder) | Locked founder share | 2,100,000 (10%) |

On the BNB test network, chain 97:

| | |
|---|---|
| Token | [`0x54Fa1e66222315623ef104338B4267cc8a6571AB`](https://repo.sourcify.dev/97/0x54Fa1e66222315623ef104338B4267cc8a6571AB) |
| Mining | [`0x9f2bE314412ef01d9Da1bEA0CF6E51C09FbaC3De`](https://repo.sourcify.dev/97/0x9f2bE314412ef01d9Da1bEA0CF6E51C09FbaC3De) |
| Solver rewards | [`0x9EF33B5e567271c9D3CCDcCA2A538C8C06a85Da9`](https://repo.sourcify.dev/97/0x9EF33B5e567271c9D3CCDcCA2A538C8C06a85Da9) |
| Project vault | [`0xb86dD03173555cEe00A45947F7B9f7cE8A86f823`](https://repo.sourcify.dev/97/0xb86dD03173555cEe00A45947F7B9f7cE8A86f823) |
| Founder vault | [`0x8bBa568b6725A6ae3174e26Acf3BF9743bb853f8`](https://repo.sourcify.dev/97/0x8bBa568b6725A6ae3174e26Acf3BF9743bb853f8) |

## Test the contracts

With [Foundry](https://getfoundry.sh) installed:
```
bash get-libs.sh && forge test
```

## Deploy
```
FOUNDER=0xYourAddress bash deploy.sh          # checks everything, changes nothing
FOUNDER=0xYourAddress bash deploy.sh --go     # deploys
bash verify.sh TOKEN_ADDRESS                  # publishes the source, no key needed
```
`FOUNDER` must be a wallet only you control. The script makes a separate wallet for deploying, which has no power afterwards.
Mining opens 24 hours after deployment unless you set `MINING_START`.

## What is where

| Folder | |
|---|---|
| `src`, `test`, `script` | The contracts, their tests and the deploy script |
| `miner` | The miner and its Docker image |
| `website` | The source of alif.avyron.cloud |
| `proofs` | Computer-checked arguments in Lean 4 |

Found a security problem? Use **Report a vulnerability** in this repository's Security tab, not a public issue.
Licence: MIT.
