<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.png">
    <img alt="tickthen: arm a price stop once, a reactive contract records when it fires" src="docs/assets/banner-light.png" width="100%">
  </picture>
</p>

<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-A33B20"></a>
  <img alt="Foundry tests: 13 passed" src="https://img.shields.io/badge/forge%20test-13%20passed-A33B20">
  <img alt="Rule tests: 5 passed" src="https://img.shields.io/badge/node%20--test-5%20passed-A33B20">
  <a href="docs/RESULTS.md"><img alt="Stop fires once" src="https://img.shields.io/badge/stop-fires%20once-A33B20"></a>
</p>

**tickthen** is a leave-running price stop. You arm a threshold once. When a tick
crosses it, a reactive contract on Reactive Network asks a contract on another
chain to record the fire. You do not keep a bot running after it is deployed
and funded.

**Try the rule on a page:** [prafullj0shi.github.io/tickthen](https://prafullj0shi.github.io/tickthen/)

The page is a simulator of the same comparison the contract uses. It is not the
on-chain path.

## Why

A stop that lives in a script only works while the script is running. A reactive
contract stays subscribed after you deploy it. tickthen is a small, auditable
version of that idea: one feed, one threshold, one fire, recorded on a desk
you control.

## Status

Version 0.1.0. What is true today ([full results](docs/RESULTS.md)):

- `forge test` reports 13 passed, 0 failed, including a full mock of the
  event → `react` → callback → `StopDesk.fired` path.
- `node --test tests/rule.test.js` reports 5 passed, 0 failed. The sample
  series (1800 down to 1640, stop at 1680, fire at or below) fires at tick 5
  and not again.
- The contracts were broadcast on 1 December 2026, 1:18–1:20 PM IST
  (Asia/Calcutta) to Lasna and Ethereum Sepolia. A below-stop at $1680.00
  fired once when the feed posted $1650.00. The origin `Tick`, the Lasna
  `react`, and the destination callback transaction hashes are in
  [docs/data/deployment.json](docs/data/deployment.json) and
  [docs/RESULTS.md](docs/RESULTS.md).

This project does not trade and does not move funds. It records that a
threshold was crossed. The demo feed lets anyone post a tick; it is not an
oracle.

## Use the demo page

Open the [live page](https://prafullj0shi.github.io/tickthen/), or run it locally.

Windows (PowerShell or Command Prompt), with [Node.js 18+](https://nodejs.org) installed:

```powershell
git clone --recursive https://github.com/PrafullJ0shi/tickthen
cd tickthen
npm start
```

Then open http://localhost:8000. On macOS and Linux the same commands work.
`npm start` runs a small static server from `scripts/serve.js`. You can also
open `docs/index.html` directly in a browser.

1. Set a threshold and whether the stop fires at or below it, or at or above it.
2. Enter one USD price per line, or keep the sample list.
3. Choose **Run the stop**. The fire line at the top names the tick and the
   price, or says the stop has not fired.

## Run the contract tests

You need [Foundry](https://book.getfoundry.sh/getting-started/installation). On
Windows, use the foundryup instructions from that page, then in Git Bash or
PowerShell from the repo:

```powershell
forge test
node --test tests/rule.test.js
```

If `lib/` is empty after a clone, run `forge install`.

## How it works

`TickFeed` emits a `Tick` event. `TickThen`, deployed on Reactive Network,
subscribes to that event and, when a tick crosses the threshold, calls
`SYSTEM.requestCallbackV_1_0` targeting `StopDesk.fired` on the destination
chain. The stop fires once. Prices are USD with 8 decimals, as integers.
Details: [docs/METHOD.md](docs/METHOD.md).

## Project layout

```text
src/TickFeed.sol, TickThen.sol, StopDesk.sol   the three contracts
test/                                          Foundry suite and mocks
docs/index.html, app.js, style.css, rule.js    the demo page
docs/*.md                                      method, results, roadmap
scripts/serve.js                               local static server
scripts/deploy.md                              testnet deploy steps
```

## Documentation

[Method](docs/METHOD.md) · [Results](docs/RESULTS.md) · [Roadmap](docs/ROADMAP.md) ·
[Changelog](CHANGELOG.md) · [Design notes](DESIGN.md) · [Deploy](scripts/deploy.md)

## Credits

Fonts: Gabarito and Atkinson Hyperlegible (SIL Open Font License). Reactive
contracts use [reactive-lib-omni](https://github.com/Reactive-Network/reactive-lib-omni).
This project was built with AI-assisted coding. Every figure in the README comes
from a test in this repository and can be re-run.

## Licence

MIT. See [LICENSE](LICENSE).
