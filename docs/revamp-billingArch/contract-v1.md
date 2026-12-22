# Managed AI billing · Shared contract v1

**Status** Proposed implementation contract shared by Ultra and Admin. All new routes, identifiers, states and defaults below are design work. Existing endpoints are called out separately. Read the [build index](README.md) first. Use the same revision of this file on both sides. Publish machine-readable schemas and fixtures in Admin during [phase 04](04-contracts.md). A breaking change requires a new major version and a compatibility test.

## One example from start to finish

A user chooses Balanced and asks for a regional sales dashboard. Hermes has local permission to inspect the selected sheet. It gets an estimate from metadata, presents the maximum if approval is needed, and queues a task. Admin reserves against the account when a worker can start. Hermes sends the relevant column names and selected aggregates for one stage. The cloud chooses an approved model. A streamed tool request returns to Hermes, which checks permissions, makes the local edit once and verifies the recalculated workbook. Repeating the inference loop for verification uses the original task. Closing the task produces one receipt, even if six requests reached different models.

```mermaid
sequenceDiagram
    actor U as User
    participant D as Desktop account and chat
    participant H as Local Hermes and Office tools
    participant A as Agentic Office API
    participant B as PostgreSQL
    participant L as Private LiteLLM
    participant R as OpenRouter
    participant P as Approved inference endpoint
    U->>D: Request and intelligence mode
    D->>A: Authenticated capabilities and estimate
    A-->>D: Quote, cap, expiry, disclosure version
    D->>A: Submit once with approved ceiling
    A->>B: Enqueue, then recheck and reserve at admission
    D->>H: Start admitted task with scoped access
    loop Each permitted stage or child
        H->>A: Task, operation, stage, minimum context and tools
        A->>B: Claim attempt and reserve company exposure
        A->>L: Approved route, bounded request
        L->>R: Server credential and provider restrictions
        R->>P: Inference
        P-->>R: Text, tool proposals and usage when available
        R-->>L: Response and generation reference
        L-->>A: Stream and provider evidence
        A-->>H: Sanitised stream
        A->>B: Record evidence or mark pending
        H->>H: Validate, apply once and inspect result
    end
    H->>A: Close execution
    A->>B: Settle verified use and release unused funds
    A-->>D: Task status, receipt and updated balance
```

The diagram shows logical ownership. Streams pass through incrementally. The backend must record an attempt before egress and must finish accounting even if the client disconnects. A pending charge can outlive execution. Admin publishes policy through the API and never joins the live request path.

## Four separate decisions

| Concept | Authority | Meaning |
| --- | --- | --- |
| Plan | Server entitlement snapshot plus current overrides | Features, modes, allowance window, quotas and concurrency |
| Hermes intelligence mode | User selection within that entitlement | Auto chooses within allowed modes, Flash favours bounded low-latency work, Balanced handles general tool use, Deep permits more planning and verification |
| Route | Server policy | Approved endpoint per stage, subject to capabilities, costs, privacy, region and live stops |
| Metering | Cloud ledger and independent provider evidence | Verified consumption attributable to this task, with money and customer credits kept separately |

Permission to edit, run mode, reasoning effort, execution plan, billing plan and intelligence mode are different fields. Auto cannot grant access to Deep. Flash may pause to offer another mode. Escalation inside a selected mode requires an approved route for that mode. Changing the mode or exceeding a cap requires new consent. A task cannot grant itself more tools.

## Identity and wire conventions

- The account service exchanges authenticated device access for a short-lived managed session. Derive the owner and permitted workspace on the server. Use least privilege for the task-specific token handed to Hermes. Keep credentials out of URLs, transcripts, metrics, child environments, model input and logs. The local gateway key, account session, private gateway key and provider key are different credentials.
- Use HTTPS for the cloud, authenticated loopback for desktop chat and the existing local bridge. Use opaque string IDs, UTC RFC 3339 instants, explicit ISO currency codes, integer minor units for payments and fixed precision for provider usage. Send large integers and exact decimals as strings. Never cast a database bigint to an unsafe JavaScript number.
- Every mutating request carries `Idempotency-Key` scoped to account and operation. Store a protected digest of the canonical input, excluding credentials, without retaining raw content. Same key and same input returns current state or the original result. Same key with different input returns `409 key_conflict`. Replaying a stream attaches to status if the content is unavailable. It never dispatches a second call.
- Each write includes `contract_version` and the expected resource revision for changes to existing policy or approvals. Reject unknown major versions before side effects. Ignore additional response fields safely. Use server time for expiry. Every receipt and balance has a monotonic revision so a late event cannot reverse an adjustment.

