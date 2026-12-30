# Stanza Core

Stanza Core is the Soroban contract behind Stanza, non-custodial recurring
subscriptions on Stellar. A merchant publishes a plan, a subscriber approves a
capped SEP-41 allowance, and anyone can charge a due cycle. The contract pulls
exactly one cycle's price with `transfer_from` and never holds funds.

## Two repositories

| Repository | Role | Contents |
| --- | --- | --- |
| [stanza-core](https://github.com/Streams-Hq/stanza-core) | Core protocol | The Soroban contract in `contracts/stanza`, 15 Rust unit tests, protocol and contract reference docs, testnet deployment record, deploy script |
| [stanza-app](https://github.com/Streams-Hq/stanza-app) | Application | `@stanza/sdk`, `@stanza/indexer`, the Next.js web app, and user/developer docs |

The two repositories connect through `deployments/testnet.json`. The app reads
the deployed contract id as `NEXT_PUBLIC_STANZA_CONTRACT_ID` and
`STANZA_CONTRACT_ID`.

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

- [Introduction](introduction.md) — why Stanza exists and how a billing cycle works.
- [Protocol](protocol.md) — plan and subscription rules, status machine, invariants.
- [Contract reference](contract-reference.md) — storage, events, errors, functions.
- [Local setup](developers/local-setup.md) — build and test the contract.
- [Deployment](developers/deployment.md) — deploy to Stellar testnet.

## At a glance

| Layer | Stack |
| --- | --- |
| Contract | Rust, `soroban-sdk` 30.1.0 |
| Payment rail | SEP-41 `approve` / `transfer_from` |
| App | Next.js 14 + `@stanza/sdk` + `@stanza/indexer` in [stanza-app](https://github.com/Streams-Hq/stanza-app) |

!!! warning "Testnet software"
    The contract is unaudited and currently deployed only to Stellar testnet.
    Do not use it with real funds.
