# Roadmap

- Watch a Uniswap v3 pool `Swap` event as the origin, instead of a manual feed.
- Allow the owner to re-arm a stop after it has fired, or to cancel one that
  has not.
- Optional minimum hold time so a single noisy tick cannot fire the stop.
- A small on-origin score from a model, used as a second gate, if that proves
  useful and can be shown on-chain.
