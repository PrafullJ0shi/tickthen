# Method

tickthen is three contracts and one crossing rule.

## The rule

Prices are USD with 8 decimals, stored as unsigned integers. A below-stop fires
when `price <= threshold`. An above-stop fires when `price >= threshold`. The
stop fires once: after the first crossing, later ticks are ignored.

The JavaScript in `docs/rule.js` implements that same comparison, so the demo
page and the contracts can be checked against each other. The Foundry suite in
`test/TickThen.t.sol` runs the contracts against a mock system contract etched
at `0x888…888` and a mock callback proxy that injects the reactive address into
the first argument of the payload, which is what Reactive Network does on a
destination chain.

## The on-chain path

1. `TickFeed.post` on the origin chain emits `Tick(poster, price, at)`.
2. `TickThen` is deployed on Reactive Network (Lasna testnet or mainnet). Its
   constructor subscribes to that event and stores the threshold, the
   direction, and the origin feed as immutables.
3. After `StopDesk` is deployed with the reactive contract as its authorized
   sender, the owner calls `setRecipient` once.
4. When the system contract calls `react` with a matching log, TickThen decodes
   the price, checks the rule, sets `fired`, and calls
   `SYSTEM.requestCallbackV_1_0` targeting `StopDesk.fired`.
5. The destination-chain callback proxy delivers that call. `StopDesk` records
   the fire.

The feed is a demo source: anyone may post a tick. It is not an oracle.

## What this is not

It is not a trading bot and it does not move funds. It records that a threshold
was crossed. A later version could watch a Uniswap pool instead of TickFeed.
