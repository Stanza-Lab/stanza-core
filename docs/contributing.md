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

## Security

Read [SECURITY.md](https://github.com/Stanza-Lab/stanza-core/blob/main/SECURITY.md)
before reporting a vulnerability. Use GitHub Security Advisories, not a public
issue.
