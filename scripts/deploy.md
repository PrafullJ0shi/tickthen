# Deploy tickthen on Lasna and Base Sepolia

This is the on-chain path for the Reactive Omni Buildathon (Set It and Forget
It). You need testnet ETH on Base Sepolia and lREACT on Lasna. Both are free
from faucets. Do not use a mainnet key.

Constants:

- Lasna RPC: `https://lasna-rpc.rnk.dev/` (chain id 5318007)
- Base Sepolia RPC: `https://sepolia.base.org` (chain id 84532)
- System contract: `0x8888888888888888888888888888888888888888`
- Base Sepolia callback proxy: `0x476F44b11F5C942c58f4c8E3d0300E5710743585`
- Reactive faucet (send Base Sepolia ETH, get lREACT):
  `0x2afaFD298b23b62760711756088F75B7409f5967` (1 ETH → 100 lREACT; send at
  most 5 ETH). A small amount such as 0.01 ETH is enough.

## Funds

1. Create or reuse a testnet-only key. This repo's first pass used
   `0xB6631fB91Ab55373ccf731727D85513f78ef1786`.
2. Get Base Sepolia ETH from a public faucet (the official Base faucet or
   another free Sepolia faucet). A browser is usually required.
3. Send a little of that ETH to the faucet contract above, with
   `request(address)` and your Lasna address as the argument, or a plain
   transfer if you follow the current faucet docs:
   https://dev.reactive.network/reactive-mainnet
4. Wait until `cast balance <addr> --rpc-url https://lasna-rpc.rnk.dev/` is
   non-zero.

## Broadcast

Use Foundry. Replace `$PK`, `$BASE_RPC` and `$LASNA_RPC`. Fund the contracts
at deploy so they can pay for reactive transactions (REACT) and callbacks
(ETH).

```bash
# 1. Feed on Base Sepolia
FEED=$(forge create --broadcast --rpc-url $BASE_RPC --private-key $PK src/TickFeed.sol:TickFeed --json | python -c "import sys,json; print(json.load(sys.stdin)['deployedTo'])")
echo FEED=$FEED

# 2. TickThen on Lasna (below-stop at $1680.00, dest chain = Base Sepolia)
#    constructor(originChainId, feed, threshold, fireWhenAbove, destChainId)
STOP=$(forge create --broadcast --rpc-url $LASNA_RPC --private-key $PK --value 0.05ether src/TickThen.sol:TickThen --constructor-args 84532 $FEED 168000000000 false 84532 --json | python -c "import sys,json; print(json.load(sys.stdin)['deployedTo'])")
echo STOP=$STOP

# 3. StopDesk on Base Sepolia
DESK=$(forge create --broadcast --rpc-url $BASE_RPC --private-key $PK --value 0.005ether src/StopDesk.sol:StopDesk --constructor-args 0x476F44b11F5C942c58f4c8E3d0300E5710743585 $STOP --json | python -c "import sys,json; print(json.load(sys.stdin)['deployedTo'])")
echo DESK=$DESK

# 4. Point TickThen at the desk
cast send $STOP "setRecipient(address)" $DESK --rpc-url $LASNA_RPC --private-key $PK

# 5. Post ticks until the stop should fire (1680.00 with 8 decimals, then below)
cast send $FEED "post(uint256)" 180000000000 --rpc-url $BASE_RPC --private-key $PK
cast send $FEED "post(uint256)" 165000000000 --rpc-url $BASE_RPC --private-key $PK
```

Record the three addresses and the transaction hashes (the origin `Tick`, the
Lasna `react` / `requestCallbackV_1_0`, and the destination `StopFired`). Those
are what the DoraHacks form asks for.

Explorers: https://lasna.reactscan.net/ and the Base Sepolia explorer.
