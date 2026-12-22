# Agentic Office · Admin and cloud billing build guide

**Design v1 • Agentic_Office_admin • ten paired phases.** Start with [phase 01](01-architecture.md). Use [the shared contract](contract-v1.md) for the sequence diagram, proposed request fields, state transitions, error handling and twelve shared test scenarios. These are instructions for future implementation. No feature, test result, price or provider approval is implied by this guide.

## Who owns what

This checkout owns the production account API, PostgreSQL migrations, the private inference connection, billing, provider accounting and the existing Next.js console. At `7b8be35` [the API](../../services/api/src/api/sync.ts) supports configured per-request inference. [Payment observations](../../services/api/src/api/payments/service.ts) need verified settlement. [Compute & Credits](../../apps/console/src/app/admin/compute/page.tsx) already presents usage and adjustments. Build on these surfaces. The shared billing schemas are proposed additions to [packages/contracts](../../packages/contracts/), which currently contains mirrors.

The paired checkout is `Agentic_Office_ultra/docs/revamp-billingArch/`. It uses the same filenames and a matching copy of the contract. Admin owns the authoritative hosted schema. Ultra’s existing accounts-sync and control-plane trees serve as references for backwards compatibility. Never send one task into two independent billing systems. The API mediates all shared state. Neither UI is the source of truth for money.

```mermaid
flowchart LR
    D[Desktop composer and account] --> H[Local Hermes]
    H <--> T[Local Office tools]
    D --> A[Agentic Office API]
    H --> A
    A <--> B[(PostgreSQL)]
    C[Existing admin console] --> A
    A --> L[Private LiteLLM]
    L --> R[OpenRouter]
    R --> P[Approved endpoint]
    L -. reviewed expansion .-> F[Direct provider]
```

## Build order

| Phase | Admin deliverable | Paired Ultra milestone |
| --- | --- | --- |
| [01 · Map the system and freeze the boundaries](01-architecture.md) | Map the cloud services and choose one billing authority | Trace the desktop Assistant and the local tool loop |
| [02 · Separate service responsibilities](02-services.md) | Build policy, admission and billing services behind the existing API | Connect account identity to a managed Hermes session |
| [03 · Design storage and migrations](03-data.md) | Extend PostgreSQL for tasks, reservations and provider evidence | Persist safe local checkpoints and task references |
| [04 · Define and test the APIs](04-contracts.md) | Publish, validate and serve the versioned contract | Build the desktop and Hermes contract adapters |
| [05 · Control tasks and credits](05-lifecycle.md) | Reserve once and govern dispatch, usage and settlement | Coordinate queueing, approvals, tools and cancellation |
| [06 · Route models and stream tool calls](06-routing.md) | Route through private LiteLLM and OpenRouter | Connect managed inference to the Hermes execution loop |
| [07 · Connect billing and administration](07-surfaces.md) | Extend AI Management, subscriptions and operator controls | Integrate the composer, account, usage and invoices |
| [08 · Protect data and scale safely](08-safety.md) | Harden the gateway, privacy controls, quotas and spend limits | Limit outbound context and isolate local data |
| [09 · Reconcile and recover](09-recovery.md) | Reconcile provider bills, resolve gaps and restore service | Resume documents and show corrected receipts |
| [10 · Qualify and roll out](10-release.md) | Gate the pilot, observe cost and roll back safely | Verify Word, Excel and PowerPoint in the real app |

## How to use each prompt

1. Assign a single numbered phase to a builder in each repository. Give them the phase file and this directory. The prompt and its instructions form one unit. Reconfirm the current commit, working tree, active entry point and any applicable unit guidance first.
2. Complete the earlier phase handoffs or use a marked synthetic fixture for an unavailable dependency. A fixture passing on one side is insufficient proof of integration. Publish changed contract examples on both sides in the same review.
3. Add negative tests against the previous behaviour before changing it. Exercise the real implementation in isolation. Keep new paths behind a disabled release flag through phase 09. The first usable slice is one account, one foreground task, one synthetic endpoint and one reconciled receipt. Expand through the failure cases before turning on parallel or scheduled work.
4. Return a short evidence record with the phase number, both tested commits, contract revision, owner, changed paths, exact commands, passes, skips, relevant measurements, rollback result and blockers. Distinguish simulated from provider-observed evidence. Never check in live credentials, private screenshots, real prompts, personal data or production exports.
5. Follow [the dependency rules](../../README.md). Keep schema ownership in `database/`, API checks in `services/api/` and the UI in `apps/console/`. Tests using [test-api.sh](../../tests/tools/test-api.sh) install dependencies with npm ci and start a throwaway PostgreSQL container. Use an isolated implementation environment with Docker and Node 24. Never point test or restore tools at live services. Live calls, real charges, provider funding, deployments and irreversible operations require separate authorisation.

## Decisions carried into the build

- Plan entitlements, intelligence mode, provider selection and metering remain separate. The composer supports Auto, Flash, Balanced and Deep when permitted. Treat Balanced with the Standard badge as an example. Keep the initial mode configurable. Auto as a universal default was never confirmed.
- Use managed inference through the existing backend, self-hosted private LiteLLM and OpenRouter at launch. Direct providers come later after the same tests and privacy review. Keep legacy local or personal-key settings separate. No personal key is required or silently used for paid tasks.
- A task gets one full approved reservation at admission. Include children, background work and controlled retries. Never charge a queued cancellation. Charge verified consumption even if execution fails. Missing evidence stays pending. Release unused funds, correct duplicates once and review discrepancies daily.
- Use server-controlled stage routing and bounded escalation, priority with queue ageing, independent company limits, scoped emergency stops and a gradual rollout. Protect manual editing and unsent work when cloud AI is unavailable.
- Extend the current profile menu, chat composer and existing admin console. High-fidelity artwork is deferred. Preserve consent, usage, correction, invoice and privacy behaviour regardless of layout.

## Reserved for the team meeting

| Decision | How to build before approval |
| --- | --- |
| Actual models and hosting endpoints | Use local test doubles and neutral route IDs. Compare approved candidates on Office tasks, including Chinese model families only as candidates |
| Plans, feature boundaries, exact usage and concurrency limits | Use versioned capability fixtures for allowed and denied states. No client checks against a marketing name |
| Prices, monthly grants, renewal economics and top-ups | Use synthetic periods and test currency. Require an approved catalogue before enabling purchases |
| Credit conversion, rounding, price protection and margins | Exercise fixed-precision test rates, cost ceilings and stress simulations. Block paid promotion until approved |

The illustrative Starter, Professional, Expert and Enterprise concepts are discussion aids. Test more capable combinations such as advanced modes, specialist tools, memory, background jobs, multi-agent work, pooled organisation allowances and private deployment separately. None is a committed launch entitlement. Keep pooled billing and private deployments outside the initial individual-account release.

## Release evidence

Require matching contract fixtures F01–F12, successful tool and document checks, counterexamples for duplicate requests and over-budget dispatch, privacy review for every approved route, reconciliation drill, tested stop controls, a restore drill and named owners for rollout. Manual promotion goes from internal to 5%, 25%, 50% and 100%. [Phase 10](10-release.md) specifies what blocks each step. An outstanding team decision blocks paid release but need not block local architecture work.
