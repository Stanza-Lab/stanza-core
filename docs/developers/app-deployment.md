# App deployment

The Stanza app has two deployables with different hosting models: the web app
on Vercel and the indexer on a host that keeps a process alive. The Soroban
contract is built and deployed from the companion core repository,
[`Stanza-Lab/stanza-core`](https://github.com/Stanza-Lab/stanza-core), which has
already been rebased with `prompt.md` and is live on testnet; see its
[deployment guide](https://github.com/Stanza-Lab/stanza-core/blob/main/docs/developers/deployment.md).

```mermaid
flowchart LR
  U["Browser + Freighter"] --> W["Next.js app<br/>(Vercel)"]
  W -->|reads: plans, subs, due queue| I["Stanza indexer<br/>(long-running Node)"]
  I --> D[("SQLite")]
  I -->|polls getEvents| R["Soroban RPC"]
  W -->|simulate reads| R
  W -->|sign + submit writes| R
  R --> C["Stanza core contract<br/>(Stellar testnet, from stanza-core)"]
```

## 0. Contract (from `stanza-core`)

The upgraded core contract is already built and deployed from `stanza-core`
using the latest Stellar build guide. The canonical contract id lives in
[`stanza-core/deployments/testnet.json`](https://github.com/Stanza-Lab/stanza-core/blob/main/deployments/testnet.json),
and both app env examples track it. Repeat these steps only when the contract
source changes, then update the id in the deployment record and both app env
files:

```bash
rustup target add wasm32v1-none
stellar contract build
stellar contract deploy \
  --wasm target/wasm32v1-none/release/stanza_subscriptions.wasm \
  --source stanza-deployer \
  --network testnet
```

The command prints `C…`. There is no `init` step: the contract is usable
immediately. Commit the new id in
[`stanza-core/deployments/testnet.json`](https://github.com/Stanza-Lab/stanza-core/blob/main/deployments/testnet.json)
and copy the id into both app env files
(`NEXT_PUBLIC_STANZA_CONTRACT_ID` and `STANZA_CONTRACT_ID`).

## 1. Web app on Vercel

The app is a Next.js 14 package inside a pnpm workspace, so Vercel must treat
`apps/web` as the project while installing from the workspace root.
[`apps/web/vercel.json`](https://github.com/Stanza-Lab/stanza-app/blob/main/apps/web/vercel.json)
supplies the commands; the Root Directory itself is a dashboard setting.

1. Push the repo, then **Add New → Project** in Vercel and import it.
2. **Root Directory:** `apps/web`. Leaving it at the repository root fails with
   `NEXT_NO_VERSION`, because the root `package.json` is the workspace manifest
   and does not list `next`.
3. **Include files outside the Root Directory in the Build Step:** enable it so
   the workspace lockfile and `packages/sdk` are present.
4. **Framework preset:** Next.js (detected from `apps/web/package.json`).
5. Add the environment variables below for **Production** and **Preview**:

   | Variable | Value |
   | --- | --- |
   | `NEXT_PUBLIC_STELLAR_NETWORK_PASSPHRASE` | `Test SDF Network ; September 2015` |
   | `NEXT_PUBLIC_SOROBAN_RPC_URL` | `https://soroban-testnet.stellar.org` |
   | `NEXT_PUBLIC_STANZA_CONTRACT_ID` | your `C…` contract id from `stanza-core` |
   | `NEXT_PUBLIC_INDEXER_URL` | public URL of the deployed indexer |
   | `NEXT_PUBLIC_DEFAULT_TOKEN_ADDRESS` | XLM SAC address |
   | `NEXT_PUBLIC_TOKEN_DECIMALS` | `7` |
   | `NEXT_PUBLIC_EXPLORER_BASE` | `https://stellar.expert/explorer/testnet` |

6. Deploy. Vercel runs `pnpm install --frozen-lockfile`, builds
   `@stanza/sdk`, then builds `@stanza/web`.
7. **Redeploy after any `NEXT_PUBLIC_*` change.** Next.js inlines them at build
   time; changing a value without a build leaves the old value in the bundle.

!!! note "Vercel is optional but recommended"
    The web app also runs on any Node host (`pnpm --filter @stanza/web start`) or
    as a static export target. Vercel is the least-configuration option because
    it understands Next.js output.

The app degrades gracefully without an indexer: plan and subscription reads fall
back to Soroban RPC simulations, and only the curated "Explore" list shrinks to
the most recent 24 plans.

## 2. Indexer (optional for reads, required for cached lists)

A long-running Node process with a SQLite file — **not** a Vercel serverless
function.

| Setting | Value |
| --- | --- |
| Root directory | `indexer` (or repo root with a filter) |
| Install | `pnpm install --frozen-lockfile` |
| Build | `pnpm --filter @stanza/indexer build` |
| Start | `node dist/server.js` |
| Health check | `GET /health` (includes `lastLedger`) |
| Persistent disk | mount for `DB_PATH` (e.g. `/data/stanza.sqlite`) |
| Env | `STANZA_CONTRACT_ID`, `SOROBAN_RPC_URL`, `STELLAR_NETWORK_PASSPHRASE`, `DB_PATH` |

Without a persistent disk the index rebuilds from `START_LEDGER` on every
restart. With the cursor stored in the `meta` table, restarts resume exactly
where they stopped.

## Wiring checklist

| Value | Must match across |
| --- | --- |
| Contract id | `NEXT_PUBLIC_STANZA_CONTRACT_ID` (web) = `STANZA_CONTRACT_ID` (indexer) = `deployments/testnet.json` in `stanza-core` |
| Network | `NEXT_PUBLIC_STELLAR_NETWORK_PASSPHRASE` = indexer passphrase = Freighter's selected network |
| Indexer URL | `NEXT_PUBLIC_INDEXER_URL` = public HTTPS URL of the indexer service |

## Post-deployment verification

1. `GET /health` returns `{ "status": "ok", "lastLedger": > 0 }`.
2. `GET /api/plans` includes the demo plan (or your plan).
3. Open the web app, connect Freighter on testnet, and load `/plans/0`.
4. Publish a plan, subscribe with an allowance, and charge one cycle.
5. Confirm the `charged` event on Stellar.Expert and that the merchant balance
   increased by exactly one cycle price.

## Costs

- **Contract:** one upload + one create transaction on testnet (free testnet
  XLM), plus rent pre-paid in the contract's TTL extensions.
- **Vercel:** hobby tier is enough; the app is static + client-side RPC calls.
- **Indexer:** the smallest always-on instance with a 1 GB disk.
- **Per charge:** one Stellar network fee, a fraction of a cent.
