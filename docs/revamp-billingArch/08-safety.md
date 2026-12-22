# 08 · Harden the gateway, privacy controls, quotas and spend limits

[Build index](README.md) · [Shared contract](contract-v1.md) · **Admin** · [Previous phase](07-surfaces.md) · [Next phase](09-recovery.md)

**Entry condition** — Policy and dispatch enforce the same decision across API replicas. Use isolated test infrastructure, synthetic provider funding events and no real recharge credentials.

## Implementation prompt

> Work in `Agentic_Office_admin`. Read `docs/revamp-billingArch/README.md`, `contract-v1.md` in that folder and this entire phase. Constrain every cloud route to reviewed processors and bounded spend. Add durable company budgets, controlled provider recharge and three independently tested emergency actions. Exercise peak load, privacy, provider loss and database degradation. Design the smallest redundant topology consistent with the measured pilot, using existing gateway and service boundaries. Work only on the authorised scope of phase 08. Preserve unrelated changes. Use isolated test data and leave production disabled. Report changed paths, commands, evidence and unresolved risks. Do not advance the release or fill in team decisions.

## Current code to inspect

- [`services/gateway/api-gate.conf`](../../services/gateway/api-gate.conf) — External surfaces and streaming behaviour.
- [`deploy/compose/api/docker-compose.yml`](../../deploy/compose/api/docker-compose.yml) — Private networks, processes and persistent stores.
- [`services/api/src/api/main.ts`](../../services/api/src/api/main.ts) — Upstream credentials and optional Laya retention cleanup.
- [`services/api/src/api/sync.ts`](../../services/api/src/api/sync.ts) — Laya routes, managed replies and per-request gate.
- [`services/api/src/api/telemetry.ts`](../../services/api/src/api/telemetry.ts) — Consent-aware analytics boundary.
- [`services/api/src/api/ops.ts`](../../services/api/src/api/ops.ts) — Existing managed inference pause and rollout flags.
- [`services/api/src/api/rbac.ts`](../../services/api/src/api/rbac.ts) — Role restrictions.
- [`services/prober/`](../../services/prober/) — Available health-probe infrastructure.

## Build instructions

### 1. Verify the full processing chain

For each OpenRouter and future direct endpoint record processor, hosting party, terms version, training policy, ordinary retention, safety exceptions, approved geography, deletion process, review date and owner. Require strict ZDR-only settings where selected and tested endpoint restrictions. Validate provider settings rather than trusting a request flag alone. Treat third-party tools, web search and caches as separate reviews. Fail closed on a missing, expired or conflicting record. Supply a readable account disclosure with the applicable exceptions.

Disable request and response logging in the API, LiteLLM, proxies and provider settings. Ensure tracing and error middleware discard sensitive bodies. The current optional Laya flow can store request text and paths for 60 days. Exclude managed payloads from both shadow and direct advisor collection. Review existing retention separately without deleting unrelated records. Set purpose-specific retention and deletion jobs for operational metadata. Review financial retention requirements independently before release.

### 2. Protect infrastructure

Restrict LiteLLM to service identity and private access. Segregate environments, use a secret store, remove header overrides, rotate credentials with expiry and test revocation. Keep the public gateway closed to management traffic. Use readiness and liveness checks, controlled restarts, bounded request bodies, per-route timeouts and redundant stateless instances. Test shared database admission under multiple replicas, including rolling restart and worker partition. Keep the queue durable. Set backlog age limits and admission pressure before saturating database pools.

### 3. Enforce company budgets

Require a configured daily and monthly ceiling, provider sublimits and a defined accounting timezone. Track actual plus outstanding cost in one normalised currency with recorded conversion revision. Conservatively count unsettled attempts across window boundaries. Recheck before each paid operation. The following percentages are configurable launch defaults, independent of plan economics.

| Exposure | Action |
| --- | --- |
| Below 70% | Normal operation within all limits |
| 70% | Alert operators once per window and crossing |
| 80% | Reduce background concurrency |
| 90% | Pause nonessential background dispatch |
| 95% | Prefer existing tasks, restrict expensive new admission and explain the delay |
| 100% or next attempt would exceed the limit | Block new spend, preserve task state and reconcile in-flight work |

Permit an audited temporary daily extension with an expiry, named approver and reason, never above remaining monthly capacity. Do not silently downgrade customer quality. Controlled automatic recharge applies to the **company provider balance** only. Require explicit enablement, supported funding API, recent balance, low watermark, approved amount, cooldown, monthly funding ceiling, single in-flight claim, unique funding key and verified receipt. Unknown outcomes freeze further recharges. Unsupported providers use a manual alert. A recharge cannot raise any spending limit.

### 4. Drill the three emergency controls

1. **Global pause.** Reject new managed work, stop additional attempts and best-effort cancel active streams. Preserve local editing, history and reconciliation.
2. **Provider or model isolation.** Remove the affected route immediately, including retries and queued work. Permit only a reviewed alternative within the current approval.
3. **Spend freeze.** Reject new financial commitments including automatic recharges. Continue settling previously incurred verified use. A daily extension cannot cancel the freeze.

Each change requires server authorisation, scope, reason, previous and new value, revision, actor, audit event and a separately authorised recovery action. Verify effective state at dispatch across replicas. Never let a rollback or expired cache re-enable a stopped route.

## Verification

- [ ] F10 drives all three controls with active streams, queued tasks and multiple replicas. Prove zero new disallowed attempts after the effective stop.
- [ ] Test each threshold just below, exactly on and just above its boundary, midnight rollover and two workers racing the last affordable dispatch.
- [ ] F11 uses synthetic canaries in errors, billing exports, provider adapter logs, telemetry and advisor storage. Zero unauthorised content is permitted.
- [ ] Simulate stale vendor balance, repeated callbacks and a timeout after funding. Confirm one financial action at most.
- [ ] Load test at the agreed pilot peak and a burst above it. Record queue age, p95 latency, pool utilisation, rejection rate and recovery time.

**Test entry points** — Use `tests/tools/test-api.sh test/laya.test.ts test/telemetry.test.ts test/ops.test.ts test/admin-roles.test.ts`. Add proxy isolation, funding and shared-limit tests. Exercise only local test addresses and fake billing events.

## Failure and rollback

Keep the stop active while reverting the policy or capacity change. Drain and reconcile liabilities, confirm funding status and verify the corrected route with a synthetic probe before a recorded reopen. Never restore stale secret versions from backups.

## Handoff to Ultra

Pair with `Agentic_Office_ultra/docs/revamp-billingArch/08-safety.md`. Test data boundaries, pressure, stop controls and provider isolation.

**Done when** — The evidence packet includes processor approvals, a redacted secret-rotation rehearsal, a threshold test matrix, a capacity report and a separate stop and recovery record for each control.
