# 04 · Publish, validate and serve the versioned contract

[Build index](README.md) · [Shared contract](contract-v1.md) · **Admin** · [Previous phase](03-data.md) · [Next phase](05-lifecycle.md)

**Entry condition** — Stable identity and transaction boundaries. Phase 03 schema can accept root tasks. Review every endpoint in the shared contract.

## Implementation prompt

> Work in `Agentic_Office_admin`. Read `docs/revamp-billingArch/README.md`, `contract-v1.md` in that folder and this entire phase. Publish the first machine-readable version of the billing API and implement its validation, account isolation and replay handling. Use the current account and admin APIs, keep administrative controls private and build a golden fixture pack consumed by both repositories. Exercise the public gate and the handlers separately. Work only on the authorised scope of phase 04. Preserve unrelated changes. Use isolated test data and leave production disabled. Report changed paths, commands, evidence and unresolved risks. Do not advance the release or fill in team decisions.

## Current code to inspect

- [`packages/contracts/mirrors/monorepo-owned-paths.json`](../../packages/contracts/mirrors/monorepo-owned-paths.json) — Existing mirror arrangement. Keep new billing schema ownership explicit.
- [`services/api/src/api/sync.ts`](../../services/api/src/api/sync.ts) — Public route parsing, endpoint methods and principal resolution.
- [`services/api/src/api/errors.ts`](../../services/api/src/api/errors.ts) — Current error response convention.
- [`services/api/src/api/admin.ts`](../../services/api/src/api/admin.ts) — Private admin router and permission checks.
- [`services/gateway/api-gate.conf`](../../services/gateway/api-gate.conf) — Public route exposure and streaming configuration.
- [`tests/tools/api-gate-check.sh`](../../tests/tools/api-gate-check.sh) — Existing public exposure checks.
- [`services/api/test/billing-api.test.ts`](../../services/api/test/billing-api.test.ts) — HTTP and streaming tests against injected providers.

## Build instructions

### 1. Publish a consumer contract

Add the versioned schemas, compatibility notes, synthetic fixtures and expected results in `packages/contracts/billing/v1/`. Treat the shared Markdown contract as the design baseline. Specify field types, nullability, payload sizes, accepted MIME types, timestamps, integer units and precision, idempotency scope, stable errors, cancellation and pagination. Pin a fixture revision and digest. Test each response against the published schema before giving it to Ultra.

### 2. Protect each route family

| Caller | Allowed operations | Enforcement |
| --- | --- | --- |
| Device account | Session exchange, capabilities, quotes, submit, decisions, history and own invoices | Authenticated owner and allowed workspace, verified session and immutable consent |
| Scoped Hermes task | Its operation stream, safe execution events, completion and cancellation | Check root ownership and state on every attempt. Deny acting for another root |
| Console | Proposed private `/admin/ai/*` reads and mutations | Server-side RBAC, acting identity, reason and revision on writes |
| Worker | Evidence import, finalisation and recovery via internal interface | Bounded service role, audit identity and deduplicated event IDs |

Require exact path and method matching. Block client fields that select provider URL, model cost, headers, device identity, effective plan or a larger cap. Return a safe response even on malformed requests. Exercise the legacy inference aliases with a managed principal to establish there is no lower-cost escape path.

### 3. Specify streaming and retries

On a successful admission return the authoritative root and current revision. Use distinct request and operation IDs. Commit a unique claim before any provider bytes leave. If an identical submit races, return the existing root or pending state. Reject conflicting reuses. Never persist unredacted stream content to implement replay. Surface terminal failures after headers as a typed stream event, preserve request correlation and make final status available by authenticated lookup.

### 4. Support both billing surfaces

Build owner-filtered history and receipts with stable cursor ordering by time plus opaque ID. Separate refunds and pending usage from completed debits. Scope invoice files to the owner and reauthorise each download. Produce consistent balance snapshots. Require an expected revision on approval, cancellation of renewal and policy edits. Record what happened when a response was lost.

### 5. Specify the private operations

Reserve these proposed console routes under `/admin/ai`. They stay behind existing admin authentication. Reject all of them at the public gate. For each mutation validate operator role, target scope, change reason, idempotency key and expected revision. Persist the audit event with the change. Return the resulting revision and scope so the console can confirm enforcement.

| Private operation | Input and expected result | Rejection test |
| --- | --- | --- |
| `GET /overview` | Time window and cohort return separate customer credits, monetary exposure, spend freshness, queue depth and unresolved cases | Support cannot obtain unrestricted finance detail |
| `POST /policies/validate` | Candidate mode and stage matrix returns route conflicts, privacy gaps and affected cohorts without publication | A missing price or incompatible tool must be reported |
| `POST /policies/{id}/publish` | Reviewed revision and allowed cohort return active revision and rollback target | A stale editor cannot override a live stop |
| `POST /controls` | Action, target and reason return effective stop state, audit reference and propagation status | A normal rollout change cannot lift an emergency freeze |
| `POST /limits/extensions` | Temporary delta, expiry and reason return effective daily ceiling | Extension cannot bypass the monthly ceiling |
| `POST /providers/{id}/funding-policy` | Reviewed enablement, threshold, amount, cooldown and cap return masked configuration | Rejected if the provider lacks verifiable funding support |
| `GET /cases` and `POST /cases/{id}/resolve` | Filtered cases and a versioned decision return linked original and compensating records | Duplicate or over-cap adjustments cannot add a second debit |
| `POST /rollouts/{id}/promote` | Candidate revision and evidence references advance one approved cohort | Missing evidence or an active incident blocks promotion |

## Verification

- [ ] Validate F01–F12 against both successful and error schemas. Include boundary lengths, unsafe integers, invalid dates and unsupported versions.
- [ ] Probe the isolated public test gateway. Internal services, admin routes and arbitrary callbacks remain inaccessible. Confirm streamed responses are not buffered.
- [ ] Cross-account task, history, invoice and token exchange tests fail safely. A stale approval cannot increase a hold.
- [ ] Replay after resetting the API process and verify idempotency survives a restart.

**Test entry points** — Run `tests/tools/test-api.sh test/billing-api.test.ts test/admin-roles.test.ts test/payments.test.ts` in the disposable environment. Use the gateway checks against a local test instance only. Add contract validation to CI and send the pinned examples to Ultra.

## Failure and rollback

Disable new session creation and new task submissions first. Continue serving receipt, cancellation and settlement for older active tasks. Preserve fixtures and schemas while either client version is supported.

## Handoff to Ultra

Pair with `Agentic_Office_ultra/docs/revamp-billingArch/04-contracts.md`. Run both clients against the same fixtures and reject incompatible writes.

**Done when** — Both repositories validate the same minimal request, six-call outcome, failed-stream outcome and all documented errors, including a receipt update after an adjustment.
