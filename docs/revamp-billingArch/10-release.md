# 10 · Gate the pilot, observe cost and roll back safely

[Build index](README.md) · [Shared contract](contract-v1.md) · **Admin** · [Previous phase](09-recovery.md) · [Release checklist](README.md#release-evidence)

**Entry condition** — The paired desktop candidate and isolated cloud stack are testable. Commercial inputs, provider approvals and operational thresholds must be signed off before any paid exposure.

## Implementation prompt

> Work in `Agentic_Office_admin`. Read `docs/revamp-billingArch/README.md`, `contract-v1.md` in that folder and this entire phase. Run the launch readiness review for the full managed service. Exercise the twelve safeguards, all three emergency actions, backup recovery and the staged release policy. Collect a candidate scorecard and cost simulation that the team can use to choose plans and models later. Produce a release recommendation with explicit blockers. No live rollout or provider spending is authorised by this document. Work only on the authorised scope of phase 10. Preserve unrelated changes. Use isolated test data and leave production disabled. Report changed paths, commands, evidence and unresolved risks. Do not advance the release or fill in team decisions.

## Current code to inspect

- [`services/api/src/api/ops.ts`](../../services/api/src/api/ops.ts) — Stable flag cohorts and server-side stops.
- [`apps/console/src/app/admin/flags/page.tsx`](../../apps/console/src/app/admin/flags/page.tsx) — Existing operator flag surface.
- [`apps/console/src/app/admin/compute/page.tsx`](../../apps/console/src/app/admin/compute/page.tsx) — Usage visibility for comparisons.
- [`tests/tools/test-api.sh`](../../tests/tools/test-api.sh) — Disposable PostgreSQL test suite.
- [`tests/tools/api-gate-check.sh`](../../tests/tools/api-gate-check.sh) — External API exposure checks.
- [`tests/tools/control-plane-browser-check.mjs`](../../tests/tools/control-plane-browser-check.mjs) — Browser-level console checks.
- [`deploy/compose/api/restore-drill.sh`](../../deploy/compose/api/restore-drill.sh) — Recovery rehearsal baseline.
- [`deploy/scripts/deploy.sh`](../../deploy/scripts/deploy.sh) — Human-operated release and rollback reference.

## Build instructions

### 1. Set objective gates before testing

Record release ID, both repository revisions, database migration head, policy and price revisions, endpoint approvals, expected peak load, minimum valid sample by application, observation interval, latency and error limits, quality floor, reconciliation deadline, acceptable margin floor and recovery objectives. Missing thresholds are blockers for promotion. Treat synthetic values as fixtures only.

### 2. Produce a safeguards register

| Risk | Required exercise | Pass condition |
| --- | --- | --- |
| 1. Runaway spend | Exhaust time, token, iteration, task and company caps | No out-of-budget dispatch. Stops visible and attributable |
| 2. Repeated failures | Simulate abuse and a provider-wide failure independently | Rate limits and cooldowns apply fairly, outage raises an operator incident |
| 3. Missing usage | Remove an upstream report and replay a daily statement | Pending amount resolved or assigned to review without an estimated debit |
| 4. Duplicate calls | Race API replicas, lose an acknowledgement and restart | One intended dispatch per operation unless explicitly recovered. No duplicate charge |
| 5. Background consumption | Mix foreground, scheduled and delegated work | All costs attributable to one permitted root per task |
| 6. Concurrent admission | Race the last eligible balance and execution slot | No overspend, negative balance or double booking |
| 7. Tool quality | Correlate Word, Excel and PowerPoint evidence from Ultra | Saved results meet agreed rubric, no unauthorised edits |
| 8. Processing privacy | Inspect test exports, traces, routing evidence and endpoint agreements | No content leaks. Every active and fallback processor approved |
| 9. Key exposure | Rotate sandbox credentials and inspect all client surfaces | Previous secret rejected and no raw key in logs, UI or export |
| 10. Downtime | Lose an API instance, gateway and provider in separate drills | Bounded degradation, status access and recoverable accounting |
| 11. Margin erosion | Simulate normal, high-use and worst allowed mixes | Approved margin floor holds or the proposed offer is blocked |
| 12. Incorrect charges | Replay verified refunds and disputed undercharges | One linked correction. Manual review required for additional debits. Hard cap respected |

Also run F01–F12 and the three isolated actions from [phase 08](08-safety.md). A dry run must exercise global pause, scoped route isolation and spend freeze independently, including the manual recovery path. Record start time, effective time, attempts after stop and restoration evidence.

### 3. Compare models and economics

Join Ultra’s blinded task rubric to provider evidence by test root ID. Include approved candidates regardless of origin and label the actual hosting endpoint. Compute per-app and per-mode quality, valid tool calls, confirmed success rate, escalation and fallback rate, p50 and p95 latency, cost per successful saved task and cost per active account. Include failed attempts, provider fees and funding overhead separately. Compare like-for-like workload mixes at normal and heavy use. Show gross and net cost assumptions, currency date and margin sensitivity. Team members select routes and commercial inputs after reviewing the evidence.

### 4. Publish safely

Use stable account cohorts shared across devices. Deploy backwards-compatible schema first, then dark API readers and workers, then flagged client and console support. Prove first with an internal account and a narrow foreground route. Promote manually from internal → 5% → 25% → 50% → 100%. Require sufficient representative data, a clean reconciliation interval, a named approver and an audit event for each step.

Automatically stop expansion and roll back to the last eligible policy on a confirmed privacy violation, duplicate debit, unauthorised route, cap breach or critical reliability regression. If the last policy is unsafe, pause entirely. Hold promotion on weak evidence, quality regression, unresolved mismatches, stale funding or a failed restore drill. A rollback cannot clear an emergency action or reopen an old rate for an existing task.

### 5. Preserve a launch record

Keep a signed review summary with cohort, evidence links, incidents, metric deltas, approved change, previous version, rollback owner and next review time. Flag missing approvals or pending team decisions explicitly. Larger-scale direct providers, organisation pools and unattended work need separate cost, recovery, privacy and quality gates.

## Verification

- [ ] Every safeguard has observed evidence, an owner and a failure action. No release based on skipped checks.
- [ ] The baseline, candidate, canary and rolled-back cohort preserve the same billing and approval semantics.
- [ ] F10 recovers authoritative data and completes reconciliation before any new paid dispatch.
- [ ] The admin console exposes the deployed policy revision, current cohort, queue age, pending liability, provider health, unresolved adjustments and stop state.

**Test entry points** — In an isolated build run `tests/tools/test-api.sh`. In `apps/console` with the pinned dependencies available, run `npx --no-install tsc --noEmit` and `npm test`. Run local gateway allowlist, console browser and restore checks. Pair with Ultra’s real-document suite. Report test environment, failed commands and skipped coverage rather than presenting a simulated run as live.

## Failure and rollback

Freeze admissions and provider funding where necessary, revert the rollout target, stop affected routes and drain in-flight accounting. Preserve invoices, task status, cancellation and manual editing. Reconcile after restoration. Require a new reviewed promotion once the fault is fixed.

## Handoff to Ultra

Pair with `Agentic_Office_ultra/docs/revamp-billingArch/10-release.md`. Review evidence together before any cohort promotion.

**Done when** — One release record ties all twelve safeguards and the stop drills to evidence, identifies the precise customer cohort and makes a supported go or hold recommendation. The team retains final model and commercial selection.
