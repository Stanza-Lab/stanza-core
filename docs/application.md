# Application (stanza-app)

The application repository,
[Stanza-Lab/stanza-app](https://github.com/Stanza-Lab/stanza-app), makes the
Stanza protocol usable. It contains the TypeScript SDK, the event indexer, and
the Next.js web app.

Its documentation is part of the single Stanza docs site that covers both
repositories.

## Two repositories, one protocol

| Repository | Role | Contents |
| --- | --- | --- |
| [Stanza-Lab/stanza-core](https://github.com/Stanza-Lab/stanza-core) | Core protocol | Soroban contract in `contracts/stanza`, 15 Rust unit tests, protocol and contract reference docs, testnet deployment record |
| [Stanza-Lab/stanza-app](https://github.com/Stanza-Lab/stanza-app) | Application | `@stanza/sdk`, `@stanza/indexer`, and the Next.js 14 web app |

The two repositories connect through one value: the deployed contract id in
[`deployments/testnet.json`](https://github.com/Stanza-Lab/stanza-core/blob/main/deployments/testnet.json).
The app reads it as `NEXT_PUBLIC_STANZA_CONTRACT_ID` in `apps/web` and
`STANZA_CONTRACT_ID` in `indexer`.

## What stanza-app contains

- **`packages/sdk` — `@stanza/sdk`**: a typed TypeScript client. It builds and
  simulates transactions, encodes arguments to XDR, parses plans and
  subscriptions, reads allowances, decodes contract events, and mirrors the
  contract billing math with `bigint` only.
- **`indexer` — `@stanza/indexer`**: a long-running service that polls Soroban
  RPC for contract events, saves a SQLite read model, and serves a REST API
  including `/api/subscriptions/due`. It is a cache; the chain is always
  authoritative.
- **`apps/web`**: the Next.js 14 app (Tailwind, Freighter) with a merchant
  dashboard, plan creation with live preview, plan and subscription pages,
  subscriber controls, and the permissionless charge queue.

## ABI mirror in the SDK

`stanza-app` mirrors this contract's ABI in `packages/sdk`:

- error codes -> `packages/sdk/src/client.ts` (`CONTRACT_ERRORS`)
- event names and payloads -> `packages/sdk/src/types.ts` and
  `packages/sdk/src/events.ts`
- record fields -> `packages/sdk/src/xdr.ts`

Any ABI change in `stanza-core` needs a matching change in `stanza-app`.

## Live on testnet

| Field | Value |
| --- | --- |
| Network | Stellar testnet (`Test SDF Network ; September 2015`) |
| Contract | `CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM` |
| Explorer | [Stellar.Expert](https://stellar.expert/explorer/testnet/contract/CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM) |
| Wasm sha256 | `2ed00ebcb0fc8e89c9dcaa4d30ba0338c1b292bb0730ba1b32d1337a20a11ede` |
| Demo plan | plan #0 — 1 XLM / 30 days / 12-cycle cap |
| Demo subscription | subscription #0 — 1 cycle charged (`total_paid = 10000000`) |

## Quick start

Requirements: Node.js 20+ and pnpm 10.30.1 (plus Freighter in the browser for
the web app).

```bash
git clone https://github.com/Stanza-Lab/stanza-app.git
cd stanza-app
pnpm install
cp apps/web/.env.example apps/web/.env.local
cp indexer/.env.example indexer/.env
pnpm dev
```

Open `http://localhost:3000`, connect Freighter on testnet, and publish a plan
or subscribe to the demo plan.

### Scripts

| Command | What it does |
| --- | --- |
| `pnpm dev` | web app + indexer + SDK watcher |
| `pnpm build` | build SDK, indexer, and web |
| `pnpm test` | workspace tests (SDK math + event decoding) |
| `pnpm --filter @stanza/sdk test` | build and run the 16 SDK tests |
| `pnpm --filter @stanza/indexer build` | compile the indexer |
| `pnpm --filter @stanza/web build` | build the Next.js app |

## Environment

| Variable | Purpose | Testnet value |
| --- | --- | --- |
| `NEXT_PUBLIC_STANZA_CONTRACT_ID` | Deployed core contract (web) | `CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM` |
| `STANZA_CONTRACT_ID` | Contract the indexer follows | `CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM` |
| `NEXT_PUBLIC_SOROBAN_RPC_URL` | Soroban RPC | `https://soroban-testnet.stellar.org` |
| `NEXT_PUBLIC_STELLAR_NETWORK_PASSPHRASE` | Network | `Test SDF Network ; September 2015` |
| `NEXT_PUBLIC_INDEXER_URL` | Indexer REST base | `http://localhost:3001` |
| `NEXT_PUBLIC_DEFAULT_TOKEN_ADDRESS` | Default asset (XLM SAC) | `CDLZFC3SYJYDZT7K67VZ75HPJVIEUVNIXF47ZG2FB2RMQQVU2HHGCYSC` |

`NEXT_PUBLIC_*` values are fixed at build time. Set them in the hosting
platform before you build, and redeploy after a change.

## Deployment

- **Web app**: Vercel, with Root Directory `apps/web` and "Include files outside
  the Root Directory" enabled. Set the `NEXT_PUBLIC_*` variables before build.
  The app also runs anywhere Node 20 runs.
- **Indexer**: any host that keeps a process alive with a persistent disk
  (Render, Fly.io, Railway).
- **After a core redeploy**: copy the new contract id into
  `apps/web/.env.local`, `indexer/.env`, and the hosting environment variables.

## Further reading

- [App local setup](developers/app-local-setup.md)
- [Environment variables](developers/environment.md)
- [App deployment](developers/app-deployment.md)
- [SDK reference](developers/sdk.md)
- [Indexer API](developers/api.md)
- [For merchants](guides/merchant.md)
- [For subscribers](guides/subscriber.md)

## Contributing

TypeScript, SDK, indexer, and web app work lives in
[Stanza-Lab/stanza-app](https://github.com/Stanza-Lab/stanza-app). Pick an issue
from [Stanza-Lab/stanza-app/issues](https://github.com/Stanza-Lab/stanza-app/issues).
Contract work belongs in
[Stanza-Lab/stanza-core](https://github.com/Stanza-Lab/stanza-core).
