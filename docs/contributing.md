# Contributing

See [CONTRIBUTING.md](https://github.com/Stanza-Lab/stanza-core/blob/main/CONTRIBUTING.md)
for the full guide.

## Short version

1. Pick an issue from
   [Stanza-Lab/stanza-core/issues](https://github.com/Stanza-Lab/stanza-core/issues).
2. Create a branch and make a focused change.
3. Run the checks.
4. Open a pull request with a Conventional Commit title, scoped `contract` or
   `docs`.

## Labels

We use Stellar Wave, `good first issue`, `complexity: low`, `complexity: mid`,
`complexity: high`, `contract`, `docs`, and `testing`.

## House rules

- Rust stable 1.92+ and `stellar-cli` 30.1.0+.
- No floats.
- Follow checks-effects-interactions.
- Use checked arithmetic.
- Never custody funds.
- Add tests for failure paths.
- Update `docs/contract-reference.md` when the ABI changes.

## Application (stanza-app)

TypeScript, SDK, indexer, web app, and app-guide changes belong in
[Stanza-Lab/stanza-app](https://github.com/Stanza-Lab/stanza-app).

- Node.js 20+ and pnpm 10.30.1. No Rust toolchain is needed for app work.
- Run the checks for what you touched:
  `pnpm --filter @stanza/sdk test`,
  `pnpm --filter @stanza/indexer build`,
  `pnpm --filter @stanza/web build`.
- Use `bigint` for token amounts, route contract calls through `@stanza/sdk`,
  and keep Soroban RPC fallbacks for reads.
- Update the matching page in this docs site when app behavior changes.

## Security

Read [SECURITY.md](https://github.com/Stanza-Lab/stanza-core/blob/main/SECURITY.md)
before reporting a vulnerability. Use GitHub Security Advisories, not a public
issue.
