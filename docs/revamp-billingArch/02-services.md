# 02 · Build policy, admission and billing services behind the existing API

[Build index](README.md) · [Shared contract](contract-v1.md) · **Admin** · [Previous phase](01-architecture.md) · [Next phase](03-data.md)

**Entry condition** — Phase 01 ownership approved. Define interfaces against in-memory doubles while the persistence phase is pending.

## Implementation prompt

> Work in `Agentic_Office_admin`. Read `docs/revamp-billingArch/README.md`, `contract-v1.md` in that folder and this entire phase. Introduce explicit managed-session, entitlement, quote, admission, dispatch and settlement boundaries inside the existing server. Show how an authenticated principal reaches each one and how every unauthorised path fails before incurring cost. Keep APIs testable without network calls and leave all production flags disabled. Work only on the authorised scope of phase 02. Preserve unrelated changes. Use isolated test data and leave production disabled. Report changed paths, commands, evidence and unresolved risks. Do not advance the release or fill in team decisions.

## Current code to inspect

- [`services/api/src/api/main.ts`](../../services/api/src/api/main.ts) — Dependency injection for API handlers and upstream transports.
- [`services/api/src/api/sync.ts`](../../services/api/src/api/sync.ts) — Authentication, user-scoped transactions, API keys and route dispatch.
- [`services/api/src/api/billing.ts`](../../services/api/src/api/billing.ts) — Existing entitlement and balance reads.
- [`services/api/src/api/ops.ts`](../../services/api/src/api/ops.ts) — Cohorts, plan targeting and server-side kill switch.
- [`services/api/src/api/ratelimit.ts`](../../services/api/src/api/ratelimit.ts) — Current rate limits to assess for multi-instance enforcement.
- [`services/api/src/api/rbac.ts`](../../services/api/src/api/rbac.ts) — Role and permission definitions.
- [`services/gateway/api-gate.conf`](../../services/gateway/api-gate.conf) — Gateway separation and streaming policy.

## Build instructions

### 1. Keep the first release small

Use modules inside the existing Node API. The public request handler validates transport and identity. The policy module returns effective capabilities. The task coordinator owns quotes, queueing, reservations and cancellation. The inference adapter owns one outbound attempt at a time. The ledger service alone prices and records customer usage. A background worker reconciles missing provider evidence. Keep private LiteLLM behind that adapter. Avoid splitting transactions across additional services.

### 2. Enforce least privilege

Exchange a valid device session for expiring, audience-bound managed access. Bind it to account, device, workspace where applicable, scope, environment and revocation state. Mint a narrower credential for an admitted task only. Refresh through account authentication. A user API key or trace ID cannot mint a device session. Remove externally provided user, route, price, spend and policy headers before evaluating a request.

### 3. Resolve effective policy

Combine server time, subscription periods, plan entitlements, explicit overrides, account state, approved modes, privacy scope and release flags. Compare how billing and flags handle expired plans and use a single authoritative period for managed decisions. Return a versioned snapshot with safe availability reasons. Apply global and scoped emergency controls at dispatch regardless of cached policy. New paid work stops when required flags, pricing or safety state cannot be verified.

### 4. Design operational boundaries

Inject clock, principal resolver, transaction runner, upstream transport, provider evidence source and typed audit sink. Keep queue, concurrency and spend state durable across replicas. Appropriate process-local throttles may absorb bursts but cannot authorise spend. Separate read-only status and cancellation from admission so overload does not prevent shutdown or support. Create public and admin route inventories before adding handlers.

## Verification

- [ ] Expired or revoked sessions, wrong audience, foreign task and request-supplied owner are rejected without provider I/O.
- [ ] F12 changes device, account and cohort during an in-flight refresh. Confirm one account-scoped result.
- [ ] An expired plan with a stale flag yields no managed entitlement. A kill switch defeats an otherwise valid snapshot.
- [ ] An unavailable policy store still permits safe status reporting where data is accessible. No permissive defaults.

**Test entry points** — From the root use `tests/tools/test-api.sh test/ops.test.ts test/admin-roles.test.ts test/billing-api.test.ts`. Extend authentication tests with clock control and a transport spy that fails on any unexpected call.

## Failure and rollback

Stop issuing managed sessions and invalidate their audience. Retain the current device sign-in, entitlement reads and legacy routes for eligible callers. Drain existing tasks to review before removing task support.

## Handoff to Ultra

Pair with `Agentic_Office_ultra/docs/revamp-billingArch/02-services.md`. Exchange a scoped test session and a versioned capabilities response.

**Done when** — Interface definitions, an access matrix and failing-closed tests cover device, task, billing worker, operator and unauthenticated callers.
