# Introduction

## The problem with recurring billing on Stellar

Stellar payments settle in seconds, but recurring billing has no native
subscription primitive. Merchants that want subscriptions usually ask
subscribers to send money on a schedule, which needs active user action every
cycle. Custodial billing services solve this by holding funds, which adds
counterparty risk and makes cancellation slow. A standard token does not let a
merchant pull funds from a wallet without a spending approval.

## What Stanza does

Stanza adds a small, non-custodial subscription contract:

1. A merchant publishes a **plan** with a token, a price per cycle, a cycle
   length, an optional trial period, and an optional cycle cap.
2. A subscriber approves a **capped SEP-41 allowance** to the contract and
   calls `subscribe`.
3. **Anyone** can call `charge` once a cycle is due. The contract pulls exactly
   one cycle's price from the subscriber to the merchant with `transfer_from`.
4. The contract **never holds funds**. Money stays in the subscriber's wallet
   between charges, so cancelling is unilateral and immediate.

The contract has no admin, owner, or upgrade function. It is immutable once
deployed.

## Why it is Stellar-native

- **SEP-41 allowances** are the spend permission built into Stellar assets.
- **Stellar Asset Contracts (SAC)** make XLM and issued assets work without a
  custom token.
- **Ledger timestamp** is the clock for cycle timing. No external oracle.
- **Persistent storage** holds plans and subscriptions. TTL is extended on every
  read and write so live records are never archived.
- **Events** (`plan_new`, `sub_new`, `charged`, `paused`, `resumed`, `canceled`,
  `plan_act`) let indexers follow state changes.
- **RPC and Freighter** let a web app simulate, sign, and submit calls.
- **Low fees** make small recurring charges practical.

## How a billing cycle works

1. **Publish**: the merchant calls `create_plan`.
2. **Approve**: the subscriber approves the contract as a spender on the plan's
   token for the cycles they want to allow.
3. **Subscribe**: the subscriber calls `subscribe`. The first charge is due
   after the trial period, or immediately when there is no trial.
4. **Charge**: any account calls `charge`. The contract records the cycle, then
   pulls one cycle's price to the merchant.
5. **Controls**: the subscriber can `pause`, `resume`, or `cancel`. The merchant
   can retire or re-enable a plan with `set_plan_active`.

## Two-repository split

Stanza is split across two repositories:

| Repository | Role |
| --- | --- |
| [stanza-core](https://github.com/Stanza-Lab/stanza-core) | This repository. The contract in `contracts/stanza`, contract tests, protocol and contract reference docs, and the testnet deployment record. |
| [stanza-app](https://github.com/Stanza-Lab/stanza-app) | The application layer: `@stanza/sdk`, `@stanza/indexer`, the Next.js web app, and user/developer docs. |

The app mirrors this contract's ABI in `packages/sdk` and reads the deployed
contract id from `deployments/testnet.json`. See
[Application (stanza-app)](application.md) for the SDK, indexer, and web app,
and [stanza-lab.github.io/stanza-app](https://stanza-lab.github.io/stanza-app/)
for the full app docs.
