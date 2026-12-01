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

Broadcast on 1 December 2026, 1:18–1:20 PM IST (Asia/Calcutta), using Ethereum
Sepolia as the origin and destination (official Reactive testnet list; chain
id 11155111, callback proxy `0xAa14d9Cd0f788Ca23d11805986C1d8bd035D23b4`) and
Lasna in the middle. Base Sepolia was not used, because that wallet had no
Base Sepolia ETH. Full addresses and hashes: `docs/data/deployment.json`.

- Wallet: `0xB6631fB91Ab55373ccf731727D85513f78ef1786`
- TickFeed (Ethereum Sepolia): `0x580ff5D04cbFFC42f1C0476bADb5FeAbfcaBd89d`
- TickThen (Lasna): `0x883ef5cCcF5AC5ffdC12943f34C33c5046b5C620`, below-stop at $1680.00
- StopDesk (Ethereum Sepolia): `0xFDf07b847a8d2d774C9F08daD45f2B442A6438a3`
- Faucet request (0.028 Sepolia ETH to `0x9b9BB25f1A81078C544C829c5EB7822d747Cf434`, received 2.94 lREACT): `0xae1c932899a2eeb800420aa7c965a1c5375bf61353d37b62a09cb433341ab878`
- Tick at $1800.00 (no fire): `0x9b3f2d319ef757de67bde28199eeec34f648438186f249bb3ea79c3674d3086e`
- Tick at $1650.00 (crosses): `0x6e5c266e406567bf20606eaf2a2d13fe715f60d07c05808db5a0c6dc8f93abf1`
- Lasna `react` / `Crossed` / callback request: `0x26a1499debb225405941e9958eab896f6954e3304939a36bbae31e23687b6de9`
- Destination callback, `StopDesk` `fireCount` 1, `lastPrice` $1650.00, at 1:20:12 PM IST: `0x9e2dc360c46c885a24c5616d8b3b1d723e371dcb85219c89fd38786c663775e5`

Explorers: https://sepolia.etherscan.io/ and https://lasna.reactscan.net/
