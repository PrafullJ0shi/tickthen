# Design

tickthen is a leave-running price stop. You arm a threshold once. When a tick
crosses it, a reactive contract asks another chain to record the fire. The page
and the README should make that three-step path obvious: feed, reactive stop,
desk.

## Principles

1. The answer is whether the stop has fired, and at what price. That line sits
   first, in the largest type on the page.
2. Prices are USD with 8 decimals, stored as whole integers. No floating-point
   amounts in the contracts.
3. One accent colour, used only for a crossed stop. Everything else is ink and
   rules.
4. The demo page is a simulator of the same rule the contract uses. It does not
   pretend to be the on-chain path.

## Tokens

| Role | Light | Dark | Use |
|---|---|---|---|
| paper | `#FAF9F6` | `#14161A` | background |
| ink | `#1B1D22` | `#ECEAE5` | text, primary button |
| muted | `#5B606B` | `#A2A6AF` | labels, secondary text |
| rule | `#DAD7CF` | `#2C2F36` | table lines, input borders |
| accent | `#A33B20` | `#E08A6A` | a stop that has fired |

No gradients, shadows, glows or emoji. Corners are 4 px. Spacing steps are 4, 8, 16, 24, 40 px.

## Type

- **Gabarito** (OFL) for the name, section titles and the fire line.
- **Atkinson Hyperlegible** (OFL) for everything else.

Amounts use tabular figures (`font-variant-numeric: tabular-nums`) and are right-aligned.
