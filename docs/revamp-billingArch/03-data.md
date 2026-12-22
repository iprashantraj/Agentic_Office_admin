# 03 · Extend PostgreSQL for tasks, reservations and provider evidence

[Build index](README.md) · [Shared contract](contract-v1.md) · **Admin** · [Previous phase](02-services.md) · [Next phase](04-contracts.md)

**Entry condition** — The service boundary, principal and attempt model from phases 01–02 are stable. Use a disposable database with representative synthetic historical records.

## Implementation prompt

> Work in `Agentic_Office_admin`. Read `docs/revamp-billingArch/README.md`, `contract-v1.md` in that folder and this entire phase. Design additive PostgreSQL migrations, application permissions, indexes and transaction boundaries for one root reservation with many attempts. Reuse the existing ledger, invoices and usage facts. Demonstrate how an interrupted multi-agent task can be recovered at a period boundary without a second charge or a lost hold. Work only on the authorised scope of phase 03. Preserve unrelated changes. Use isolated test data and leave production disabled. Report changed paths, commands, evidence and unresolved risks. Do not advance the release or fill in team decisions.

## Current code to inspect

- [`database/migrations/0007_billing.sql`](../../database/migrations/0007_billing.sql) — Reserve, release, settle, expire and user-level locking procedures.
- [`database/migrations/0018_plans_and_payments.sql`](../../database/migrations/0018_plans_and_payments.sql) — Period, invoice, order and grant idempotency.
- [`database/migrate.ts`](../../database/migrate.ts) — Migration discovery and execution.
- [`database/SCHEMA.md`](../../database/SCHEMA.md) — Current data dictionary.
- [`database/tools/schema-doc.ts`](../../database/tools/schema-doc.ts) — Schema documentation generator and check.
- [`services/api/src/api/billing.ts`](../../services/api/src/api/billing.ts) — Existing read models and numeric conversions.

## Build instructions

### 1. Audit before altering constraints

Inspect uniqueness of reservations and usage rows, the active PostgreSQL roles, expiry sweep, row-level security, permitted functions and security-definer search paths. Record why calling the existing single-request settle function once per child would close the parent too early. Choose the next free migration number at implementation time. Preserve old migrations and settled history.

### 2. Add the missing relationships

These are proposed logical records. Prefer extending a compatible existing relation over creating a competing ledger.

| Record | Keys and constraints to demonstrate |
| --- | --- |
| Task, quote and consent | Unique owner plus client task ID, versioned cap and signed-in owner, quote expiry, mode, policy, rate, disclosure and period |
| Task stage and operation | Parent and child share root. Unique root plus operation. Deduplicate the same operation across stage retries |
| Attempt and evidence | Unique operation plus attempt number, immutable outbound identity, unique provider plus provider request reference where present, units, amount, currency and evidence source |
| Hold allocation | One root reservation, linked funding grants, committed, pending and available-to-dispatch portions, original expiries |
| Spend window and queue | Bucket owner, start, end, currency, consumed and outstanding money. Queue index on readiness, priority and age. Expiring worker claims with fencing revision |
| Policy catalogue | Immutable rate, endpoint, route and disclosure revisions. Keep references to secret versions only |
| Receipt and reconciliation | One receipt per task with monotone revisions, append-only linked adjustments, unique external event, indexed outstanding cases |
| Period grant and invoice | Unique source order, due window and allowance type. One invoice per settled payment. Preserve separate payment and provider-funding records |

### 3. Make transactions safe

Serialize account admission using the same account lock across old and new writes. Define a deterministic order for locking shared budgets, owners, tasks and attempt rows for every operation. Use atomic conditional updates and retry transaction conflicts without replaying provider I/O. Commit the attempt claim before sending. An expired worker lease cannot authorise a second physical request with an unknown outcome.

Preserve ledger conservation through reservation, usage, release and correction. Allocate to real funding sources before execution. Reconcile the generic expiry sweep with pending task holds so it cannot release money underneath an in-flight task. Keep total settlement under the root cap. Never sum attempt records and settled historical aggregates as two revenue sources. Use exact types for money and fractional pricing.

### 4. Migrate safely

Deploy additive schema before writers, backfill only defensible legacy relationships and label historical single-call records explicitly. Compare old and new read projections by account and pool. Add indexes for account history, unresolved attempts, due grants and receipt lookup. Apply least-privilege grants, revoke broad function execute access and confirm a foreign tenant cannot read or mutate any record.

## Verification

- [ ] F01 concurrent admission and F02 same-key submission use independent connections. Only one permitted mutation and one provider claim occur.
- [ ] F08 holds across renewal and expiry preserve old allocation provenance. Refunds never mint an extra allowance.
- [ ] Crash between journal publication and acknowledgement. Recovery emits a single effect. Cross-owner reads, writes and joins are denied.
- [ ] Run migrations from empty and populated baselines. Confirm old balances, invoices and ledger totals before and after rollout.

**Test entry points** — Use `tests/tools/test-api.sh test/billing.test.ts test/billing-api.test.ts test/payments.test.ts`. Regenerate the data dictionary with the repository tool against the test database and check it with `node database/tools/schema-doc.ts --check`. Add worker race and restore fixtures to the API suite.

## Failure and rollback

Disable task writers and drain the worker. Restore the prior compatible reader while retaining new rows and their audit trail. Repair with a forward migration after reconciliation. Never drop outstanding reservations or restore a stale payment database over current funds.

## Handoff to Ultra

Pair with `Agentic_Office_ultra/docs/revamp-billingArch/03-data.md`. Resume a task after restart with one owner and one original allowance.

**Done when** — Supply a relationship diagram, privilege matrix, migration diff, index plan for hot queries and invariant test results showing no double counting.
