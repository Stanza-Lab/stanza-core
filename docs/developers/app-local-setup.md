# App local setup

This page gets the SDK, indexer, and web app running against Stellar testnet.
The Soroban contract lives in the companion core repository,
[`Stanza-Lab/stanza-core`](https://github.com/Stanza-Lab/stanza-core), which has
Its testnet deployment is live, so you do not need Rust to run the app.

## Prerequisites

| Tool | Version | Notes |
| --- | --- | --- |
| Node.js | 20+ | app, SDK, indexer |
| pnpm | 10.30.1 | pinned by `packageManager` |
| Freighter | latest | browser wallet on testnet |

To build or redeploy the contract you also need the core toolchain from the
latest Stellar build guide:

| Tool | Version | Notes |
| --- | --- | --- |
| Rust | stable (1.92+; current stable 1.101.0) | `stellar-cli` 30.1.0 rejects Rust 1.91.0 |
| `wasm32v1-none` target | — | `rustup target add wasm32v1-none` |
| Stellar CLI | 30.1.0+ | required by `soroban-sdk` 30 to run `stellar contract build` |

Contract development and deployment steps are in
[`stanza-core`](https://github.com/Stanza-Lab/stanza-core).

## Clone and install

```bash
git clone https://github.com/Stanza-Lab/stanza-app.git
cd stanza-app
pnpm install
```

## Configure environment

```bash
cp apps/web/.env.example apps/web/.env.local
cp indexer/.env.example indexer/.env
```

Both files already point at the upgraded testnet deployment recorded in
[`stanza-core/deployments/testnet.json`](https://github.com/Stanza-Lab/stanza-core/blob/main/deployments/testnet.json).
After redeploying the contract, replace the id in both files.

## Run

```bash
pnpm dev
```

This starts:

- the SDK in watch mode,
- the indexer and REST API on `http://localhost:3001`,
- the web app on `http://localhost:3000`.

Or individually:

```bash
pnpm --filter @stanza/sdk build
pnpm --filter @stanza/indexer dev
pnpm --filter @stanza/web dev
```

Open `http://localhost:3000`, connect Freighter on testnet, and publish a plan.

## Checks

```bash
pnpm --filter @stanza/sdk test           # 16 TypeScript tests
pnpm build                               # SDK + indexer + web
```

## Common problems

- **`better-sqlite3` bindings missing** — the repo allows the native build via
  `onlyBuiltDependencies` in `pnpm-workspace.yaml`. If a binding is still
  missing, run `pnpm rebuild better-sqlite3`; it needs `node-gyp`, Python 3,
  `make`, and a C++ compiler.
- **Web app shows empty lists** — the indexer starts 100 ledgers behind the tip,
  so recent activity appears on the next poll. Pages still fall back to direct
  RPC reads.
- **`NEXT_PUBLIC_*` changes have no effect** — they are inlined at build time.
  Restart `next dev`, or rebuild and redeploy the app.
- **Freighter rejects the network** — set the extension to testnet; the app signs
  for `Test SDF Network ; September 2015`.
- **Contract source or deployment questions** — see
  [`Stanza-Lab/stanza-core`](https://github.com/Stanza-Lab/stanza-core).