| Identity | Lifetime and uniqueness rule |
| --- | --- |
| `client_task_id` | One intentional submit, scoped by owner. Stored locally before sending. A retry reuses it |
| `quote_id` | Server estimate bound to the task intent, requested mode, context bounds, policy and expiry |
| `task_id` | Server root shared by stages, background jobs, sub-agents, budget and customer receipt |
| `stage_id`, `parent_stage_id` | Stable stage and optional parent within the root. A child cannot reset retry or credit limits |
| `operation_id` | One logical model operation under a stage. Redelivery never creates new work |
| `attempt_id` | Server-issued physical provider attempt. A controlled retry gets its own ID under the same operation |
| `provider_request_id` | Provider-scoped evidence reference. Store when available and link to attempt. Missing means investigate |
| `tool_action_id` | Stable local document effect linked to operation, tool, document version and canonical arguments |
| `reservation_id`, `period_id` | One root hold with allocation history bound to the original allowance sources |
| `event_id`, `revision` | Replay-safe journal identifier and monotone resource version |
| `policy_version`, `rate_version` | Approved immutable snapshots used to explain route and charge. Live stops always take priority |

## API surface for the paired build

Today the account API already has `GET /v1/plans`, `GET /v1/me/entitlements`, `GET /v1/credits/balance`, `GET /v1/usage`, billing checkout and orders, and managed `POST /v1/inference/chat/completions` when configured. Keep their contracts compatible. Managed accounts must not be able to evade task policy through a legacy inference route or account API key. Gate those paths or route them through the same enforcement. Do not count an old per-call hold and a new root hold together.

All paths in this table are **proposed**. Prefix with `/v1/ai`. Use one authenticated API and expose only the operations appropriate to the credential. Braces denote a path parameter.

| Operation | Request | Successful result |
| --- | --- | --- |
| `POST /sessions` | Device session, client capabilities, optional admitted task for a task-scoped token | Short-lived bearer, scope and expiry. Renew only through account bridge |
| `GET /capabilities` | Version and client capabilities | Enabled modes, limits, eligibility, disclosure and policy revision, release availability |
| `POST /quotes` | Client task ID, app, requested mode, bounded size and tool counts, task category | Estimate range, maximum, expiry, rate and policy versions, disclosure revision, approval requirement |
| `POST /tasks` | Quote, client task ID, approved maximum, disclosure acknowledgement, authorised intent | Root ID, queue or admission state, revision, period and current hold |
| `GET /tasks/{id}` | Owner and last seen revision if available | State, safe progress, reason, reserved and settled credits, operations pending verification, next allowed action |
| `POST /tasks/{id}/approve` | Updated quote, new total ceiling, expected revision and consent | One atomic change to authorised ceiling and hold, or no change |
| `POST /tasks/{id}/calls` | Scoped task access, stage and operation IDs, parent, stage type, permitted messages, schemas, output bound, stream preference | Normalised stream or bounded response, attempt reference, completion state |
| `POST /tasks/{id}/cancel` | Idempotent stop request | Cancellation acknowledged, in-flight and billing status independently visible |
| `POST /tasks/{id}/resume` | Checkpoint reference, expected revision and current consent | Revalidated task or explicit pause reason. Server resolves uncertain attempts before new work |
| `POST /tasks/{id}/finish` | Requested outcome and safe verification result codes | Server-owned execution state, preliminary or final receipt. No caller-supplied token count or price |
| `GET /tasks/{id}/receipt` | Owner | One task total, per-stage usage, status, mode, permitted processor disclosure, adjustments and revision |
| `GET /history` | Owner, period, app, outcome and opaque cursor | Stable pages of task summaries, total for the filtered period and next cursor |
| `GET /account` | Owner | Plan, allowance, used, held, available by pool, reset, access end, pending change and renewal status |
| `POST /subscription-changes` | Desired action, plan reference when applicable, expected revision | Pending checkout or scheduled change, effective time and current access |
| `GET /invoices` and `GET /invoices/{id}/pdf` | Owner and period filter or invoice ID | Stable list or authenticated invoice PDF, scoped to the owner |

Desktop obtains the quote before cloud inference. If Hermes needs local inspection for sizing, use an authorised local preflight and send counts only. If a job waits past quote expiry, revalidate before admission. A change beyond the approved envelope requires a fresh quote. The desktop may use consent recorded for a bounded low-cost task under user settings. Never assume consent to new processors or a higher ceiling.

