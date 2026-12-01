# Deploy tickthen on Lasna and Ethereum Sepolia

This is the on-chain path for the Reactive Omni Buildathon (Set It and Forget
It). Official judging wants the event → react → callback loop on-chain.

The first draft of this file used Base Sepolia. Ethereum Sepolia is also an
official origin and destination (chain id 11155111, callback proxy
`0xAa14d9Cd0f788Ca23d11805986C1d8bd035D23b4`). The live deployment in
`docs/data/deployment.json` uses Ethereum Sepolia, because that is where the
testnet ETH arrived. Do not use a mainnet key.

Constants:

- Lasna RPC: `https://lasna-rpc.rnk.dev/` (chain id 5318007)
- Ethereum Sepolia RPC: e.g. `https://ethereum-sepolia-rpc.publicnode.com` (chain id 11155111)
- System contract: `0x8888888888888888888888888888888888888888`
- Ethereum Sepolia callback proxy: `0xAa14d9Cd0f788Ca23d11805986C1d8bd035D23b4`
- Base Sepolia callback proxy (unused in the live deploy): `0x476F44b11F5C942c58f4c8E3d0300E5710743585`
- Reactive faucet, Ethereum Sepolia: `0x9b9BB25f1A81078C544C829c5EB7822d747Cf434`
- Reactive faucet, Base Sepolia: `0x2afaFD298b23b62760711756088F75B7409f5967`

Exchange rate: 1 ETH → 100 lREACT. Do not send more than 5 ETH in one request.
The two faucet addresses are chain-specific. Send Ethereum Sepolia ETH only to
the Ethereum Sepolia faucet, and Base Sepolia ETH only to the Base Sepolia
faucet.

## Funds

1. Create or reuse a testnet-only key. This repo's first pass used
   `0xB6631fB91Ab55373ccf731727D85513f78ef1786`.
2. Get Ethereum Sepolia ETH from a public faucet (a browser is usually
   required). Keep some ETH on Sepolia for the feed, the desk and the tick
   posts.
3. Request lREACT:

```bash
cast send 0x9b9BB25f1A81078C544C829c5EB7822d747Cf434 "request(address)" $ADDR \
  --rpc-url $ETH_SEPOLIA_RPC --private-key $PK --value 0.028ether
```

4. Wait until `cast balance $ADDR --rpc-url https://lasna-rpc.rnk.dev/` is
   non-zero. Official docs: https://dev.reactive.network/reactive-mainnet

## Broadcast

The live deployment used Ethereum Sepolia as both origin and destination, a
below-stop at $1680.00 (8 decimals), and `--json` placed *before*
`--constructor-args` so Foundry does not treat flags as arguments.

```bash
# 1. Feed on Ethereum Sepolia
FEED=$(forge create --broadcast --rpc-url $ETH_SEPOLIA_RPC --private-key $PK --json src/TickFeed.sol:TickFeed | python -c "import sys,json; print(json.load(sys.stdin)['deployedTo'])")
echo FEED=$FEED

# 2. TickThen on Lasna
STOP=$(forge create --broadcast --rpc-url $LASNA_RPC --private-key $PK --value 2ether --json src/TickThen.sol:TickThen --constructor-args 11155111 $FEED 168000000000 false 11155111 | python -c "import sys,json; print(json.load(sys.stdin)['deployedTo'])")
echo STOP=$STOP

# 3. StopDesk on Ethereum Sepolia
DESK=$(forge create --broadcast --rpc-url $ETH_SEPOLIA_RPC --private-key $PK --value 0.003ether --json src/StopDesk.sol:StopDesk --constructor-args 0xAa14d9Cd0f788Ca23d11805986C1d8bd035D23b4 $STOP | python -c "import sys,json; print(json.load(sys.stdin)['deployedTo'])")
echo DESK=$DESK

# 4. Point TickThen at the desk
cast send $STOP "setRecipient(address)" $DESK --rpc-url $LASNA_RPC --private-key $PK

# 5. Post ticks: one above the below-stop, then one that crosses
cast send $FEED "post(uint256)" 180000000000 --rpc-url $ETH_SEPOLIA_RPC --private-key $PK
cast send $FEED "post(uint256)" 165000000000 --rpc-url $ETH_SEPOLIA_RPC --private-key $PK
```

Record the three addresses and the transaction hashes (the origin `Tick`, the
Lasna `react` / `requestCallbackV_1_0`, and the destination callback). Those
are what the DoraHacks form asks for. The values from the 1 December 2026
broadcast are in `docs/data/deployment.json`.

Explorers: https://lasna.reactscan.net/ and https://sepolia.etherscan.io/
