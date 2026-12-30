# Local setup

## Prerequisites

| Tool | Version | Notes |
| --- | --- | --- |
| Rust | stable, 1.92+ (current stable 1.101.0) | `stellar-cli` 30.1.0 rejects Rust 1.91.0. |
| wasm target | `wasm32v1-none` | Install with `rustup target add wasm32v1-none`. |
| Stellar CLI | 30.1.0+ | Major version must be >= the SDK major. |
| Node.js | 20+ | Used for the deploy script. |
| pnpm | 10.30.1 | Package manager. |

Install the Stellar CLI binary release:

```bash
curl -sSL \
  https://github.com/stellar/stellar-cli/releases/download/v30.1.0/stellar-cli-30.1.0-x86_64-unknown-linux-gnu.tar.gz \
  | sudo tar -xz -C /usr/local/bin stellar
stellar --version
```

## Clone and install

```bash
git clone https://github.com/Stanza-Lab/stanza-core.git
cd stanza-core
rustup target add wasm32v1-none
pnpm install
```

## Build and test

```bash
pnpm contract:test
pnpm contract:build
```

The wasm output is:

```
contracts/stanza/target/wasm32v1-none/release/stanza_subscriptions.wasm
```

Do not use `cargo build --target wasm32v1-none`; `soroban-sdk` 30 rejects it.
Use `stellar contract build`.

## Checks

Run all checks before a pull request:

```bash
cargo fmt --manifest-path contracts/stanza/Cargo.toml --check
pnpm contract:test
pnpm contract:build
pnpm docs:build
```

`pnpm docs:build` needs `mkdocs` (`pip install -r requirements-docs.txt`).

## Common problems

- **`stellar: command not found`** — install `stellar-cli` 30.1.0 or newer.
- **CLI refuses to build** — check `rustc --version`. Rust 1.91.0 is rejected;
  use 1.92+ or current stable.
- **`can't find crate for core` / missing target** — run
  `rustup target add wasm32v1-none`.
- **Wrong wasm artifact path** — the path is
  `contracts/stanza/target/wasm32v1-none/release/stanza_subscriptions.wasm`.

## Running the app

The web app, SDK, and indexer live in
[stanza-app](https://github.com/Stanza-Lab/stanza-app). See
[Application (stanza-app)](../application.md) for a quick start, environment
variables, and scripts. The full app docs are at
[stanza-lab.github.io/stanza-app](https://stanza-lab.github.io/stanza-app/).
