#!/usr/bin/env bash
# Create the stanza-core backlog issues with labels.
# Requires the GitHub CLI (`gh`) and an authenticated session.
set -euo pipefail

REPO="${REPO:-Streams-Hq/stanza-core}"

ensure_label() {
  local name="$1" color="$2" desc="${3:-}"
  gh label create "$name" --repo "$REPO" --color "$color" --description "$desc" --force >/dev/null 2>&1 || true
}

ensure_label "Stellar Wave" "0e8a16" "Stellar Drips Wave contribution"
ensure_label "good first issue" "7057ff" "Good first issue"
ensure_label "complexity: low" "c5def5" "Small change"
ensure_label "complexity: mid" "bfd4f2" "Medium change"
ensure_label "complexity: high" "d4c5f9" "Large change"
ensure_label "contract" "1d76db" "Soroban contract work"
ensure_label "docs" "0075ca" "Documentation"
ensure_label "testing" "fbca04" "Tests and verification"

create_issue() {
  local title="$1" labels="$2" body="$3"
  gh issue create --repo "$REPO" --title "$title" --body "$body" --label "$labels" >/dev/null
  echo "Created: $title"
}

create_issue \
  "contract: return a dedicated error when the allowance is missing" \
  "contract,complexity: mid" \
  "Add a dedicated error for a missing token allowance.

Acceptance criteria:
- Before calling transfer_from, run a best-effort try_allowance check.
- If the allowance is below plan.amount, return InsufficientAllowance.
- Do not break the existing error codes 1-10.
- Update docs/contract-reference.md with the new error code.
- Add a Rust test for a missing and a too-small allowance.
- Note the new error code so stanza-app can map it in CONTRACT_ERRORS."

create_issue \
  "contract: optional plan end date" \
  "contract,complexity: mid" \
  "Let a merchant set an optional plan end date.

Acceptance criteria:
- Add end_time: u64 to Plan; 0 means no end date.
- Reject subscribe and charge after end_time with a dedicated error.
- Keep existing error codes 1-10 stable.
- Update docs/protocol.md and docs/contract-reference.md.
- Add tests for subscribe and charge after expiry.
- Note the ABI change so stanza-app can update its SDK types."

create_issue \
  "contract: expose per-plan revenue and subscriber counters" \
  "contract,complexity: low" \
  "Add a read-only plan_stats(plan_id) -> PlanStats function.

Acceptance criteria:
- Return total_revenue: i128, cycles_charged: u64, and active_subscribers: u32.
- Update counters on subscribe, charge, pause, cancel, and complete.
- Return PlanNotFound for unknown plan ids.
- Update docs/contract-reference.md.
- Add unit tests covering counters after subscribe and charge."

create_issue \
  "contract: property tests for charge accounting" \
  "contract,testing,complexity: high" \
  "Add property-based tests for charge accounting.

Acceptance criteria:
- Generate random amount, period, trial, max_cycles, and timestamps.
- Assert total_paid equals cycles_charged * amount.
- Assert next_charge_at advances by exactly one period per charge.
- Assert the contract token balance stays zero.
- Add the test dependency and document how to run the tests."

create_issue \
  "contract: batch charge helper for keepers" \
  "contract,complexity: mid" \
  "Add charge_many(sub_ids: Vec<u64>, cap: u32) for keepers.

Acceptance criteria:
- Charge at most one cycle per subscription per call.
- Stop after cap subscriptions are processed.
- Skip subscriptions that are not due without reverting the batch.
- Emit the normal Charged event for each successful charge.
- Add tests for mixed due/not-due batches and cap limits.
- Update docs/contract-reference.md."

create_issue \
  "contract: event-payload assertions for every #[contractevent] type" \
  "contract,testing,complexity: low" \
  "Assert event topics and payloads for every contract event.

Acceptance criteria:
- Cover plan_new, sub_new, charged, paused, resumed, canceled, plan_act.
- Assert the topic and every body field for each event.
- Keep the tests deterministic.
- Run with pnpm contract:test."

create_issue \
  "contract: attach the release wasm to tagged releases" \
  "contract,complexity: low" \
  "Attach the built wasm to tagged GitHub releases.

Acceptance criteria:
- Add a workflow triggered by v* tags.
- Build with stellar contract build on stellar-cli 30.1.0.
- Attach stanza_subscriptions.wasm and its sha256 to the release.
- Document the release process."

create_issue \
  "docs: sequence diagrams for publish, subscribe, charge, cancel" \
  "docs,complexity: low" \
  "Add sequence diagrams to the protocol docs.

Acceptance criteria:
- Cover publish, subscribe, charge, and cancel.
- Include the token contract and the allowance step.
- Render correctly with MkDocs Material."

create_issue \
  "docs: 3-minute walkthrough video and README GIF" \
  "docs,complexity: mid" \
  "Create a short walkthrough video and a README GIF.

Acceptance criteria:
- Show create_plan, approve, subscribe, and charge on testnet.
- Keep the video under 3 minutes.
- Add a README GIF that shows the cycle settling.
- Link the video from docs/index.md."

create_issue \
  "testing: end-to-end flow against a local Soroban network" \
  "testing,complexity: high" \
  "Run an end-to-end test against a local Soroban network.

Acceptance criteria:
- Start a local network with the stellar network container or local network command.
- Deploy the built wasm.
- Run create_plan, approve, subscribe, and charge via the CLI.
- Assert cycles_charged = 1 and total_paid = plan amount.
- Document how to run the test."

create_issue \
  "testing: scheduled testnet smoke test" \
  "testing,complexity: mid" \
  "Add a scheduled testnet smoke test.

Acceptance criteria:
- Run on a schedule and on workflow_dispatch.
- Build the wasm.
- Deploy with a throwaway key.
- Run create_plan, approve, subscribe, and charge via the CLI.
- Compare the built wasm sha256 with deployments/testnet.json.
- Fail the job on any mismatch or failed transaction."
