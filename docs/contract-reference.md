# Contract reference

Contract crate: `stanza-subscriptions` at `contracts/stanza`.
Network: Stellar testnet (Test SDF Network ; September 2015).
Deployed contract:
`CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM`.

The contract is immutable once deployed. It has no admin, owner, pause, or
upgrade function.

## Storage

| Key | Storage | Type | Notes |
| --- | --- | --- | --- |
| `NextPlanId` | Instance | `u64` | Next plan id. Starts at 0. |
| `NextSubId` | Instance | `u64` | Next subscription id. Starts at 0. |
| `Plan(u64)` | Persistent | `Plan` | Plan record. |
| `Sub(u64)` | Persistent | `Subscription` | Subscription record. |
| `MerchantPlans(Address)` | Persistent | `Vec<u64>` | Plan ids created by a merchant. |
| `SubscriberSubs(Address)` | Persistent | `Vec<u64>` | Subscription ids for a subscriber. |
| `PlanSubs(u64)` | Persistent | `Vec<u64>` | Subscription ids for a plan. |

Persistent entries extend TTL on every read and write: threshold 30 days
(`518_400` ledgers at ~5s per ledger), extension 120 days (`2_073_600` ledgers).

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

## Events

Each event is emitted with the `#[contractevent]` macro and has a single fixed
topic. The event body is a map with the struct fields.

| Topic | Struct | Body fields |
| --- | --- | --- |
| `plan_new` | `PlanCreated` | `plan_id`, `merchant`, `token`, `amount`, `period`, `trial_period`, `max_cycles` |
| `sub_new` | `Subscribed` | `sub_id`, `plan_id`, `subscriber`, `next_charge_at` |
| `charged` | `Charged` | `sub_id`, `plan_id`, `subscriber`, `merchant`, `amount`, `cycles_charged`, `next_charge_at`, `total_paid` |
| `paused` | `SubscriptionPaused` | `sub_id`, `plan_id`, `subscriber`, `status`, `next_charge_at` |
| `resumed` | `SubscriptionResumed` | `sub_id`, `plan_id`, `subscriber`, `status`, `next_charge_at` |
| `canceled` | `SubscriptionCanceled` | `sub_id`, `plan_id`, `subscriber`, `status`, `next_charge_at` |
| `plan_act` | `PlanStatusChanged` | `plan_id`, `merchant`, `active` |

The app mirrors these names in `packages/sdk/src/types.ts` and
`packages/sdk/src/events.ts` in [stanza-app](https://github.com/Stanza-Lab/stanza-app).

## Functions

### `create_plan`

```rust
create_plan(
    env: Env,
    merchant: Address,
    token: Address,
    amount: i128,
    period: u64,
    trial_period: u64,
    max_cycles: u32,
) -> Result<u64, Error>
```

Requires `merchant` auth. Rejects `amount <= 0` with `InvalidAmount` and
`period == 0` with `InvalidPeriod`. Stores the plan as active, assigns the next
plan id, appends to `MerchantPlans`, and emits `plan_new`.

### `set_plan_active`

```rust
set_plan_active(env: Env, plan_id: u64, active: bool) -> Result<(), Error>
```

Requires the plan merchant's auth. Returns `PlanNotFound` if missing. Emits
`plan_act`.

### `subscribe`

```rust
subscribe(env: Env, subscriber: Address, plan_id: u64) -> Result<u64, Error>
```

Requires `subscriber` auth. Returns `PlanNotFound` or `PlanInactive`. Creates an
active subscription with `next_charge_at = now + trial_period`, appends to
`SubscriberSubs` and `PlanSubs`, and emits `sub_new`.

### `charge`

```rust
charge(env: Env, sub_id: u64) -> Result<(), Error>
```

Permissionless. Returns `SubNotFound`, `PlanNotFound`, `SubNotActive`,
`PlanInactive`, `CycleLimitReached`, `NotDue`, or `MathOverflow`. Writes state
first (cycles, total paid, next charge time, completed status on cap), then
calls `transfer_from(contract, subscriber, merchant, plan.amount)` on the plan
token. Emits `charged`.

### `pause`

```rust
pause(env: Env, sub_id: u64) -> Result<(), Error>
```

Requires subscriber auth. Requires status `Active`, else `SubNotActive`. Sets
status `Paused` and emits `paused`.

### `resume`

```rust
resume(env: Env, sub_id: u64) -> Result<(), Error>
```

Requires subscriber auth. Requires status `Paused`, else `SubNotActive`. Sets
status `Active` and `next_charge_at = now + plan.period`. Emits `resumed`.

### `cancel`

```rust
cancel(env: Env, sub_id: u64) -> Result<(), Error>
```

Requires subscriber auth. Returns `SubNotActive` if already canceled. Sets
status `Canceled` and emits `canceled`. No refund is needed because the contract
never held funds.

### Reads

| Function | Returns |
| --- | --- |
| `get_plan(plan_id)` | `Result<Plan, Error>` |
| `get_subscription(sub_id)` | `Result<Subscription, Error>` |
| `is_due(sub_id)` | `Result<bool, Error>` |
| `cycles_due(sub_id)` | `Result<u32, Error>` |
| `plan_count()` | `u64` |
| `subscription_count()` | `u64` |
| `plans_of(merchant)` | `Vec<u64>` |
| `subs_of(subscriber)` | `Vec<u64>` |
| `subs_of_plan(plan_id)` | `Vec<u64>` |

## CLI examples

```bash
export CONTRACT=CCU46KKVJ5DS4V4XUEMZBY4S2W5YUTMIE7JIUAQ3DJGMYRYIII6C35VM
XLM=CDLZFC3SYJYDZT7K67VZ75HPJVIEUVNIXF47ZG2FB2RMQQVU2HHGCYSC

stellar contract invoke --id $CONTRACT --source stanza-merchant --network testnet -- \
  create_plan --merchant "$M" --token $XLM --amount 10000000 --period 2592000 \
  --trial_period 0 --max_cycles 12

stellar contract invoke --id $XLM --source stanza-subscriber --network testnet -- \
  approve --from "$S" --spender $CONTRACT --amount 30000000 \
  --live_until_ledger 7039575

stellar contract invoke --id $CONTRACT --source stanza-subscriber --network testnet -- \
  subscribe --subscriber "$S" --plan_id 0

stellar contract invoke --id $CONTRACT --source stanza-merchant --network testnet -- \
  charge --sub_id 0

stellar contract invoke --id $CONTRACT --source-account stanza-merchant --network testnet -- \
  get_subscription --sub_id 0
```

## Invariants

- `balance(contract) == 0` at all times. Funds move directly from subscriber to
  merchant.
- One `charge` moves exactly one cycle's price.
- The contract never charges before `next_charge_at`, past `max_cycles`, on a
  non-active subscription, or on a retired plan.
