# Protocol

## Plan fields

| Field | Type | Meaning |
| --- | --- | --- |
| `id` | `u64` | Plan id, assigned in order from `0`. |
| `merchant` | `Address` | Merchant that receives every charge. |
| `token` | `Address` | SEP-41 token contract (a SAC or any Soroban token). |
| `amount` | `i128` | Amount pulled per cycle, in the token's base unit. Must be > 0. |
| `period` | `u64` | Cycle length in seconds. Must be > 0. |
| `trial_period` | `u64` | Seconds billed at zero cost before the first charge. |
| `max_cycles` | `u32` | Hard cap on paid cycles. `0` means no cap. |
| `active` | `bool` | Merchants can retire a plan; existing subscriptions stop billing. |

## Subscription fields

| Field | Type | Meaning |
| --- | --- | --- |
| `id` | `u64` | Subscription id, assigned in order from `0`. |
| `plan_id` | `u64` | Plan the subscriber joined. |
| `subscriber` | `Address` | Subscriber wallet. |
| `started_at` | `u64` | Ledger timestamp at `subscribe`. |
| `next_charge_at` | `u64` | Timestamp of the next billable cycle. |
| `cycles_charged` | `u32` | Paid cycles charged so far. |
| `total_paid` | `i128` | Total amount pulled so far. |
| `status` | `SubStatus` | `Active`, `Paused`, `Canceled`, or `Completed`. |

## Status machine

```
                 pause                    resume
   Active ─────────────────▶ Paused ─────────────────▶ Active
     │                        │
     │ cancel                 │ cancel
     ▼                        ▼
  Canceled ◀──────────────────┘

   Active ── charge reaches max_cycles ──▶ Completed
```

- `Active`: billable when due.
- `Paused`: no charges. `resume` sets `next_charge_at` to one full period from
  the resume time, so paused time is never billed.
- `Canceled`: permanent. `cancel` returns `SubNotActive` if already canceled.
- `Completed`: the plan's `max_cycles` was reached. No more charges.

## Charge rule

```
charge(sub_id):
  sub  = load_sub(sub_id)
  plan = load_plan(sub.plan_id)
  require sub.status == Active            else SubNotActive
  require plan.active                     else PlanInactive
  require plan.max_cycles == 0 or
          sub.cycles_charged < max_cycles else CycleLimitReached
  require now >= sub.next_charge_at       else NotDue

  effects first:
    cycles_charged += 1
    total_paid     += plan.amount
    next_charge_at += plan.period
    if max_cycles != 0 and cycles_charged >= max_cycles:
      status = Completed
    store sub

  interaction:
    token.transfer_from(contract, subscriber, merchant, plan.amount)
```

The contract writes state before it calls the token contract (checks-effects-
interactions). If the transfer fails, the whole transaction reverts.

## Backlog behavior

`charge` bills **exactly one** cycle per call. If several periods elapse without
a charge, the backlog is drained one call at a time. `cycles_due` reports how
many cycles are billable right now, including backlog, capped by `max_cycles`.
A keeper loop can call `charge` until `cycles_due` returns `0`.

## Worked example: 1 XLM / 30 days

- Token: XLM SAC `CDLZFC3SYJYDZT7K67VZ75HPJVIEUVNIXF47ZG2FB2RMQQVU2HHGCYSC`.
- Amount: `10_000_000` stroops (1 XLM).
- Period: `2_592_000` seconds (30 days).
- Trial: `0`. Max cycles: `12`.

1. Merchant calls `create_plan` -> plan #0.
2. Subscriber calls `approve` for `30_000_000` (3 cycles) and `subscribe` ->
   subscription #0. `next_charge_at` equals `started_at`.
3. Anyone calls `charge` -> `cycles_charged = 1`, `total_paid = 10_000_000`,
   `next_charge_at = started_at + 2_592_000`, status `Active`.
4. After 12 charges, status becomes `Completed` and further charges fail.

## Invariants

The 15 Rust unit tests in `contracts/stanza/src/test.rs` assert:

- The contract token balance is always zero.
- A charge moves exactly one cycle's price to the merchant.
- A charge fails before `next_charge_at`.
- A charge fails after the cycle cap, on a paused/canceled/completed
  subscription, or on a retired plan.
- A missing allowance makes the charge fail.
- Paused time is not billed.
- Unknown ids return `PlanNotFound` or `SubNotFound`.

## Trust and failure modes

| Concern | Behavior |
| --- | --- |
| Custody | The contract never holds funds. |
| Merchant access | Merchant can only create plans and set plan active state. |
| Subscriber access | Subscriber controls pause, resume, and cancel. |
| Charging | Permissionless by design; the contract can only use the approved allowance. |
| Early charge | Rejected with `NotDue`. |
| Charge past cap | Rejected with `CycleLimitReached` or subscription is `Completed`. |
| Retired plan | New subscriptions and charges fail with `PlanInactive`. |
| Missing allowance | Token `transfer_from` fails; no state change lands. |
| Admin/upgrade | None. The contract is immutable. |

## Errors

| Code | Name | Meaning |
| --- | --- | --- |
| 1 | `PlanNotFound` | No plan with that id. |
| 2 | `SubNotFound` | No subscription with that id. |
| 3 | `InvalidAmount` | Plan amount is <= 0. |
| 4 | `InvalidPeriod` | Plan period is 0. |
| 5 | `PlanInactive` | Plan is retired. |
| 6 | `SubNotActive` | Subscription is not in the required status. |
| 7 | `NotDue` | Current time is before `next_charge_at`. |
| 8 | `CycleLimitReached` | Plan cycle cap is reached. |
| 9 | `MathOverflow` | Checked arithmetic overflow. |
| 10 | `NotSubscriber` | Reserved for subscriber-only checks. |
