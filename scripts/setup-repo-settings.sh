#!/usr/bin/env bash
# Configure GitHub repository settings for stanza-core.
# Requires the GitHub CLI (`gh`) with admin access.
set -euo pipefail

REPO="${REPO:-Stanza-Lab/stanza-core}"

echo "Configuring $REPO ..."

# Labels
for spec in \
  "Stellar Wave|0e8a16|Stellar Drips Wave contribution" \
  "good first issue|7057ff|Good first issue" \
  "complexity: low|c5def5|Small change" \
  "complexity: mid|bfd4f2|Medium change" \
  "complexity: high|d4c5f9|Large change" \
  "contract|1d76db|Soroban contract work" \
  "testing|fbca04|Tests and verification" \
  "docs|0075ca|Documentation"; do
  IFS='|' read -r name color desc <<<"$spec"
  gh label create "$name" --repo "$REPO" --color "$color" --description "$desc" --force >/dev/null 2>&1 || true
done

# Merge and repo settings
gh repo edit "$REPO" \
  --enable-squash-merge \
  --enable-auto-merge \
  --delete-branch-on-merge

gh api -X PATCH "repos/$REPO" \
  -f has_discussions=true \
  -f allow_merge_commit=false \
  -f allow_rebase_merge=false \
  -f allow_squash_merge=true >/dev/null

# Branch protection for main
gh api -X PUT "repos/$REPO/branches/main/protection" \
  -H "Accept: application/vnd.github+json" \
  --input - >/dev/null <<'JSON'
{
  "required_status_checks": {
    "strict": true,
    "contexts": [
      "Soroban contract (fmt, test, wasm)",
      "Documentation build"
    ]
  },
  "enforce_admins": false,
  "required_pull_request_reviews": null,
  "restrictions": null
}
JSON

# Enable GitHub Pages with workflow builds
gh api -X POST "repos/$REPO/pages" \
  -f 'build_type=workflow' >/dev/null 2>&1 || \
gh api -X PUT "repos/$REPO/pages" \
  -f 'build_type=workflow' >/dev/null 2>&1 || true

echo "Done."
echo "Manual steps remaining:"
echo "  1. Check Pages is enabled with source GitHub Actions:"
echo "     https://github.com/$REPO/settings/pages"
echo "  2. After the docs workflow runs, open https://stanza-lab.github.io/stanza-core/"
echo "  3. Confirm branch protection required checks match the CI job names."
