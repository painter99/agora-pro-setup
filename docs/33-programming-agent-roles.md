# docs/33 — Programming agent roles and delegation

How programming work is divided between agent roles in this setup: who
writes code, who reviews it, who approves merges, and where each rule
lives. This document is the **generic policy**; the concrete model
assignments are instance-specific and live in the private overlay
(`docs/30`) — never in this public repository.

## Status, scope and authority

- Scope: all programming/engineering projects run through the assistant.
- Per-project overlays (for example a rules file inside a project
  repository) record only project-specific delegations and reference this
  policy. A file cannot grant itself authority.
- Authority order when sources conflict:
  1. System/developer instructions, application permissions, device policy.
  2. The operator's explicit current instruction — within those boundaries.
  3. An approved **project overlay**, valid only within its explicitly
     delegated scope.
  4. This policy.
  5. The routing overlay (`model-escalation-protocol` §1/§6) — model
     routing.
  6. The instance model registry — model **facts** (availability, prices,
     pool); never roles.

Verified observations establish factual state only; they never grant
authorization or override instructions, permissions, or approval gates. Report
unresolved conflicts instead of inferring permission.

## Role / decision-rights matrix

Roles are filled by concrete models in the instance overlay; this table
defines the tiers and their decision rights.

| Role | Decision rights | Explicitly NOT authorized |
|---|---|---|
| **Coordinator** (main conversation model) | direct conversation, intake, permissions, compact briefs, bounded preflight, routing, targeted verification and operator communication | no routine implementation, no merge decisions, must not override specialist evidence |
| **Code reviewer** (mid tier) | code review of junior-written code in a **separate fresh context**, test design, bounded fix-round verdicts | no merge decisions, no cross-module architecture |
| **Specialist / architect** (top tier) | architecture, cross-module design, qualified fresh review (final instance), product decisions, process/Skill proposals, **merge GO where a project overlay delegates it** | not routine loop work (last resort only); no authority beyond explicitly delegated repos |
| **Light worker** (cheapest approved model per the instance overlay — may be another instance of the coordinator's own model class) | mechanical, easily verifiable tasks, research fan-out with strict output contracts, routine lookups and file edits | no design, review, or merge authority; results are verified by the orchestrator before use |
| **Bounded checker** (optional, per the instance overlay) | bounded checks and summaries against an explicit checklist; an optional first-pass issue scan that returns evidence for a qualified reviewer | never a qualified review or final verdict; a scan is non-authoritative and never replaces or narrows required independent qualified review; not added automatically (consumes a shared spawn attempt) |

Default rule: **anything not explicitly delegated in a project overlay
remains with the operator.**

Cost rule: **prefer the cheapest qualified role** for each task; escalate to
higher tiers only when the task requires them. Fan-out to multiple light
workers draws from the same shared task budget, and every light-worker
result is verified by the orchestrator before it is used.

The default division of labor routes executable work that can be performed outside Agora, including repository, project, setup and system work, to the worker agent, on the cheapest qualified approved route; a separate qualified fresh worker dispatch reviews non-trivial work. Manus is optional for explicitly approved public-data research only, within its free-tier, access and credit gates. The coordinator retains conversation, necessary permissions, bounded preflight, compact handoffs and verification. Unavailable routes or unknown budgets or permissions stop affected work, not trigger coordinator implementation. A project overlay cannot waive author–reviewer separation.

## Exact-route resolution

- Approved role assignments and executable spawn routes are **separate
  concerns**; human-readable model labels are not spawn IDs.
- Before any delegation, resolve the exact model ID against the current
  tool schema; capability facts come from the instance registry.
- An unavailable or unassigned route means **stop and report to the
  operator** — never silent substitution by a similar model.

## Author–reviewer separation

- A context that produced an artifact **never independently reviews it**;
  review runs in a separate, qualified fresh worker dispatch (see
  `docs/32` and the coding-loop Skill). An optional bounded-checker scan (see the role matrix) is not
  review and does not satisfy this requirement.
- A merge-GO decision by the specialist is a gate decision, **not** a
  substitute for a mandatory code review.
- Review of consequential design choices includes a bounded challenge
  pass — strongest failure scenario, missing evidence, simpler
  alternative — using the existing review, not additional workers.
- Worker briefs follow the brief-quality checklist in the
  `context-management` Skill; trimming applies to the brief, never to
  source artifacts.

## Permissions, budgets and lifecycle

- Every action requires **existing task authorization and device-policy
  compliance**; read-only assignments stay read-only. There is no blanket
  "no-approval-needed" class of action.
- Explicit operator approval gates (never skipped): spawn budget beyond
  default, library installation, deletions (branches, files, tasks,
  memory), publication, releasing operational data, secrets/keys, rule
  changes.
- Budgets: **one shared operator-approved budget per user task**: at most six worker/Manus dispatch attempts including failures and reviews and at most four running contexts; independent review is capped at two rounds per task within that budget. Reserve qualified review capacity; if required review remains incomplete at the cap, report UNREVIEWED, never done. Continuation of the same verified context does **not** reset it; stricter task bounds apply. Unknown accounting or exhausted budget leaves affected work stopped and required review **pending**, never waived — report partial/unreviewed work. No Agora subagents. Worker child agents are permitted by operator decision 2026-11-21 for orchestrators dispatched on the approved light routes only, within the brief caps — small max_turns (3–6), restricted extensions, working directory inside the parent working directory, no nested delegates, evidence-only output — each delegate counting against this budget; the concrete light-route models live in the instance overlay.
- Workers stay retained until the operator confirms task completion;
  retention grants no additional execution, slots, or permissions.

## Merge evidence and bounded GO

A merge to a protected branch requires, where delegation exists:

1. primary artifacts: diff, full test output with commit SHA and exit
   code, acceptance run on real input;
2. explicit GO from the delegated approver;
3. precondition checks (remote SHAs) before execution;
4. post-merge proof: `ls-remote` local = remote, merge-base check;
5. missing CI log = **"unverified", never "success"**.

Branch deletion follows the branch-deletion gate in `AGENTS.md`: the default
is RETAIN, and deletion requires an explicit operator GO or an
operator-delegated gate PASS. History rewrite and publication remain separate
approvals. The lease on the expected SHA is the fresh ls-remote check
immediately before deletion plus post-deletion verification;
--force-with-lease does not protect deletions.

## Conflicts and unavailable routes

- Conflicting records are resolved through the authority order above; if
  unresolved, **report to the operator — never a silent decision**.
- Escalation triggers follow `model-escalation-protocol` (each trigger has
  its own defined reaction); escalation log rows go to the escalation log.
- Workers never choose their own successors; they return a structured
  delegation request (MEP §6a); the orchestrator validates, deduplicates,
  checks the shared budget, and owns the decision.

## Project-overlay template

```markdown
# Project rules — <repo>
> Hard rules approved by the owner. Change = owner GO only.
- Merge GO: <delegated approver | operator> — scope: <repo(s)>
- Coding loop: <junior writes + reviewer reviews | delegated loop owner>
- CI status: <active (verification path) | DEFERRED (merge justification)>
- Language: internal EN / operator chat <lang> / external <lang>
- Terminology: <glossary ref or none>
- Canonical sources: <where spec, decisions, status, evidence, and the role
  overlay live>
- Execution scope: <authorized actions per process slice; process-card
  references>
- Extra gates: <e.g. anonymization + owner GO before publication>
```

## Model profile structure (generic)

Instance model profiles (instance overlay, never this repository) follow one structure so that a model can read a peer's profile quickly:

1. **Essence** — the role, when to use it, and when to escalate.
2. **Map** — a compact text tree (role → use → escalation), not a diagram; diagrams cost tokens without evidence of benefit.
3. **Route and evidence** — exact route only from the instance overlay, plus observed benchmark figures with variant, index version, date and source link. Every figure carries its source and date or is marked UNVERIFIED.
4. **Connections** — links to other roles and to the policy sections that govern them.

Rules: a benchmark is orientation, not a measurement of our routes; effort or variant labels do not prove equivalence across model families; a route is schema-selectable only after a live schema check, and its execution remains UNVERIFIED until a successful run (a successful run establishes execution for that run, not independent provider-model identity). The structure is adopted provisionally; its benefit must be measured on golden tasks before it is treated as proven.

## Maintenance

- A role change is a **proposal** (from the specialist or the operator) →
  operator GO → the instance overlay and this document are updated in
  scoped, approval-gated patches, with read-back verification.
- This document is the only generic source of roles; project overlays
  reference it and add specifics only.
- Drift check: when starting a new programming project, the coordinator
  verifies that the project overlay, this document, and the routing
  overlay say the same thing.
