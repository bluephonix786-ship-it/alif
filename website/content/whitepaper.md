## Summary

ALIF is a fixed-supply token for a planned proof-checking service: customers would burn ALIF to have a mathematical or software proof checked. The maximum supply is 21,000,000 ALIF.

**Draft for legal review. ALIF is running on BNB Smart Chain testnet only.** Testnet ALIF has no monetary value and is not for sale. The contracts have not been independently audited, and the proof-checking service has not been built.

Nothing here is an offer to sell a token, a promise of profit or a promise of an exchange listing.

## Who it is for

The intended customers are teams that need evidence that something is correct, not just an opinion.

- **AI developers** who want machine-written code or mathematics checked
- **Software teams** whose errors are expensive, such as those handling payments or smart contracts
- **Researchers** who want a public record that a proof was checked

The planned service would check proofs written in Lean 4, a language that lets a computer verify each step. Demand is unproven: no customer has paid for this service yet.

## How it works

ALIF has three parts. New contracts went live on the test network on December 24, 2026. Mining and burning work there. Solver rewards can now be paid, but no problem has been opened for one yet.

### Mining

Miners search for a solution to a logic puzzle that is hard to solve and quick to check. The contract checks every solution itself.

1. The contract publishes a puzzle that could not be known before the last one was solved.
2. A miner finds an answer whose hash also meets the current target, and sends it in one transaction.
3. The contract checks it and creates the reward for that miner.

A copied answer is useless to anyone else, because each puzzle contains the miner’s address. The difficulty changes a little after every epoch, aiming for one every 10 minutes, and eases if nobody succeeds for an hour. At least one minute must pass between epochs.

Rewards start close to zero and grow to 15 ALIF over the first 2,016 epochs, about two weeks. This stops anyone from taking a large share while the difficulty is still settling. Finding an answer combines logic solving with hashing, so faster hashing helps too.

Mining secures the issue of new tokens. It does not check customers’ proofs.

### Theorem bounties

Bounties pay ALIF for solving a published problem. The contract can pay them, but no problem has been opened yet and no university experts have been appointed.

### Who decides that a problem is solved

ALIF does not judge proofs itself. Research universities have the specialists, and often the supercomputers, that a hard result needs, and journals put new results through peer review. ALIF relies on their published judgement.

Once a reward is open, a solver will send us the published paper and the university confirmations. An AI model on ALIF’s own computer will help check that the file is complete and prepare it for the signers. It cannot decide that a proof is correct or approve a payment.

### When a problem reward can be paid

A solver is paid only when every condition below is met. A claim, a preprint or a computer check alone does not qualify, although a computer-checked proof is welcome as extra evidence.

1. **Published paper.** The complete proof appears in a recognised peer-reviewed journal in that field.
2. **University confirmation.** At least two qualified experts, from two different research universities of the standing of Cambridge or Oxford, confirm in signed statements on their universities’ own websites that the proof is correct. They cannot be authors of the paper or have ties to the solver or ALIF.
3. **Exact match.** The paper settles the problem exactly as ALIF published it.
4. **Public approval.** Three of the five multisig signers propose the payment. The paper and the expert statements are recorded on the chain, and everyone has 30 days to object before it can be paid.

If the paper is withdrawn or a serious error is found in those 30 days, the signers cancel the payment.

The contract itself enforces the 30 days and requires a paper reference and at least two confirmations from different experts at different universities. It cannot judge whether they are genuine, so the signers must check. It also limits each problem to 525,000 ALIF and each year to 1,050,000 ALIF, so that a mistake or a stolen key cannot empty the pool. A published reward cannot be lowered, and a problem can be withdrawn only after 180 days’ notice.

Cambridge and Oxford are named only as examples of the standard. Neither university has agreed to review work for ALIF or endorses it.

### Planned science bounties

The first bounty catalogue would cover relativity, the solar system and the sky. A computer can check each proof, however long it took to find.