A tool request is executable only after a complete validated tool message. The cloud never executes Office tools. Keep existing Hermes progress events on the loopback side. Translate missing upstream usage into a pending billing state even when a final text frame arrived. Streaming status and durable task status can be queried independently.

## Worked protocol example

Use this as a compact F03 interoperability test. Every value below is synthetic. The identifiers and credit values illustrate the proposed contract. The API owns the rate revision and enforces the maximum against the stored quote. Passing any value back from the desktop never makes it trustworthy.

| Step | Example fields | Required observation |
| --- | --- | --- |
| Quote | `client_task_id=ct_07`, `app=xlsx`, `mode=balanced`, `stage_kind=analysis` | `quote_id=q_07`, `maximum_credits="30"`, expiry, disclosure revision and rate revision |
| Submit | `Idempotency-Key=submit_ct_07`, `quote_id=q_07`, `client_task_id=ct_07`, `approved_maximum="30"` and disclosure acknowledgement | `task_id=t_07`, `execution_state=queued`, `held="0"`. Replay returns this same root |
| Admit | Server checks live availability | `execution_state=running`, `reservation_id=r_07`, `held="30"`, `available="70"` |
| Call | `task_id=t_07`, `stage_id=s_02`, `parent_stage_id=s_01`, `operation_id=op_02`, bounded tool schema and authorised selection | Only the server creates `attempt_id=a_02` and records the provider reference |
| Verify | Provider evidence for six calls and successful local read-back | `execution_state=completed` and a confirmed receipt for the root |
| Receipt | `GET /v1/ai/tasks/t_07/receipt` | `billing_state=settled`, `charged="18"`, `released="12"`, `held="0"` and current receipt revision. Account now shows `available="82"` |

Repeat the submit with the same key and a changed maximum. Expect `409 key_conflict`. Repeat the finish after losing the response. Expect the existing receipt and no new ledger entry. Repeat the receipt read as a different owner. Expect no data, including no disclosure of the actual account.

## State and accounting rules

| Track | Allowed transitions and owner |
| --- | --- |
| Task | Desktop requests a quote. API accepts into `queued` then `running`, optionally `paused` or `cancelling`, finally `completed`, `failed` or `cancelled`. A queued cancellation never reserves or pays. A pause has a specific reason and a bounded lease |
| Attempt | Server creates `claimed` before sending, then `sent`, `streaming` when applicable and `verified`, `rejected_before_work` or `unknown`. Only positive proof that work never started permits a blind retry. Unknown outcomes wait for evidence |
| Billing | `unreserved` → `held` → `pending_verification` when needed → `settled` or `released`. Subsequent adjustments append linked ledger entries. A failed document can have settled usage |
| Subscription | Pending checkout → verifying or review → confirmed period. Cancellation schedules access end. Failed renewal does not end prepaid access early. Suspend new paid work at expiry without a newly confirmed period |

**At admission** lock the owner and current funding sources in a deterministic order. Recheck entitlement, concurrency, quote, disclosure and ceilings. Reserve the full authorised customer maximum once. A queue position costs zero. Allocate parts of the hold atomically to parallel attempts. Never hold a database transaction open across a network call.

**At dispatch** check emergency stops, token, time, iteration, retry and spend limits again. Reserve a conservative maximum provider cost against daily, monthly and provider budgets, including outstanding attempts. Use a bounded input including tools, attachments and applicable non-text units, plus a bounded output and priced features. Reject an unpriceable route. Never count prepaid provider balance as permission to exceed company limits.

**At settlement** deduplicate provider evidence, price verified units under the pinned rate revision, accumulate at full precision and apply the approved customer rounding policy once per root. Charge verified consumption even for failure or cancellation. Internal duplicate dispatch errors belong to the company. Record provider spend independently. Release the unused portion to its original funding sources with original expiry. An expired allowance cannot become a new grant. Make the receipt and the ledger agree in one transaction.

**When evidence is missing** keep only the disputed allocation pending, release undisputed surplus, resolve via evidence lookup and the daily provider comparison. An estimate may protect a hold but cannot become a debit. Give pending holds a bounded timeout and named review owner. On timeout release the unverified portion, transfer outstanding exposure to company review and never debit again automatically. Any additional verified charge needs explicit review, an unexpired authority and available budget under the original cap. Never exceed the approved amount. Auto-refund a proven duplicate or overcharge exactly once.

