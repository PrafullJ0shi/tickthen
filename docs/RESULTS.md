# Results

Measured on 1 December 2026. Re-run with `forge test` and `node --test tests/rule.test.js`.

## Contract tests

`forge test` (Foundry, solc 0.8.29): **13 passed, 0 failed.**

The suite checks, against a mock system contract and a mock callback proxy:

- A below-stop does not fire above the threshold, and fires at or below it, once.
- An above-stop does not fire below the threshold, and fires at or above it, once.
- A matching tick with no recipient set does not mark the stop fired and does not request a callback.
- A log from the wrong feed is ignored.
- Only the system contract may call `react`.
- A direct call to `StopDesk.fired` reverts.
- A callback whose injected sender is not the authorized reactive contract reverts.
- After a crossing, the desk records the price, the threshold and the direction.
- `setRecipient` is once-only and owner-only.
- `TickFeed.post(0)` reverts; a non-zero post is counted.

## Rule tests

`node --test tests/rule.test.js`: **5 passed, 0 failed.**

These check the 8-decimal conversion, the one-shot below and above rules, a series that never crosses, and rejected input. The sample series in `docs/data/sample-ticks.csv` (seven made-up prices from 1800 down to 1640, stop at 1680, fire when at or below) fires at tick 5, price 1680, and not again at 1650 or 1640.

## On-chain deploy

A testnet-only address was created for a Lasna / Base Sepolia deploy. At the time of this writing the address had 0 lREACT and 0 Sepolia ETH, so the contracts have not been broadcast. The steps, including free faucets, are in `scripts/deploy.md`.