| Theme | Example theorem to prove | Expected difficulty |
| --- | --- | --- |
| Special relativity | Time dilation and length contraction follow from the Lorentz transformation | Moderate |
| Special relativity | Energy, momentum and mass satisfy E² = (pc)² + (mc²)² | Moderate |
| General relativity | The Schwarzschild solution satisfies Einstein’s equations in empty space | Very hard |
| General relativity | The leading correction to Mercury’s orbit, with an explicit error bound | Very hard |
| Solar system | Kepler’s three laws follow from an inverse-square force | Hard |
| Solar system | The five Lagrange points exist in the restricted three-body problem | Hard |
| Constellations | The angle between two stars follows from their sky coordinates | Moderate |

A proof shows that a result follows from its stated assumptions. It does not show that nature obeys those assumptions, which only observation can test.

Some of these results may already be formalised. Each one will be checked against public libraries such as [Physlib](https://reservoir.lean-lang.org/@HEPLean/PhysLean) before a reward is offered.

These problems are for bounties, not mining. Mining needs endless new puzzles with adjustable difficulty, while a theorem needs to be proved only once.

### Burning

Anyone can call `burnForVerification` with a task ID and an amount. The ALIF is destroyed permanently, and the contract records the request. Once the service exists, this is how a customer would submit a job.

## Supply

Half of all ALIF is reserved for people whose solutions to published problems meet every reward condition above. Mining creates another 30%. No one can raise the maximum, and burned ALIF can never be created again.

| Allocation | ALIF | Share | Release |
| --- | --: | --: | --- |
| Mining | 6,300,000 | 30% | 15 per epoch after a slow start, halving every 210,000 epochs (about 4 years at target speed) |
| Theorem bounties | 10,500,000 | 50% | At most 1,050,000 a year. Each reward needs a peer-reviewed paper and university experts’ confirmation |
| Project vault | 2,100,000 | 10% | Nothing for 90 days, then evenly until day 730 |
| Founder vault | 2,100,000 | 10% | Nothing for 90 days, then evenly until day 730 |
| **Maximum** | **21,000,000** | **100%** |  |

The contracts have no transfer tax, pause switch, blacklist, administrator minting or way to be changed.

## Team share and founder pay

The founder’s income is planned to come mainly from customer fees, plus a disclosed 10% of the maximum supply. There is no fee income yet. The contracts enforce the split between the two vaults and their release dates. The sales limits below are proposed terms for the mainnet launch: commitments by the team, not rules in the contracts.

### The two vaults

| Holder | ALIF | Share of maximum | Use |
| --- | --: | --: | --- |
| Founder | 2,100,000 | 10% | Personal holding |
| Project | 2,100,000 | 10% | Audits, trading liquidity, grants and running costs |

Nothing unlocks for the first 90 days. From then until day 730, each vault unlocks about 3,281 ALIF a day, with no large release at any point.

### How the founder earns

1. **Customer fees.** Customers pay the operating company in ordinary money for proof checking, support and private use. This income does not depend on the ALIF price.
2. **Salary.** The company pays the founder a published salary once fees or grants can cover it.
3. **Founder tokens.** These are released on the schedule above and sold only within the limits below.
4. **Mining.** The founder may mine on the same terms as everyone else, from a published wallet.

### Limits on team sales

- No founder or project tokens are sold in the first 90 days after launch.
- Combined sales in any 30 days stay below 50,000 ALIF or 5% of the previous 30 days’ trading volume, whichever is lower.
- Mined ALIF held by the team counts towards the same limit.
- Planned sales are announced at least 7 days ahead, and completed sales are published.
- The team does not trade with itself, pay for fake volume or use automated trading to steer the price.

Providing ALIF for a public trading pool is reported separately and is not counted as a sale.

## Control and security

A multisig wallet owns the project vault and approves solver rewards within the limits above. Three of its five signers must agree to any action. It cannot change the maximum supply, take anyone’s tokens or freeze them. The founder vault belongs to the founder’s own wallet.

**On testnet, the founder holds all five signers.** This tests the process but does not divide control. Mainnet requires five separate people or hardware devices.

| Check | Result |
| --- | --- |
| Contract tests | 45 of 45 passed on December 24, 2026 |
| Planted mistakes | 38 added to the code one at a time. The tests catch all 38 |
| Automated scan (Slither) | 12 points raised and reviewed. None is a fault |
| Independent audit | Not done |
| Customer checking service | Not built |

The first test contracts, launched in December 2026, could never pay solvers and let a miner prepare puzzles in advance. The current ones replace them. Test ALIF mined on the old contracts does not carry over. The [contracts and their tests](https://alif.avyron.cloud/mine/alif-contracts.zip) and the [miner](https://alif.avyron.cloud/mine/alif-miner.zip) are free to download and read, and the whole project is on [GitHub](https://github.com/bluephonix786-ship-it/alif). The published source of all five contracts matches the code on the chain exactly.

## Published wallets and contracts

These are the team’s testnet addresses on BNB Smart Chain testnet (chain ID 97). Mainnet addresses will be published before launch.

| Purpose | Address |
| --- | --- |
| ALIF token | [0x54Fa1e66222315623ef104338B4267cc8a6571AB](https://testnet.bscscan.com/address/0x54Fa1e66222315623ef104338B4267cc8a6571AB) |
| Mining | [0x9f2bE314412ef01d9Da1bEA0CF6E51C09FbaC3De](https://testnet.bscscan.com/address/0x9f2bE314412ef01d9Da1bEA0CF6E51C09FbaC3De) |
| Solver rewards | [0x9EF33B5e567271c9D3CCDcCA2A538C8C06a85Da9](https://testnet.bscscan.com/address/0x9EF33B5e567271c9D3CCDcCA2A538C8C06a85Da9) |
| Project vault | [0xb86dD03173555cEe00A45947F7B9f7cE8A86f823](https://testnet.bscscan.com/address/0xb86dD03173555cEe00A45947F7B9f7cE8A86f823) |
| Founder vault | [0x8bBa568b6725A6ae3174e26Acf3BF9743bb853f8](https://testnet.bscscan.com/address/0x8bBa568b6725A6ae3174e26Acf3BF9743bb853f8) |
| Multisig | [0x1B5e7c22DfB20e599E6C0eFA4d9edeEC40265c92](https://testnet.bscscan.com/address/0x1B5e7c22DfB20e599E6C0eFA4d9edeEC40265c92) |
| Founder wallet, also paid by the team’s miner | [0x3CF0e8d2763a7f1cA85DD24FF8B31a244abdB31B](https://testnet.bscscan.com/address/0x3CF0e8d2763a7f1cA85DD24FF8B31a244abdB31B) |
| Team deployer | [0xeb1a8df580a129487C0075a6F497b003cf55cC20](https://testnet.bscscan.com/address/0xeb1a8df580a129487C0075a6F497b003cf55cC20) |

## Roadmap

Each step starts only when the one before it is finished. No dates are set.

1. **Legal review:** written advice on what may be issued, sold and advertised, and where.
2. **Customer test:** 10 conversations with possible customers, and at least one paid trial.
3. **Open code (done December 24, 2026):** public source code, a miner guide, a Docker image and verified contracts.
4. **Solution review:** university experts appointed and the review process tested.
5. **Public testnet:** outside miners running for several weeks without a major fault.
6. **Independent audit:** every serious finding fixed and the report published.
7. **Mainnet:** audited contracts, separate signers and locked trading liquidity.
8. **Exchange applications:** made by the founder, using real usage and trading data.

## Risks and how we manage them

ALIF is an early project with a serious aim: to reward work that experts have confirmed. We want people to join knowing exactly where it stands.

- **Early stage.** ALIF runs on a test network and has no paying customers yet. The project could fail. Our next commercial goal is one paid trial.
- **Time to review.** Journals and universities set their own pace. A review can take years, and some solutions will not be accepted or rewarded.
- **Software.** The contracts pass our tests, but they have not been independently audited and could contain serious errors. An audit comes before mainnet. The customer checking service is still to be built.
- **Ownership.** The team controls both vaults, 20% of the maximum, and runs the only known miner, so its share could rise above 20%. We publish our wallets and set limits on team sales.
- **Control.** Today the founder holds all five keys and runs the main server. Mainnet requires five separate holders.
- **Law.** Rules differ by country and may restrict issuing, selling or promoting ALIF. We have no legal opinion yet, so legal review is the first step on our roadmap.
- **Value.** Test ALIF has no monetary value, and there may never be a market for ALIF. If it is ever sold, a buyer could lose everything they paid.
