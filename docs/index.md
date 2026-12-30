# Stanza

Stanza is non-custodial recurring subscriptions on Stellar. A merchant
publishes a plan, a subscriber approves a capped SEP-41 allowance, and anyone
can charge a due cycle. The Soroban contract pulls exactly one cycle's price
with `transfer_from` and never holds funds.

This documentation site covers both repositories:

| Repository | Role | Contents |
| --- | --- | --- |
| [Stanza-Lab/stanza-core](https://github.com/Stanza-Lab/stanza-core) | Core protocol | Soroban contract in `contracts/stanza`, 15 Rust unit tests, protocol and contract reference docs, testnet deployment record, deploy script |
| [Stanza-Lab/stanza-app](https://github.com/Stanza-Lab/stanza-app) | Application | `@stanza/sdk`, `@stanza/indexer`, the Next.js 14 web app, and the app docs site |

The two repositories connect through one value: the deployed contract id in
[`deployments/testnet.json`](https://github.com/Stanza-Lab/stanza-core/blob/main/deployments/testnet.json).
The app reads it as `NEXT_PUBLIC_STANZA_CONTRACT_ID` and `STANZA_CONTRACT_ID`.

The app has its own deeper docs at
[stanza-lab.github.io/stanza-app](https://stanza-lab.github.io/stanza-app/).

## Live on testnet

| Field | Value |
| --- | --- |
| Network | Stellar testnet |
| Contract id | `CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM` |
| Wasm sha256 | `2ed00ebcb0fc8e89c9dcaa4d30ba0338c1b292bb0730ba1b32d1337a20a11ede` |
| Deploy transaction | `e00397d2b8ea9fcc5048e4369b46a60e56d4da88024479f29a53efceb6f278ca` |
| Explorer | [Stellar.Expert](https://stellar.expert/explorer/testnet/contract/CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM) |
| Demo plan | #0, 1 XLM / 30 days / 12-cycle cap |
| Demo subscription | #0, 1 cycle charged |

## Where to start

- **Core protocol:** [Introduction](introduction.md), [Protocol](protocol.md),
  and [Contract reference](contract-reference.md).
- **Application:** [App overview](application.md) covers the SDK, indexer, and
  web app. Full app docs are at
  [stanza-lab.github.io/stanza-app](https://stanza-lab.github.io/stanza-app/).
- **Build the core:** [Core local setup](developers/local-setup.md) and
  [Deployment](developers/deployment.md).
- **Contribute:** [Contributing](contributing.md).

## At a glance

| Layer | Stack |
| --- | --- |
| Contract | Rust, `soroban-sdk` 30.1.0, immutable once deployed |
| Payment rail | SEP-41 `approve` / `transfer_from` |
| SDK | `@stanza/sdk` (TypeScript, `bigint` only) in [stanza-app](https://github.com/Stanza-Lab/stanza-app) |
| Indexer | Node.js + Express + SQLite in [stanza-app](https://github.com/Stanza-Lab/stanza-app) |
| Web app | Next.js 14 + Tailwind + Freighter in [stanza-app](https://github.com/Stanza-Lab/stanza-app) |

!!! warning "Testnet software"
    Stanza is unaudited and currently deployed only to Stellar testnet. Do not
    use it with real funds.
