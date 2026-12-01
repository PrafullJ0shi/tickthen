<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.png">
    <img alt="tickthen: arm a price stop once, a reactive contract records when it fires" src="docs/assets/banner-light.png" width="100%">
  </picture>
</p>

<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-A33B20"></a>
  <img alt="Solidity 0.8.29" src="https://img.shields.io/badge/solidity-0.8.29-A33B20">
  <img alt="Reactive Network: Lasna testnet" src="https://img.shields.io/badge/Reactive%20Network-Lasna%20testnet-A33B20">
  <img alt="Foundry tests: 13 passed" src="https://img.shields.io/badge/forge%20test-13%20passed-A33B20">
  <a href="docs/RESULTS.md#on-chain-deploy"><img alt="Testnet: fired once" src="https://img.shields.io/badge/testnet-fired%20once-A33B20"></a>
</p>

# tickthen: an on-chain price stop run by a Reactive Network smart contract

**tickthen** is a price stop that you arm once and leave. A reactive smart contract on
[Reactive Network](https://reactive.network) watches a price feed on Ethereum Sepolia. When a
tick crosses your threshold, it asks a contract back on Ethereum Sepolia to record the fire.
No bot or script has to stay running after it is deployed and funded. Written in Solidity and
tested with Foundry.

**Live demo:** [prafullj0shi.github.io/tickthen](https://prafullj0shi.github.io/tickthen/)

![The tickthen demo page: a stop at $1680 fires at tick 5](docs/assets/demo.png)

The page simulates the same crossing rule the contract uses. It is not the on-chain path; the
on-chain run is recorded below.

## What it does

- You set a threshold in USD and a direction: fire at or below it, or at or above it.
- `TickFeed` on the origin chain emits a `Tick` event for each price.
- `TickThen`, deployed on Reactive Network, subscribes to those events and, on the first tick
  that crosses, requests a cross-chain callback.
- `StopDesk` on the destination chain records the price, the threshold and the direction. The
  stop fires once and never again.

## Why it matters

A stop-loss or alert that lives in a script works only while that script is running. A
reactive contract stays subscribed after deployment, so the condition is checked by the
network. tickthen is a small, auditable version of that idea: one feed, one threshold, one
fire, recorded on a contract you control.

## Status

Version 0.1.1. What is true today ([full results](docs/RESULTS.md)):

- `forge test` reports **13 passed, 0 failed**, including a mock of the full
  event → `react` → callback → `StopDesk.fired` path.
- `node --test tests/rule.test.js` reports **5 passed, 0 failed**. The sample series (1800 down
  to 1640, stop at 1680, fire at or below) fires at tick 5 and not again.
- The contracts were deployed on 1 December 2026 between 1:18 and 1:20 PM IST to Ethereum
  Sepolia and Reactive Lasna. A below-stop at $1680.00 fired once when the feed posted
  $1650.00. Addresses and every transaction hash are in
  [docs/data/deployment.json](docs/data/deployment.json).

| Contract | Chain | Address |
|---|---|---|
| TickFeed | Ethereum Sepolia | `0x580ff5D04cbFFC42f1C0476bADb5FeAbfcaBd89d` |
| TickThen | Reactive Lasna | `0x883ef5cCcF5AC5ffdC12943f34C33c5046b5C620` |
| StopDesk | Ethereum Sepolia | `0xFDf07b847a8d2d774C9F08daD45f2B442A6438a3` |

## Quick start (Windows)

You need [Node.js 18+](https://nodejs.org) and [Git](https://git-scm.com). In PowerShell:

```powershell
git clone --recursive https://github.com/PrafullJ0shi/tickthen
cd tickthen
npm start
```

Open http://localhost:8000. You can also open `docs/index.html` directly in a browser. The same
commands work on macOS and Linux.

## Usage

On the demo page:

1. Set a threshold and whether the stop fires at or below it, or at or above it.
2. Enter one USD price per line, or keep the sample list.
3. Choose **Run the stop**. The top line names the tick and price that fired, or says the stop
   has not fired.

To deploy your own copy on testnets, follow [scripts/deploy.md](scripts/deploy.md). Testnet ETH
and lREACT are free; do not use a mainnet wallet.

## How it works

```mermaid
flowchart LR
  A["TickFeed<br/>Ethereum Sepolia<br/>emits Tick(price)"] -->|event| B["TickThen<br/>Reactive Lasna<br/>react(): crossed?"]
  B -->|"callback, once"| C["StopDesk<br/>Ethereum Sepolia<br/>fired(price)"]
```

`TickThen` subscribes to `Tick` from one `TickFeed` address. When a tick crosses the threshold
it calls `SYSTEM.requestCallbackV_1_0` targeting `StopDesk.fired`, then marks itself fired.
`StopDesk` accepts the call only from the callback proxy and only for the authorized reactive
contract. Prices are USD with 8 decimals, stored as integers. Details:
[docs/METHOD.md](docs/METHOD.md).

## Tests

You need [Foundry](https://book.getfoundry.sh/getting-started/installation). On Windows, install
it with the foundryup steps on that page, then from the repository:

```powershell
forge test
node --test tests/rule.test.js
```

Results on 1 December 2026: `forge test` 13 passed, 0 failed; `node --test` 5 passed, 0 failed.
If `lib/` is empty after a clone, run `forge install`.

## Project structure

```text
src/TickFeed.sol, TickThen.sol, StopDesk.sol   the three contracts
test/                                          Foundry suite and mocks
tests/rule.test.js                             tests for the page's crossing rule
docs/index.html, app.js, style.css, rule.js    the demo page
docs/data/deployment.json                      testnet addresses and transaction hashes
docs/*.md                                      method, results, roadmap
scripts/serve.js                               local static server
scripts/deploy.md                              testnet deploy steps
```

## Documentation

[Method](docs/METHOD.md) · [Results](docs/RESULTS.md) · [Roadmap](docs/ROADMAP.md) ·
[Changelog](CHANGELOG.md) · [Design notes](DESIGN.md) · [Deploy](scripts/deploy.md)

## Roadmap

- Watch a Uniswap v3 pool `Swap` event as the origin, instead of a manual feed.
- Let the owner re-arm a stop after it fires, or cancel one that has not.
- An optional minimum hold time, so a single noisy tick cannot fire the stop.

Full list: [docs/ROADMAP.md](docs/ROADMAP.md).

## Limits

- It records that a threshold was crossed. It does not trade and does not move funds.
- The demo feed lets anyone post a tick. It is not an oracle, so the on-chain run proves the
  reactive path, not a real market price.
- Tested on testnets only, with one deployment and one fire. It has not been audited.

## Credits

Reactive contracts use [reactive-lib-omni](https://github.com/Reactive-Network/reactive-lib-omni).
Fonts: Gabarito and Atkinson Hyperlegible (SIL Open Font License). This project was built with
AI-assisted coding. Every figure in this README comes from a test or a transaction recorded in
this repository and can be re-run or checked on an explorer.

## Licence

MIT. See [LICENSE](LICENSE).
