# Stanza Core

[![CI](https://github.com/Stanza-Lab/stanza-core/actions/workflows/ci.yml/badge.svg)](https://github.com/Stanza-Lab/stanza-core/actions/workflows/ci.yml)
[![Docs](https://img.shields.io/badge/docs-stanza--lab.github.io%2Fstanza--core-blue)](https://stanza-lab.github.io/stanza-core/)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![Stellar testnet](https://img.shields.io/badge/network-Stellar%20testnet-blueviolet)](https://stellar.expert/explorer/testnet/contract/CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM)
[![soroban-sdk 30.1.0](https://img.shields.io/badge/soroban--sdk-30.1.0-orange)](contracts/stanza/Cargo.toml)
[![Stellar CLI 30.1.0](https://img.shields.io/badge/stellar--cli-30.1.0-informational)](https://github.com/stellar/stellar-cli/releases/tag/v30.1.0)

Stanza Core is the Soroban contract for non-custodial recurring subscriptions on
Stellar. A merchant publishes a plan, a subscriber approves a capped SEP-41
allowance, and anyone can charge a due cycle. The contract pulls exactly one
cycle's price with `transfer_from`, never holds funds, and has no admin or
upgrade path.

## Two repositories

| Repository | Role | Contents |
| --- | --- | --- |
| [stanza-core](https://github.com/Stanza-Lab/stanza-core) | Core protocol | The Soroban contract in `contracts/stanza`, 15 Rust unit tests, protocol and contract reference docs, testnet deployment record, deploy script |
| [stanza-app](https://github.com/Stanza-Lab/stanza-app) | Application | `@stanza/sdk`, `@stanza/indexer`, the Next.js web app, and user/developer docs |

The two repositories connect through `deployments/testnet.json`. The app reads
the deployed contract id as `NEXT_PUBLIC_STANZA_CONTRACT_ID` in
`apps/web/.env.example` and `STANZA_CONTRACT_ID` in `indexer/.env.example`.

## Documentation

The combined docs site covers both repositories:

- **Stanza docs (core + app overview):** <https://stanza-lab.github.io/stanza-core/>
- **Stanza App docs:** <https://stanza-lab.github.io/stanza-app/>

The site includes the protocol, contract reference, local setup, deployment,
and an [application overview](docs/application.md) of the SDK, indexer, and web
app.

## Live on testnet

| Field | Value |
| --- | --- |
| Network | testnet |
| Contract | [`CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM`](https://stellar.expert/explorer/testnet/contract/CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM) |
| Wasm hash | `2ed00ebcb0fc8e89c9dcaa4d30ba0338c1b292bb0730ba1b32d1337a20a11ede` |
| Deploy transaction | `e00397d2b8ea9fcc5048e4369b46a60e56d4da88024479f29a53efceb6f278ca` |
| Demo plan | #0, 1 XLM / 30 days / 12-cycle cap |
| Demo subscription | #0, 1 cycle charged |

!!! note
    The contract is unaudited testnet software. Do not use it with real funds.

## How a cycle settles

```text
merchant:   create_plan(token, amount, period, trial, max_cycles)
subscriber: token.approve(contract, amount * N, live_until_ledger)
subscriber: subscribe(plan_id)                -> next_charge_at = now + trial
anyone:     charge(sub_id)                    -> due when now >= next_charge_at
            1. write cycles_charged, total_paid, next_charge_at
            2. token.transfer_from(contract -> subscriber -> merchant, amount)
contract balance: always 0
```

## Repository layout

```text
stanza-core/
├── contracts/
│   └── stanza/
│       ├── Cargo.toml
│       ├── rust-toolchain.toml
│       └── src/
│           ├── lib.rs
│           └── test.rs
├── deployments/
│   └── testnet.json
├── docs/
│   ├── index.md
│   ├── introduction.md
│   ├── protocol.md
│   ├── contract-reference.md
│   ├── application.md
│   ├── contributing.md
│   └── developers/
│       ├── local-setup.md
│       └── deployment.md
├── scripts/
│   ├── deploy-testnet.mjs
│   ├── create-issues.sh
│   └── setup-repo-settings.sh
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── docs.yml
├── rust-toolchain.toml
├── package.json
├── requirements-docs.txt
├── mkdocs.yml
├── README.md
├── CONTRIBUTING.md
├── SECURITY.md
├── LICENSE
└── .gitignore
```

## Quick start

Use the current Stellar developer build guide.

| Requirement | Value |
| --- | --- |
| Rust | stable 1.92+ (current stable 1.101.0). `stellar-cli` 30.1.0 rejects 1.91.0. |
| Wasm target | `wasm32v1-none` |
| Stellar CLI | 30.1.0+ |
| Node.js | 20+ |
| pnpm | 10.30.1 |

```bash
rustup target add wasm32v1-none
pnpm install
pnpm contract:test
pnpm contract:build
```

`pnpm contract:test` runs 15 tests. `pnpm contract:build` runs
`stellar contract build` and writes:

```text
contracts/stanza/target/wasm32v1-none/release/stanza_subscriptions.wasm
```

Deploy to testnet. No `.env.example` copy is needed:

```bash
stellar keys generate stanza-deployer --network testnet --fund
STELLAR_SECRET="$(stellar keys secret stanza-deployer)" pnpm deploy:testnet
```

Or with the Stellar CLI:

```bash
stellar contract deploy \
  --wasm contracts/stanza/target/wasm32v1-none/release/stanza_subscriptions.wasm \
  --source stanza-deployer --network testnet
```

See [docs/developers/local-setup.md](docs/developers/local-setup.md) and
[docs/developers/deployment.md](docs/developers/deployment.md).

## Scripts

| Script | Command | Purpose |
| --- | --- | --- |
| Build wasm | `pnpm contract:build` | Runs `stellar contract build` for `contracts/stanza`. |
| Test contract | `pnpm contract:test` | Runs the 15 Rust unit tests. |
| Format check | `pnpm contract:fmt` | Runs `cargo fmt --check`. |
| Deploy testnet | `pnpm deploy:testnet` | Uploads the wasm, deploys the contract, writes `deployments/testnet.json`. |
| Docs serve | `pnpm docs:serve` | Serves the MkDocs site locally. |
| Docs build | `pnpm docs:build` | Runs `mkdocs build --strict`. |

Helper shell scripts:

| Script | Purpose |
| --- | --- |
| `scripts/create-issues.sh` | Creates the core backlog issues with labels. |
| `scripts/setup-repo-settings.sh` | Configures labels, merge settings, branch protection, and Pages. |

## Deployment summary

- Network: Stellar testnet (Test SDF Network ; September 2015)
- RPC: `https://soroban-testnet.stellar.org`
- Contract:
  `CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM`
- Wasm sha256:
  `2ed00ebcb0fc8e89c9dcaa4d30ba0338c1b292bb0730ba1b32d1337a20a11ede`
- Deployer: `GDGAHMPRNGREQ72RDWJB6JWKR2VMIH73AURSDGCLWIPRL3T6Y52LLG62`
- Demo merchant: `GDEUR25LEQXC4S55F36F2OWP6DHSLJT2KQXI2U6U72GCKKW5NN657VOG`
- Demo subscriber: `GDO4BYKZKRL4NDQTR3DFPHLLY3G42OJBHFIOPGRRMHMWJCB4B4B34GC7`
- Demo plan #0: 1 XLM / 30 days / 12-cycle cap
- Demo subscription #0: 1 cycle charged, `total_paid = 10000000`
- Deploy transaction:
  `e00397d2b8ea9fcc5048e4369b46a60e56d4da88024479f29a53efceb6f278ca`
- Full record: [deployments/testnet.json](deployments/testnet.json)

The ABI has 10 error codes, 7 event topics, and the same function names, args,
and returns expected by [stanza-app](https://github.com/Stanza-Lab/stanza-app).

## Contributing

Stanza is in the Stellar Drips Wave program. Issues carry Wave labels, `good
first issue`, and `complexity: low|mid|high`. Read
[CONTRIBUTING.md](CONTRIBUTING.md) and pick an issue from
[Stanza-Lab/stanza-core/issues](https://github.com/Stanza-Lab/stanza-core/issues).

## Security

The contract is unaudited testnet software. It never holds funds, only calls
`transfer_from` for the plan amount to the plan merchant, and has no admin,
owner, upgrade, or pause function. Report vulnerabilities through GitHub
Security Advisories; see [SECURITY.md](SECURITY.md).

## License

MIT. See [LICENSE](LICENSE).
