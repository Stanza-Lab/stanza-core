# Change summary

I rebased the repository from the old Soroban monitoring tool (`soroban-sentinel`) into Stanza Core, a Soroban subscription contract for non-custodial recurring payments on Stellar. The old registry contract, the TypeScript CLI and SDK packages, the monitoring workflow, and the old docs are gone.

The new contract lives in `contracts/stanza/src/lib.rs` and uses `soroban-sdk 30.1.0`. Merchants can create plans with a price, period, trial period, and cycle cap. Subscribers can subscribe, pause, resume, and cancel. Anyone can call `charge` to pull one cycle of payment from a subscriber's token allowance.

The contract also keeps indexes and view functions for plans, subscriptions, and due cycles. It extends storage time so live subscriptions do not get archived.

I added contract tests and snapshots, a testnet deployment record in `deployments/testnet.json`, a deploy script in `scripts/deploy-testnet.mjs`, and new scripts and tooling config. I also added new docs under `docs/` with MkDocs, and I updated the CI and GitHub Pages workflows.
