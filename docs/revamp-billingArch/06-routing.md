# 06 · Route through private LiteLLM and OpenRouter

[Build index](README.md) · [Shared contract](contract-v1.md) · **Admin** · [Previous phase](05-lifecycle.md) · [Next phase](07-surfaces.md)

**Entry condition** — Atomic attempt claims, durable pricing snapshots and company spend holds work in the test database. No real model selection is required.

## Implementation prompt

> Work in `Agentic_Office_admin`. Read `docs/revamp-billingArch/README.md`, `contract-v1.md` in that folder and this entire phase. Build a private LiteLLM adapter beneath the current managed inference service. At launch use OpenRouter as the upstream aggregator. The server decides the approved route per stage, owns retries and records provider evidence. Prove that a fallback cannot bypass permissions, budget, privacy or endpoint restrictions. Use a deterministic upstream stub before any separately approved provider trial. Work only on the authorised scope of phase 06. Preserve unrelated changes. Use isolated test data and leave production disabled. Report changed paths, commands, evidence and unresolved risks. Do not advance the release or fill in team decisions.

## Current code to inspect

- [`services/api/src/api/main.ts`](../../services/api/src/api/main.ts) — Existing upstream dependency injection.
- [`services/api/src/api/inference.ts`](../../services/api/src/api/inference.ts) — OpenAI-compatible non-streaming and streaming transport.
- [`services/api/src/api/sync.ts`](../../services/api/src/api/sync.ts) — Request body handling, usage fallback, abort and current per-call logic.
- [`services/api/src/api/ops.ts`](../../services/api/src/api/ops.ts) — Release control and global pause.
- [`deploy/compose/api/docker-compose.yml`](../../deploy/compose/api/docker-compose.yml) — Current API service topology.
- [`services/api/test/billing-api.test.ts`](../../services/api/test/billing-api.test.ts) — Injected upstream test harness.

## Build instructions

### 1. Define the policy catalogue

Assign stable internal route IDs. Store the model revision, hosting endpoint identifier, processor chain, validated capabilities, allowed regions, retention review, rate revision, workload limits, status, health and last benchmark evidence. A route can enter production only through reviewed policy. Marketing mode names remain stable across deployments.

| Mode | Intended behaviour | Failure boundary |
| --- | --- | --- |
| Auto | Select within the user’s allowed behaviours using bounded task metadata | Cannot acquire extra features or reach a disallowed mode |
| Flash | Low-latency simple extraction, formatting or short answers | Offer a new quote for a more capable mode if needed |
| Balanced | General editing, tool use and bounded verification | Preserve the authorised service level |
| Deep | Multi-step reasoning and additional verification when entitled | Apply the same budget, safety and tool controls |

### 2. Route by stage

Resolve eligible candidates by intersecting current entitlement, requested mode, stage, approved endpoints, tool and vision support, region, privacy, health, active stops and price bounds. Begin with a configured primary per stage. Use a stronger eligible route only when complexity or verification requires it. Persist the selected policy revision and a short reason code. If there is no suitable endpoint, pause. Avoid routing modifiers that override the chosen endpoint.

### 3. Restrict the transport

Deploy pinned LiteLLM privately, reachable from authorised server workloads only. Isolate the OpenRouter secret from desktop, public endpoints, models, UI and logs. Construct outbound fields from an allowlist. Strip user-supplied provider, fallback, route, base URL, key and billing overrides. Require a reviewed endpoint allowlist, compatible parameters and strict retention settings. Verify exact outgoing provider fields in a captured synthetic request. Follow the [provider references](contract-v1.md#provider-review-references). Test account-wide rules and endpoint variants. Reject the route if enforcement cannot be demonstrated.

### 4. Recover once at one layer

Disable independent retries and fallback in the gateway, SDK, OpenRouter configuration and client. The task coordinator decides whether another attempt may start. Allow at most two recoveries across a stage. A confirmed transient rejection permits one same-route retry. For rate limits honour a bounded wait or select an approved alternate. A quality failure permits correction or escalation. A timeout after sending is ambiguous. Wait for reconciliation. Never replay a partial tool effect. Recheck active policy, task ceiling and company exposure before each attempt.

### 5. Capture evidence

Preserve operation and attempt correlation, provider generation reference, endpoint actually served, finish reason, billable input, output, cache, reasoning and other billed units where supplied. Distinguish reported totals from components to prevent double counting. Store immutable price and currency context. Compare reported endpoint with the approved route. Pause the route on a mismatch. Record verified provider cost independently from credits and route missing evidence to review. A future direct provider must implement the same checks and pass the same fixtures.

## Verification

- [ ] F07 sends forged provider options, an unapproved endpoint, stale policy and incompatible tool requirements. No disallowed dispatch occurs.
- [ ] F03 streams multiple tools through the full proxy path. Both provider generation ID and final usage survive.
- [ ] F04 injects 429, rejected credentials, malformed tool output, timeout and truncated usage. Count physical calls at the stub and confirm the recovery ceiling.
- [ ] Disable a route between two calls. The second call must obey the live stop even on a pinned policy.

**Test entry points** — Run `tests/tools/test-api.sh test/billing-api.test.ts test/ops.test.ts` plus new adapter tests. Exercise real private proxy software against a local stub in isolation before a paid pilot. Cover streaming and non-streaming separately.

## Failure and rollback

Withdraw the new route revision and stop dispatch to an uncertain provider. Restore a previously reviewed eligible revision only. Keep affected attempt IDs and holds available to the reconciliation worker.

## Handoff to Ultra

Pair with `Agentic_Office_ultra/docs/revamp-billingArch/06-routing.md`. Prove streamed tools, approved fallback and usage capture through a fake provider.

**Done when** — The review contains a sanitised routing decision table, measured physical call counts, usage propagation evidence and proof of zero unauthorised fallback.
