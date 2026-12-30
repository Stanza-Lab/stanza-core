# Change summary

I made the Stanza docs site in `stanza-core` the single documentation site for both `stanza-core` and `stanza-app`. I removed the separate app docs site link from the MkDocs nav, the README, and all docs pages. I updated the app overview, introduction, local setup, and deployment pages so they point to pages in this site instead of the old app site. I also removed the app-only docs build commands from the app overview. The docs build passes with `pnpm docs:build` (`mkdocs build --strict`), and the change is pushed to `main` as commit `0ae9dad`.