**Synthetic example.** Start with 100 test credits and approve 30. Queued balance stays 100. Running balance is 70 available and 30 held. Six attempts with verified test costs of 1, 3, 5, 4, 3 and 2 yield 18 spent, 12 released and 82 available. If the last call is uncertain with a maximum of 2, expose 16 verified, 2 pending and 82 available. If it turns out to be free, release the 2 and show 84. No example sets a launch price.

## Failures and controls

Use a safe error body with `code`, `request_id`, optional `task_id`, `retry_after_ms`, `next_action` and `revision`. Return the same classification in a terminal event after streaming begins. Localise the message on the client. No stack trace, provider payload, raw prompt or secret may reach the customer.

| Class | Required handling |
| --- | --- |
| 401 invalid or expired session | Refresh once via account bridge, read status, preserve intent. No second dispatch |
| 403 entitlement, processor or workspace denied | Stop. Show the specific safe reason and available alternatives |
| 409 stale quote, conflicting key, stale revision or ambiguous result | Fetch current state. Only a deliberate new action gets a fresh key |
| 422 invalid tool or unsupported input | Validate locally and on the server. A correction is a bounded recovery, never an unauthorised write |
| 429 capacity or rate limit | Return queue state or bounded backoff. Do not spin or change providers on the client |
| 503 stopped, unavailable or policy unknown | Pause, keep work local and preserve the draft. Explicit user cancellation always wins |
| Task needs more credits | Pause before the next dispatch. Show remaining budget, incremental amount and new total. Approval and rejection are distinct actions |

The backend alone owns provider retries. Allow at most two recovery attempts per stage across retry, correction, fallback and escalation combined, with stricter task-wide caps. Try a confirmed transient pre-dispatch failure once. Unknown work requires verification. A new side effect requires a separate local replay check.

Admin must publish immutable policy revisions, require role checks and audit changes, and support immediate stops independent of rollout percentages. Exercise global managed inference pause, scoped provider or model isolation, and a company spend freeze that also stops automatic provider recharges. The release runbook must map these three effects to actual controls and include explicit recovery. No rollout or budget extension overrides an active stop.

## Shared fixtures and release evidence

Use these names for a proposed golden fixture set. Store synthetic payloads and normalised assertions under the future Admin package `packages/contracts/billing/v1/`. Pin a revision in Ultra and compare it in CI. Never copy real usage logs, private references or customer files into either repository.

| Case | Trigger | Assertion across both repositories |
| --- | --- | --- |
| F01 | Desktop and another device race the last available allowance | Only affordable tasks start. One admitted root has one hold |
| F02 | Double submit and delayed replay, then same key with changed intent | One task, one attempt per intended operation, conflicting request rejected |
| F03 | Six stage calls including a child under one cap | One task receipt and the 100 → 82 example above |
| F04 | Drop stream after a tool delta and lose provider usage | No incomplete edit, no estimated debit, recoverable pending state |
| F05 | Cancel queued, cancel streaming, cancel after a completed edit | Zero queued spend, no new attempts, verified use settled, local checkpoint visible |
| F06 | Tool acknowledgement lost after mutation | Inspect local document and operation journal before any replay. No duplicate row, slide or paragraph |
| F07 | Endpoint denied, fallback blocked, policy revoked mid-task | No unauthorised egress and no silent downgrade |
| F08 | Renew twice across a period boundary with an old hold open | One period grant per due window, one invoice per payment, no old credit enters new period |
| F09 | Duplicate provider record and a late correction | One refund or review, one receipt revision per correction and no duplicate ledger effect |
| F10 | Trigger each stop, execute rollback, restore a backup | New work blocked as scoped, outstanding usage reconciled and each control audited |
| F11 | Insert unique text and path canaries into prompt, tool output and error | No content in diagnostic or billing exports, admin views, traces or reconcilers |
| F12 | Old desktop, old cloud, offline account, sign-out then new user | No bypass, no leaked state, no paid work without policy, local editing remains available |

## Provider review references

Review the actual pinned versions and agreements before enabling a route. [LiteLLM’s OpenRouter adapter](https://docs.litellm.ai/docs/providers/openrouter) describes the transport. [OpenRouter routing controls](https://openrouter.ai/docs/guides/routing/provider-selection) cover endpoint restrictions. The [retention guidance](https://openrouter.ai/docs/guides/features/zdr) distinguishes strict ZDR from safety retention and documents exceptions. Review [metadata and logging](https://openrouter.ai/docs/guides/privacy/data-collection) separately. Any change in hosting party, terms, geography, tool processing or retention requires a fresh review. A Hermes mode label is never a promise that inference is local.
