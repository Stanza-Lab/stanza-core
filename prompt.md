# Prompts for `Stanza-Lab/stanza-app`

Use these prompts in an agent session that has access to the `stanza-app` repository.

## 1. Remove the separate app docs site

In `Stanza-Lab/stanza-app`, remove the separate docs site so `Stanza-Lab/stanza-core` is the only published docs site for both repositories. Find and remove the app `mkdocs.yml`, the docs build and deploy workflow (for example `.github/workflows/docs.yml`), any `requirements-docs.txt`, and any `docs:serve` / `docs:build` scripts in `package.json`. Update `CONTRIBUTING.md`, `README.md`, and any CI checks that run the app docs build. Keep the app source and code comments intact. Tell me which files you deleted or changed, and remind me to disable GitHub Pages for `Stanza-Lab/stanza-app` in the repository settings.

## 2. Move app docs content into the unified site

In `Stanza-Lab/stanza-app`, list the files under `docs/` and compare them with the app content in `Stanza-Lab/stanza-core/docs/application.md`. For any app docs content that is missing from the `stanza-core` site (for example SDK API details, indexer API reference, environment variables, or app deployment steps), prepare a patch or a ready-to-copy Markdown section for `Stanza-Lab/stanza-core/docs/`. Do not publish the content on a separate site. Show me the proposed file paths and content before changing anything.

## 3. Replace links to the old app docs site

In `Stanza-Lab/stanza-app`, search the whole repository for `stanza-lab.github.io/stanza-app`. Replace each link with the matching page in the unified docs site at `https://stanza-lab.github.io/stanza-core/`, or with a relative link to the correct `stanza-core/docs/` page. If no matching page exists, link to `https://stanza-lab.github.io/stanza-core/application/` and list the missing content for me. Also update `homepage`, `package.json` metadata, README badges, and any environment or deploy docs that mention the old site. Run the normal app checks after the change and show me the diff.

## 4. Verify the repo has no remaining second docs site

In `Stanza-Lab/stanza-app`, check that there is no MkDocs config, no docs deploy workflow, no GitHub Pages deploy job, and no link to `stanza-lab.github.io/stanza-app`. Report any remaining matches with file paths and line numbers. Do not delete anything else without asking me first.
