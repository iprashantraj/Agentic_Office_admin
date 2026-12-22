# 01 · Map the cloud services and choose one billing authority

[Build index](README.md) · [Shared contract](contract-v1.md) · **Admin** · Start here · [Next phase](02-services.md)

**Entry condition** — A read-only map of the current Admin deployment tree and the paired desktop trace. Use the contract diagram if the trace is still in review.

## Implementation prompt

> Work in `Agentic_Office_admin`. Read `docs/revamp-billingArch/README.md`, `contract-v1.md` in that folder and this entire phase. Design the smallest change that adds a managed task boundary to the current account API. Trace an existing streaming request and a paid order from authentication through PostgreSQL. Identify every place today’s code could violate the new charging, routing or privacy rules. Produce a before-and-after map with file references and a test for each gap. Work only on the authorised scope of phase 01. Preserve unrelated changes. Use isolated test data and leave production disabled. Report changed paths, commands, evidence and unresolved risks. Do not advance the release or fill in team decisions.

## Current code to inspect

- [`README.md`](../../README.md) — Deployment boundaries and ownership rules.
- [`services/api/src/api/main.ts`](../../services/api/src/api/main.ts) — Pricing, configurable upstream, optional Laya, API composition and background sweeps.
- [`services/api/src/api/sync.ts`](../../services/api/src/api/sync.ts) — Public account operations, entitlement checks, inference and streaming settlement.
- [`services/api/src/api/inference.ts`](../../services/api/src/api/inference.ts) — Token estimates, usage extraction and configurable upstream transport.
- [`database/migrations/0007_billing.sql`](../../database/migrations/0007_billing.sql) — Existing grants, credit holds, ledger and per-request usage.
- [`database/migrations/0018_plans_and_payments.sql`](../../database/migrations/0018_plans_and_payments.sql) — Payment evidence, activation, periods and invoices.
- [`services/gateway/api-gate.conf`](../../services/gateway/api-gate.conf) — Public namespace and separation from administrative routes.

## Build instructions

### 1. Record a real execution map from source

Find the authenticated principal, database role and row scope at each read or write. Trace the currently accepted inference aliases, including API-key access. Mark timeouts, stream abort, non-stream error, idempotency key handling and paths that call the optional routing advisor. Document whether each mechanism is implemented, conditional on configuration or still absent.

### 2. Register the critical gaps

| Present behaviour to verify | Required change | Proof |
| --- | --- | --- |
| The request names an offered model | Managed policy resolves the route server-side | A forged route cannot change the provider |
| One reservation per request | One parent budget with multiple attempts | F03 groups six records into a receipt |
| An open reservation can be found again | Exclusive attempt claim before upstream I/O | F02 races two simultaneous submissions |
| Cut stream can use an estimate | Separate estimates from verified debits | F04 produces a pending receipt |
| Optional Laya can store text or paths | Remove content from managed telemetry | F11 scans every sink |
| Activation can grant future periods early | Activate allowance only at the due window | F08 covers an early renewal |

### 3. Set the service boundary

Choose this repository’s API and database as the authoritative hosted service. Keep billing transactions and membership checks in the existing account service. Add a private LiteLLM deployment as transport. Introduce an asynchronous reconciliation worker using the same data model. Keep the existing console as an administrative client. Map the old Ultra server copies and require a deployment inventory before enabling traffic. Never operate two authoritative ledgers.

### 4. Define compatibility and migration

Plan an additive rollout. Legacy endpoints retain their existing shapes for eligible legacy traffic. New managed identities cannot use them to bypass admission. Rollback disables new task intake while preserving receipts, reconciliation, invoice downloads and cancellation. Require one environment identifier for each test and deployment so similarly named staging and production resources cannot be confused.

## Verification

- [ ] Review the request, control and accounting paths with an explicit owner for every credential and durable record.
- [ ] Identify all paths from a public endpoint to an upstream including non-streaming and failed responses.
- [ ] Document the current interpretations of failure, insufficient balance and missing usage before changing any charge.

**Test entry points** — Read [inference tests](../../services/api/test/billing-api.test.ts) and [payment tests](../../services/api/test/payments.test.ts). Record whether each uses a fake or a database and which cases would skip without PostgreSQL. No production traffic is needed.

## Failure and rollback

This phase establishes architecture and evidence only. If the deployed backend is ambiguous, keep managed intake disabled and require proof of the serving revision, database and public gateway before promotion.

## Handoff to Ultra

Pair with `Agentic_Office_ultra/docs/revamp-billingArch/01-architecture.md`. Agree on the trust boundaries, task trace and compatibility matrix.

**Done when** — One architecture record explains current and target behaviour, both legacy aliases, the trusted accounting source and at least one negative test per gap.
