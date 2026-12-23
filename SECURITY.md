# Security notes

**These contracts have not been audited by an independent firm. They must not hold real value until they have been.**

## Faults in the earlier contracts, and what replaced them

| Earlier fault | Now |
|---|---|
| The next puzzle could be worked out in advance. In a test, 20 epochs prepared in secret took 550 ALIF back to back. | The next puzzle depends on a block hash that doesn't exist until the last one is solved. The first depends on the block in which mining opens. |
| Rewards for solved problems could never be paid, because the checker's address was empty and permanent. | A working payment path with public evidence, 30 days of review and spending limits. |
| Burned ALIF could be created again. | Limits count every ALIF ever created. |
| Difficulty changed only every 100 epochs. Strong miners could rush the start, and mining could stall if they left. | It changes every epoch, eases after an hour without a solution, and allows at most one epoch a minute. |
| Full rewards from the first epoch. | Rewards grow from almost nothing to 15 ALIF over the first 2,016 epochs, about two weeks. |
| One puzzle often had more than 8,000 answers, so mining was mostly cheap hashing. | Tighter puzzles. In our samples about one in four can be solved, typically with several hundred answers. Hashing is still part of the work. |
| Handing in an answer took two transactions. | One, for about 312,000 gas. |
| The deployer had to connect the parts afterwards. | Everything is created and connected in one transaction. |
| Vaults released about 12% in one go on day 90. | Nothing jumps: about 3,281 ALIF a day for each vault from day 90 to day 730. |

## Limits on solver rewards

One problem: at most 525,000 ALIF. One year: at most 1,050,000 ALIF. Review before payment: 30 days. Notice before a problem
is withdrawn: 180 days. Evidence: a DOI, the paper's hash, and two to five confirmations from different experts at different
universities. These numbers can't be changed after deployment.

## What the contracts can't do

* **They can't tell whether a proof is right or a university's statement is genuine.** The multisig's signers must check.
* **If three signers' keys are stolen,** the thief can take the project vault (whatever is unlocked at once, the rest as it unlocks), and propose solver payments
  of up to 1,050,000 ALIF a year after a public 30 days. No one can overrule the multisig. Five separate people must hold the
  five keys.
* **The yearly limit counts fixed years from deployment.** Two years' worth could be paid around the turn of a year.
* **The multisig can keep cancelling a payment.** Solvers must trust it to act fairly; each cancellation is public.
* **They can't set or protect the price of ALIF.** They only control how quickly new ALIF appears.
* **A miner with most of the computing power wins most epochs.** Difficulty keeps the pace steady, not the shares equal.
* **Nothing can be changed.** A fault found later means deploying again.

## How they were checked

* 45 tests, including 2,000 random cases for each fuzz test and 20,000 random actions in mixed order.
* All lines and branches of the four contract files are run by the tests.
* 38 mistakes were planted one at a time. The tests first caught 35; tests were added and now catch all 38.
* The Python miner and the contract agree on 54 generated puzzles, and the contract agrees with a slow, plain rewrite of its
  rules on 4,000 random cases.
* Slither reported 12 points. Each was reviewed and none is a fault.
* The deploy script, the arguments used for source publishing and three mined epochs were rehearsed on local chains.
  Publishing on BscScan itself has not been tried.
* Difficulty was simulated from 20,000 to 50 million answers a second. The pace settled at 10 minutes, and mining was never
  more than about 5,200 ALIF ahead of schedule.
