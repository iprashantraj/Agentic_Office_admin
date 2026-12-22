# 05 · Reserve once and govern dispatch, usage and settlement

[Build index](README.md) · [Shared contract](contract-v1.md) · **Admin** · [Previous phase](04-contracts.md) · [Next phase](06-routing.md)

**Entry condition** — The additive schema and public contract have replay tests. An isolated PostgreSQL instance and a fake provider can inject duplicate or lost responses.

## Implementation prompt

> Work in `Agentic_Office_admin`. Read `docs/revamp-billingArch/README.md`, `contract-v1.md` in that folder and this entire phase. Build the authoritative coordinator for queue admission, task-wide holds, per-attempt company exposure and final settlement. Use atomic database claims, preserve original credit sources and separate execution outcome from billing outcome. Demonstrate the ledger arithmetic under concurrency, cancellation, child calls and an upstream timeout. Work only on the authorised scope of phase 05. Preserve unrelated changes. Use isolated test data and leave production disabled. Report changed paths, commands, evidence and unresolved risks. Do not advance the release or fill in team decisions.

## Current code to inspect

- [`services/api/src/api/sync.ts`](../../services/api/src/api/sync.ts) — Existing request limits, reserve, stream, release and settle flow.
- [`services/api/src/api/inference.ts`](../../services/api/src/api/inference.ts) — Current estimated input, price rounding and streaming usage fallback.
- [`database/migrations/0007_billing.sql`](../../database/migrations/0007_billing.sql) — Functions that reserve, expire, release and settle.
- [`services/api/src/api/billing.ts`](../../services/api/src/api/billing.ts) — Current account read model.
- [`services/api/test/billing.test.ts`](../../services/api/test/billing.test.ts) — Database invariants.
- [`services/api/test/billing-api.test.ts`](../../services/api/test/billing-api.test.ts) — Streaming and API boundary tests.

## Build instructions

### 1. Quote and schedule

Quote from a versioned rate and the approved stage envelope. Include input, context growth, output, paid tools, verification, allowed escalation and recovery. Return an expected range and a hard maximum. Quote generation must not itself incur unapproved inference. Reject unsupported input bounds. Use synthetic rates until the meeting.

Queue without debiting credits. Give active conversational requests first priority, followed by direct edits, multi-agent work, background research and scheduled jobs. Age waiting tasks and rotate accounts so one busy user cannot monopolise the queue. Enforce owner, global, provider and child concurrency across replicas. Keep cancellation responsive even at maximum load. Expire abandoned queue entries without charge.

### 2. Reserve on admission

Claim one ready job. Revalidate account, plan, rate, disclosure, approval, concurrent slots and spend limits. Atomically grant the slot and reserve the full approved amount from the correct pools. If admission fails, return a specific wait or rejection reason and leave no partial hold. One task ID owns the entire budget. Every attempt, including child work, must satisfy this inequality before dispatch.

```text
verified customer use + outstanding customer bounds + next bound <= approved task ceiling
verified provider cost + outstanding provider bounds + next bound <= each active company limit
```

Lock all relevant balances in a stable order. Check model-specific input, tool and output bounds. Unknown costs block dispatch. Reserve company exposure separately from customer credits. Commit once before network I/O. While a call is in flight, no other worker can spend its allocation.

### 3. Expand or stop safely

Before an unaffordable stage, pause the task and release its execution slot. Request an explicit new total with a fresh quote. Only reserve the incremental delta after revision and entitlement checks. A rejected or expired decision stops further attempts. Bound pause duration, cap total tokens, time, iterations, child fan-out and repeated failures. Set cooldowns and surface suspected abuse for review. Keep high failure rates distinct from provider outages.

### 4. Close the root

Block new attempts before cancellation fan-out. Reconcile each attempt with verified usage. Charge verified work including retries, failures, abandoned output and cancelled tasks. Suppress accidental duplicate dispatch charges. Record all provider liability separately. Release undisputed surplus promptly. Keep unknown portions pending for phase 09. Aggregate at full precision and apply the approved rate policy once. Ledger, receipt and current balance change atomically. Maintain historical versions for audit.

### 5. Demonstrate the accounting

Run F03 with 100 test credits. A 30 cap gives 70 available while running. Verified use of 18 releases 12. End at 82 and one receipt. In a separate run start with 16 verified, allow two children to request 10 each against that same 30 ceiling and use independent transactions. At most one child fits. Verify the loser does not reach the provider.

## Verification

- [ ] F01–F05 pass under parallel calls, worker crashes, duplicate finish, stop versus admission and delayed replies. No negative balances or double holds.
- [ ] A dropped final usage frame creates no estimated debit. A zero-usage refusal releases its allocation. A failed tool task with verified use is charged.
- [ ] F08 closes an old period with a pending hold. New funding is never silently taken to pay old usage.
- [ ] A full queue ages low-priority tasks, respects limits across replicas and never consumes credits before admission.

**Test entry points** — From the repository root in an isolated build environment run `tests/tools/test-api.sh test/billing-api.test.ts test/billing.test.ts test/ops.test.ts`. Add database-backed concurrency tests with two independent API processes and a provider call counter. Compare ledger totals and individual rows after each injected failure.

## Failure and rollback

Pause admissions, stop new claims and retain the settlement worker until all holds are settled, released or assigned to review. Do not revert managed tasks to legacy per-request charging.

## Handoff to Ultra

Pair with `Agentic_Office_ultra/docs/revamp-billingArch/05-lifecycle.md`. Replay a cancelled task and a six-call task without duplicate effects.

**Done when** — Evidence includes a balance timeline, per-provider exposure timeline and ledger reconciliation for normal work, ambiguous success, cancellation and concurrent children.
