# Security policy

## Audit status

Stanza Core is unaudited testnet software. Do not use it with real funds.

## What the contract can and cannot do

The contract can:

- Pull exactly one plan cycle's `amount` from the subscriber to the plan's
  merchant with the SEP-41 `transfer_from` call, using the allowance the
  subscriber granted it.

The contract cannot:

- Hold a token balance. Its balance is always zero.
- Transfer to any address other than the plan merchant.
- Charge before `next_charge_at`, past `max_cycles`, on a non-active
  subscription, or on a retired plan.
- Add admin, owner, upgrade, or pause functions. It is immutable once
  deployed.

The subscriber controls `pause`, `resume`, and `cancel`. Permissionless
charging by any account is intended.

## Scope

In scope: the contract source in `contracts/stanza`.

Out of scope:

- The Stellar network, Soroban host, and `@stellar/stellar-sdk`
- Wallets such as Freighter
- Compromised user or merchant keys
- A lying RPC provider
- A malicious SEP-41 token contract

The application repository
[stanza-app](https://github.com/Streams-Hq/stanza-app) has its own security
policy for the SDK, indexer, and web app.

## Reporting a vulnerability

Use GitHub Security Advisories:
<https://github.com/Streams-Hq/stanza-core/security/advisories/new>.

Do not open a public issue for a vulnerability.

## What to expect

We aim to acknowledge a report within 72 hours, confirm or reject it, and agree
on a disclosure timeline with you.

## Known non-vulnerabilities

- **No allowance check at subscribe** — `subscribe` does not check the token
  allowance. A charge without enough allowance fails at `transfer_from`.
- **Immutable plans** — price, token, period, trial, and cap cannot change after
  creation. Merchants publish a new plan instead.
- **Unbounded id index vectors** — `plans_of`, `subs_of`, and `subs_of_plan`
  grow without a cap. This is a read-cost and storage growth concern, not a
  fund risk.
- **Contract immutability** — there is no upgrade path by design.
- **Permissionless charging** — anyone can call `charge`, but it can only move
  one due cycle to the plan merchant.
