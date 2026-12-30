# Contributing to Stanza Core

Stanza is in the Stellar Drips Wave program. Contributions are welcome.

## Ways to contribute

- Contract changes in `contracts/stanza`
- Tests and failure-path coverage
- Documentation in `docs/`
- Code review
- Bug reports and issue triage

## Pick an issue

Look at [Streams-Hq/stanza-core/issues](https://github.com/Streams-Hq/stanza-core/issues).
Issues carry Wave labels and a complexity label.

## Setup

```bash
git clone https://github.com/Streams-Hq/stanza-core.git
cd stanza-core
pnpm install
rustup target add wasm32v1-none
```

Install `stellar-cli` 30.1.0 or newer. See
[docs/developers/local-setup.md](docs/developers/local-setup.md).

## Branches and commits

- Branch from `main`.
- Use Conventional Commits. Scope with `contract` or `docs`, for example
  `feat(contract): add plan end date`.
- Keep one logical change per pull request.

## Checks

| Check | Command |
| --- | --- |
| Contract tests | `pnpm contract:test` |
| Formatting | `cargo fmt --manifest-path contracts/stanza/Cargo.toml --check` |
| Wasm build | `pnpm contract:build` |
| Docs build | `pnpm docs:build` |

All checks must pass before merge. CI runs the contract and docs jobs.

## Contract rules

- The contract is immutable once deployed. Do not add admin or upgrade paths.
- Follow checks-effects-interactions.
- Use checked arithmetic. No floats.
- Never custody funds. The contract must always have a zero token balance.
- Add tests for failure paths, not only success paths.
- On any ABI change (error codes, event names, field names, function
  signatures), update `docs/contract-reference.md` and note it in the pull
  request so the matching `stanza-app` change can be opened.

## Review and merge

- A maintainer reviews each pull request.
- Merges are squash-only.
- Delete the branch after merge.

## Security

Do not open a public issue for a vulnerability. Follow
[SECURITY.md](SECURITY.md).

## App contributions

TypeScript, SDK, indexer, and web app work lives in
[stanza-app](https://github.com/Streams-Hq/stanza-app). Open those pull
requests there.
