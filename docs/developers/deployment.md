# Deployment

The contract is deployed to Stellar testnet only. Never deploy to mainnet.

## 1. Build

```bash
rustup target add wasm32v1-none
pnpm install
pnpm contract:build
sha256sum contracts/stanza/target/wasm32v1-none/release/stanza_subscriptions.wasm
```

## 2. Deploy to testnet

Option A — Stellar CLI:

```bash
stellar keys generate stanza-deployer --network testnet --fund
stellar contract deploy \
  --wasm contracts/stanza/target/wasm32v1-none/release/stanza_subscriptions.wasm \
  --source stanza-deployer \
  --network testnet
```

Option B — Node script:

```bash
stellar keys generate stanza-deployer --network testnet --fund
STELLAR_SECRET="$(stellar keys secret stanza-deployer)" pnpm deploy:testnet
```

There is no init step. The contract has no constructor.

## 3. Record the deployment

Commit `deployments/testnet.json` with the real contract id, wasm sha256,
deployer, timestamps, explorer URL, deploy transaction, and upload transaction.
Also record the demo merchant and subscriber addresses and ids.

Then update the app defaults in
[stanza-app](https://github.com/Stanza-Lab/stanza-app) and the docs site:

- `apps/web/.env.example` -> `NEXT_PUBLIC_STANZA_CONTRACT_ID`
- `indexer/.env.example` -> `STANZA_CONTRACT_ID`
- `README.md`, `docs/index.md`, and `docs/developers/environment.md` contract
  references
- In `stanza-core`: `docs/index.md`, `docs/application.md`,
  `docs/contract-reference.md`, this page, and `deployments/testnet.json`

Also update `NEXT_PUBLIC_STANZA_CONTRACT_ID` and `STANZA_CONTRACT_ID` in the
hosting environment (Vercel / indexer host) and local `.env` files.

## 6. Docs site

Push to `main` to rebuild and deploy the combined docs site. The Docs workflow
runs `mkdocs build --strict` and deploys to GitHub Pages:

- Core and app overview:
  [stanza-lab.github.io/stanza-core](https://stanza-lab.github.io/stanza-core/)
- App docs:
  [stanza-lab.github.io/stanza-app](https://stanza-lab.github.io/stanza-app/)

Run `pnpm docs:build` locally before pushing a docs change.

## 4. Smoke test

```bash
export CONTRACT=<contract id>
stellar contract invoke --id $CONTRACT --source-account stanza-deployer \
  --network testnet -- plan_count
```

## 5. Seed the demo

```bash
XLM=CDLZFC3SYJYDZT7K67VZ75HPJVIEUVNIXF47ZG2FB2RMQQVU2HHGCYSC

stellar keys generate stanza-merchant --network testnet --fund
stellar keys generate stanza-subscriber --network testnet --fund
M="$(stellar keys address stanza-merchant)"
S="$(stellar keys address stanza-subscriber)"

stellar contract invoke --id $CONTRACT --source stanza-merchant --network testnet -- \
  create_plan --merchant "$M" --token $XLM --amount 10000000 --period 2592000 \
  --trial_period 0 --max_cycles 12

stellar contract invoke --id $XLM --source stanza-subscriber --network testnet -- \
  approve --from "$S" --spender $CONTRACT --amount 30000000 \
  --live_until_ledger <current_ledger_plus_518400>

stellar contract invoke --id $CONTRACT --source stanza-subscriber --network testnet -- \
  subscribe --subscriber "$S" --plan_id 0

stellar contract invoke --id $CONTRACT --source stanza-merchant --network testnet -- \
  charge --sub_id 0
```

Get the current ledger from `stellar ledger latest --network testnet` or Soroban
RPC `getLatestLedger`, then add 518400 for about 30 days.

## Current testnet deployment

| Field | Value |
| --- | --- |
| Contract id | `CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM` |
| Wasm sha256 | `2ed00ebcb0fc8e89c9dcaa4d30ba0338c1b292bb0730ba1b32d1337a20a11ede` |
| Deployer | `GDGAHMPRNGREQ72RDWJB6JWKR2VMIH73AURSDGCLWIPRL3T6Y52LLG62` |
| Deploy transaction | `e00397d2b8ea9fcc5048e4369b46a60e56d4da88024479f29a53efceb6f278ca` |
| Upload transaction | `918348e157f82295f9ebd9ab2e9313efa67f4a1305d05e23572e1dd6b8f76fa7` |
| Explorer | [Stellar.Expert](https://stellar.expert/explorer/testnet/contract/CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM) |
| Demo plan | #0, 1 XLM / 30 days / 12-cycle cap |
| Demo subscription | #0, 1 cycle charged |
