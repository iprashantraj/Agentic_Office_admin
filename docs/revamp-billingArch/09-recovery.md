# 09 · Reconcile provider bills, resolve gaps and restore service

[Build index](README.md) · [Shared contract](contract-v1.md) · **Admin** · [Previous phase](08-safety.md) · [Next phase](10-release.md)

**Entry condition** — Task journal, independent provider cost records, dated allowance sources, receipts and audit controls exist. Simulate delayed provider evidence in a disposable environment.

## Implementation prompt

> Work in `Agentic_Office_admin`. Read `docs/revamp-billingArch/README.md`, `contract-v1.md` in that folder and this entire phase. Build a hybrid reconciliation worker and an operator review queue. Resolve uncertain attempts, compare billed usage against provider evidence daily, auto-correct proven customer overcharges once and demonstrate a database recovery without replaying paid calls. Keep customer credit adjustments, payment refunds and provider funding separate. Work only on the authorised scope of phase 09. Preserve unrelated changes. Use isolated test data and leave production disabled. Report changed paths, commands, evidence and unresolved risks. Do not advance the release or fill in team decisions.

## Current code to inspect

- [`services/api/src/api/inference.ts`](../../services/api/src/api/inference.ts) — Existing stream usage extraction and estimates.
- [`services/api/src/api/sync.ts`](../../services/api/src/api/sync.ts) — Current stream interruption, settlement and release paths.
- [`services/api/src/api/admin-console.ts`](../../services/api/src/api/admin-console.ts) — Usage summaries and administrative reads.
- [`services/api/src/api/payments/admin.ts`](../../services/api/src/api/payments/admin.ts) — Existing reviewed order settlement and refund controls.
- [`services/api/src/api/audit-entity.ts`](../../services/api/src/api/audit-entity.ts) — Audit entity relationships.
- [`deploy/compose/api/backup.sh`](../../deploy/compose/api/backup.sh) — Logical and base backup plan.
- [`deploy/compose/api/restore-drill.sh`](../../deploy/compose/api/restore-drill.sh) — Existing isolated WAL replay and basic restore check.

## Build instructions

### 1. Establish three independent totals

Compare physical provider usage and money, customer credit ledger and reservation movements, and cash movements for provider recharges or subscriptions. Separate provider fees, discounts, taxes and currency conversion from model usage. Never derive a customer debit by dividing a provider invoice by the number of users. Keep a versioned source and accounting window for every comparison.

### 2. Reconcile in two passes

Run a bounded follow-up for ambiguous stream completion and a daily comparison after the provider reporting window closes. Recheck overlapping prior windows for late records. Store the last successful cursor, import digest, safe evidence reference, event time, retrieval time and currency. Associate evidence using provider account, generation reference and attempt ID. Treat uncertain matches as exceptions. A daily aggregate alone cannot prove an individual charge.

| Difference | Automated response | Operator follow-up |
| --- | --- | --- |
| Verified usage equals recorded units | Finalise held portion and release unused allocation | Sample audit |
| Same provider event delivered twice | Deduplicate import | Investigate recurring transport duplication |
| Proven duplicate customer debit or overcharge | Append one compensating credit linked to the original debit | Review cause and notify using the revised receipt |
| Provider cost exceeds estimate | Record company variance, preserve authorised customer cap | Review price and route before admitting more work |
| Missing usage or disputed attribution | Keep disputed portion pending for a finite reviewed interval | Release unresolved customer funds at timeout, retain company exposure for investigation |
| Potential undercharge | No automatic additional charge | Review verified evidence, authority, prior release and cap. Absorb unsupported amounts |
| Subscription payment or funding mismatch | Freeze the affected operation | Reconcile against independent payment evidence through the corresponding workflow |

### 3. Persist review decisions

Give each exception owner, severity, evidence pointers, age, deadline, next action, resolution reason and audit ID. Require unique correction keys, current revision and authorised role. Preserve original ledger rows. Keep receipt revision and compensating transaction atomic. Use opaque customer references only. Alert on stale imports, unmatched exposure, repeated provider anomalies, settled payments without invoices and open holds beyond their deadlines. Publish counts and oldest age on the existing dashboard.

### 4. Rehearse disaster recovery

In a scratch environment restore a synthetic base backup and archived WAL. Verify balances by pool, active grants, due periods, unclosed holds, attempt claim uniqueness, payment and invoice links, policy versions and reconciliation cursors. Simulate recovery to a point before the final external acknowledgement. Fence old workers, block new dispatch and funding, compare external evidence and resolve unknown sends before restoring availability. Record achieved recovery point and elapsed recovery time against approved operations objectives. A database accepting connections alone is insufficient proof.

### 5. Work a discrepancy

For a synthetic provider total of 4.00 and a recorded 3.50 in the same currency, classify 0.50 as unexplained exposure. Trace the missing verification attempt. Reimport the matching evidence twice. Expect one provider adjustment. Recompute the user charge only under the pinned customer policy, duplicate controls and cap. A money variance alone never triggers extra credit consumption.

## Verification

- [ ] F04 handles a lost usage frame, duplicate final event, late provider record and a record that never arrives. No estimate becomes a customer charge.
- [ ] F09 repeats the same daily import and manual resolution concurrently. Exactly one correction or review remains.
- [ ] F08 simulates an expired original source, early renewal and older refund. No excess balance is granted.
- [ ] F10 restores a backup with a pending operation and a paid invoice. No provider redispatch or duplicate payment results.
- [ ] Force a worker crash mid-batch. Re-run from the checkpoint and compare both account totals and record counts.

**Test entry points** — Use `tests/tools/test-api.sh test/billing.test.ts test/billing-api.test.ts test/payments.test.ts test/admin-console.test.ts`. Add synthetic statement imports, replay cases and reconciliation worker integration tests. Rehearse restore on scratch volumes only.

## Failure and rollback

Stop automatic adjustment writes while keeping read-only imports and queue monitoring available. Preserve evidence and pending balances. Use audited compensating entries for any incorrect adjustment. Never rewind a financial ledger to hide a variance.

## Handoff to Ultra

Pair with `Agentic_Office_ultra/docs/revamp-billingArch/09-recovery.md`. Simulate a lost final event and issue one visible correction.

**Done when** — Provide daily matched and unmatched totals, recovery point and duration, example case history, duplicate suppression proof and the corresponding revised desktop receipt.
