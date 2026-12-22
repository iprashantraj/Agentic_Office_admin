# 07 · Extend AI Management, subscriptions and operator controls

[Build index](README.md) · [Shared contract](contract-v1.md) · **Admin** · [Previous phase](06-routing.md) · [Next phase](08-safety.md)

**Entry condition** — Policy, queue, task ledger and provider metrics are available through private test APIs. The catalogue and exact financial values remain unapproved.

## Implementation prompt

> Work in `Agentic_Office_admin`. Read `docs/revamp-billingArch/README.md`, `contract-v1.md` in that folder and this entire phase. Extend the existing admin dashboard with AI Management, protected by real API permissions. Reuse Billing & Plans, Compute & Credits, Payments and Audit. Implement the lifecycle behind desktop account tabs, including verified payment, allowance windows, invoices and scheduled changes. Make every operational control traceable and reversible where possible. Work only on the authorised scope of phase 07. Preserve unrelated changes. Use isolated test data and leave production disabled. Report changed paths, commands, evidence and unresolved risks. Do not advance the release or fill in team decisions.

## Current code to inspect

- [`apps/console/src/components/admin/nav.ts`](../../apps/console/src/components/admin/nav.ts) — Existing navigation and permissions.
- [`apps/console/src/app/admin/layout.tsx`](../../apps/console/src/app/admin/layout.tsx) — Console layout.
- [`apps/console/src/app/admin/compute/page.tsx`](../../apps/console/src/app/admin/compute/page.tsx) — Usage groupings and credit controls.
- [`apps/console/src/app/admin/billing/page.tsx`](../../apps/console/src/app/admin/billing/page.tsx) — Plan administration.
- [`apps/console/src/app/admin/payments/page.tsx`](../../apps/console/src/app/admin/payments/page.tsx) — Existing payment review surface.
- [`apps/console/src/app/admin/actions.ts`](../../apps/console/src/app/admin/actions.ts) — Server actions.
- [`apps/console/src/lib/admin-api.ts`](../../apps/console/src/lib/admin-api.ts) — Authenticated console-to-API access.
- [`services/api/src/api/rbac.ts`](../../services/api/src/api/rbac.ts) — Role permissions enforced server-side.
- [`services/api/src/api/payments/service.ts`](../../services/api/src/api/payments/service.ts) — Observation, checkout and customer status mapping.
- [`database/migrations/0018_plans_and_payments.sql`](../../database/migrations/0018_plans_and_payments.sql) — Activation, grant timing and refund behaviour.

## Build instructions

### 1. Build one operational surface

Add a dedicated AI Management entry inside the existing navigation. Reuse current sections, metric cards, filters, tables, audit feed, page states and private server actions. Do not copy unrelated tables or add another login. Use links into the current billing and payments pages.

| View | Information and controls |
| --- | --- |
| Overview | Active and queued roots, success and failure, p95 latency, spend and outstanding liability, remaining limit, alerts and rollout cohort |
| Models & Routing | Stage and mode rules, capabilities, approved endpoint, fallback order, revision diff, validation, publish and rollback |
| API Providers | Health, funding balance and freshness, masking, last key rotation, region, review expiry, approved recharge policy and explicit pause |
| Spending & Limits | Company daily and monthly limits, reserved exposure, account and provider quotas, time and retry bounds, expiring daily extensions, stop actions |
| Usage & Reconciliation | Search by opaque account or task reference, stages, attempts, credits, actual cost, mismatch class, owner, correction history and audit link |
| Rollout | Internal cohort and staged percentages, evidence, incident status, last good revision and manual promotion |

Require a role matrix tested at the API. Analysts get aggregate reads. Support sees a limited receipt reference and can request review. Engineers manage technical routes and isolation within approved scope. Finance manages monetary limits, recharge and verified corrections. Superadmins manage authority and global emergency actions. Add narrowly scoped permissions when existing grants are too broad. Require acting identity, reason, expected revision, impact preview and audit result for changes. Reject unsupported role combinations and direct unauthorised HTTP actions.

### 2. Define subscription timing

A payment webhook establishes an observation. Verify the provider evidence, order, amount, currency and status before the existing controlled settlement step. Duplicate and out-of-order signals cannot grant access twice. Keep the experimental provider in sandbox until independently cleared. Do not activate a real recurring mandate under this phase.

- Activate a new period only after confirmation. Apply upgrades after confirmed payment under the approved catalogue. If proration rules are missing, leave that purchase unavailable.
- Schedule downgrade or cancellation for the current paid end. A failed renewal preserves current paid time. At expiry remove paid access if no confirmed successor exists. Retain access to historic receipts and invoices.
- Use server UTC instants and half-open intervals. Generate one allowance for each due monthly window, including longer prepaid periods if sold. Do not credit an early renewal before its window. Compare against today’s order activation function, which can grant a future period at settlement and multiply annual allowances. Migrate prospectively without regranting prior benefits.
- Preserve separately purchased credit sources. Apply approved expiry and carry rules only. Never convert an unconsumed expired plan grant into paid balance. Link refunds to the original order, invoice and remaining eligible grant. Separate provider funding, customer subscriptions and usage corrections.

### 3. Serve consistent customer facts

Back the Plan, Usage and Invoices projections with the same authoritative reads as the console. Generate a single invoice per verified payment with stable historical billing details. Authorise individual and bulk downloads per owner. Mask private data and keep exports bounded. Show stale provider balances as unknown and never trigger a recharge from a stale display.

## Verification

- [ ] F08 replays an early renewal, annual fixture, cancellation, upgrade, failed renewal and refund. There is one due grant and one invoice per confirmed payment.
- [ ] Test each action as permitted and denied users through both console and direct API. A stale tab cannot overwrite a newer policy.
- [ ] F09 compares the same corrected receipt in Admin and Ultra. F11 checks every export, detail panel and audit record.
- [ ] Exercise an isolated emergency action and confirm the API receives it even with the dashboard closed.

**Test entry points** — In `apps/console` with the pinned dependencies available, run `npx --no-install tsc --noEmit` and `npm test`. From the repository root use `tests/tools/test-api.sh test/admin-console.test.ts test/admin-roles.test.ts test/payments.test.ts test/billing.test.ts`. Extend [the browser check](../../tests/tools/control-plane-browser-check.mjs) using an isolated console.

## Failure and rollback

Disable new mutation controls, restore a known policy revision and preserve history. Do not reverse settled payments by deleting rows. Use reviewed compensating events and leave manual payment review available.

## Handoff to Ultra

Pair with `Agentic_Office_ultra/docs/revamp-billingArch/07-surfaces.md`. Check both surfaces against the same task, invoice and policy revision.

**Done when** — The review includes a screen-to-endpoint map, permission and audit evidence, a subscription timing table and a desktop comparison for a verified order, an expired period and an adjustment.
