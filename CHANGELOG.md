# Changelog

All notable changes to this repository are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versioning is semantic (MAJOR.MINOR.PATCH) and tagged. Each release records
the Agora app baseline it was maintained against.

## [Unreleased]
### Fixed
- Component inventory drift repaired (GATE-LEASE-CLARIFY, 2026-12-01): `manifest.yaml` `skill-set` and `agent-skill-set` counts updated from 36 to 37 `skills/**/SKILL.md` files; merge cd8dff4 (ha-gitops-workflow, landed in main 9cd5474) added the 37th Skill without the same-change inventory update required by the repository conventions, so `scripts/check.sh` failed on main before this repair.
### Added
- Tool routing for `multi-source-research` (2026-12-08): Parallel MCP as the preferred breadth search, native fetch for load-bearing pages, Context7/DeepWiki for docs and repository structure, and an explicit rule that Parallel excerpts are triage rather than evidence. Deployed copy kept byte-identical; no behavioural change for toolsets without Parallel.
- ST-enforcement wrapper source mirrored into the repository (ST-ENFORCE repo phase, 2026-11-26): `scripts/st-enforce/` now carries the reviewed, deployed wrapper implementation byte-identical to the instance copy (`st_goose.py`, `st_mcp.py`, `st_audit.py`, `st_ledger.py`, the hermetic test suite `test_st_goose.py` with 186 passing tests, and `fixtures/` — the protocol template and stream fixtures plus a README marking the fixtures UNVERIFIED against a real goose stream). `docs/40-st-enforcement-process-card.md` documents the final fix10–14 architecture: thread watchdog with an absolute deadline of `timeout-sec + 30` seconds armed first, a single teardown owner (TERM group → 5 s grace → KILL → reap child → kill sentinel → retire slot), a group-identity sentinel, a fail-closed `SIGCHLD` restore to `SIG_DFL` at startup, terminal-record dedup with ledger read-back reconciliation, an outer exception boundary with fail-closed exit 2, and documented limits (external SIGTERM/SIGINT bypass, SIGKILL, storage loss, grandchildren, blocked syscalls out of scope). A review chain R11–R15 with final verdict PASS-with-notes (LOW findings applied) preceded deployment on 2026-11-26. Any earlier SIGALRM-era descriptions are superseded.
### Fixed
- ST-enforcement gate documentation (ST-ENFORCE, 2026-11-25): new `docs/40-st-enforcement-process-card.md` (with companion justification `skills/justifications/docs-justification-40.md`) documenting the deterministic sequential-thinking enforcement gate for dispatched Goose shell runs — what the wrapper enforces (extension flag and worker-protocol injection, fail-closed preflight, structured audit of paired calls, workflow load before the first thought, canary token, per-thought minimum length), what it cannot enforce (no pre-action blocking in Agora chat, no reasoning-quality guarantee, delegate subagents remain instruction-level), the exit-0/exit-2 ledger contract, audit rules (structured paired calls, never prose occurrences), loud failure, rollback, and deployment status "instance deployment: PENDING". The `agora-goose-bridge` Skill's dispatch and verification sections now require the wrapper and its audit evidence, and `templates/worker-system-protocol.txt` carries the `{MIN_THOUGHTS}` and `{ST_CANARY}` placeholders; `docs/0-overview.md` maps `docs/40`, and `docs/14-sequential-thinking-workflow.md` cross-references the gate and its limits.
- Growth-control checker (STACK-UNIFY phase 2, 2026-11-22): additive deterministic `scripts/check_growth.py` hooked into `scripts/check.sh` after the existing checks, which are unchanged. Fail-closed base selection (`GROWTH_BASE` or `git merge-base HEAD origin/main`, never a HEAD fallback that could hide additions); every added or renamed-to `skills/**/SKILL.md` requires `skills/justifications/<skill-dir-name>.md` with all fields nonempty (baseline Skills grandfathered; renames can never hide additions; justifications match skills 1:1); every new `docs/<number>-*.md` requires a unique, non-retired, next-free number plus a companion justification; a proposal budget of at most one new Skill and one new doc per changeset; and the 500-line Skill limit verified across the whole tree. Tracked baseline `scripts/growth-baseline.txt` (36 Skill directory names, 39 doc numbers) grandfathers current content; `scripts/docs-retired-numbers.txt` records retired numbers (`19` is never reused). Hermetic suite `scripts/test_check_growth.py` (46 tests) covers the mandated negative and positive fixtures. `skills/justifications/TEMPLATE.md` documents both field sets; `skills/skill-format.md` gains a Growth justification section. `scripts/check_format.py` exempts only the `skills/justifications/` directory from its stray-Markdown scan so the mandated justification files do not fail the existing format gate; files there are governed by the growth checker. An R1 full-review fix round (2026-11-22, same unreleased change) pins the comparison base to the tip commit's first parent when HEAD equals `origin/main` (push-to-main), so the tip commit's own additions are always checked; validates justifications, doc numbering and the baseline independently across the staged and working-tree snapshots (a violation in either fails; the baseline is add-only in every snapshot); and splits the justification namespace deterministically: doc justifications must be named `skills/justifications/docs-justification-<number>.md`, the ambiguous `docs-<number>.md` form is rejected, and skill justifications keep `<skill-dir-name>.md`.
### Changed
- Branch-deletion gate lease wording (GATE-LEASE-CLARIFY, 2026-12-01): `AGENTS.md`'s branch-deletion gate now defines the lease on the expected SHA as a fresh `git ls-remote` check of the remote tip immediately before the delete (the SHA must equal the expected value) plus post-deletion verification that the ref is gone, and states that `--force-with-lease` does not protect deletions (verified on git 2.47.3) and must not be relied on for deletion; `docs/33-programming-agent-roles.md` aligns its branch-deletion wording. Documentation only; no deployment.
- Reviewer-qualification wording clarified (GOV-FIX, 2026-11-22): `docs/34-agora-goose-bridge.md` and the `agora-goose-bridge` and `model-escalation-protocol` Skills now state that a light-route review round is valid only under an explicit operator-directed diversity decision recorded for that case, that the authoritative route-qualification source is the instance role policy (not contained in this repository) whose reconciliation with these records is explicitly open, and that nothing in these documents generalizes light-route review qualification; the reviewer-diversity principle itself is unchanged.
- Review pipeline and routing records aligned with the 2026-11-21/22 operator decisions (DOC-ALIGN): `docs/34-agora-goose-bridge.md` and the `agora-goose-bridge` and `model-escalation-protocol` Skills now record that the specialist route is reserved for last-instance escalation and independent qualified review only while default work routes to the light routes; that review rounds carry reviewer diversity — the specialist route is never the only reviewer, and the light routes participate in review rounds; the one-file fix-round rule (parallel fan-out of fix and final rounds only with disjoint file ownership — when all findings sit in one file, the fix round is a single run); the no-verdict retry accounting (a review attempt that times out without a verdict counts as the same review round retried, not a new round, within the shared attempt budget); and the permanent, brief-capped status of Goose delegate subagents for light-route orchestrators. Route names in touched sections are generic ("the specialist route", "the light routes"); instance identifiers stay in the instance overlay. Repository documentation only; no deployment.
- SIL delegated-review contract unified across `docs/29-self-improvement-loop.md` and `tasks/self-improvement-retrospective-weekly.md` (2026-11-22): the retrospective's qualified fresh-context review is a separate Goose shell dispatch on the operator-approved qualified route — read-only, receiving the final proposal table, evidence references, and the review contract (never the author's reasoning), with the verdict PASS / PASS-with-notes / FAIL recorded in the report; fail-closed: without an approved and available route or with an exhausted budget the proposals stay UNREVIEWED, never author-reviewed and never substituted; report delivery to the operator is a separate step from the review dispatch. `docs/29` replaced its read-only-subagent / graceful-degradation wording; the task card already matched and was not changed.
- Worker protocol: mandatory --system protocol on every Goose dispatch, protocol injection into delegate subagents via context, sequential-thinking log audit in coordinator verification, and the Goose-only execution rule (Agora stops when Goose is unavailable; only an explicit operator appeal resumes).
- System template: observatory revision — Agora delegates all executable work (including Git operations) to Goose; per-context budget counting (parallel pair = two contexts); light-route sequential-thinking enforcement.
- Review pipeline accounting, freshness, budget and authority fixes (2026-11-21, advisory review round): the review-and-fix pipeline in `model-escalation-protocol` now states its exact six-attempt ledger — R1 review (attempt 1), parallel fix pair (attempts 2 and 3, concurrent, 2 running of max 4), R2 review (attempt 4), parallel final round (attempt 5; a second concurrent run only as a no-cost continuation, never assumed), closure delegate (attempt 6) — with over-budget stop conditions: a repeated round, a failed start needing a fresh replacement, or missing headroom for remaining steps ends the task with an UNREVIEWED or partial report; a seventh attempt is never started. Post-R2 fixes are restricted to mechanical typo/link corrections with no behavior change or findings the R2 review pre-authorized as non-blocking; everything else is reported UNREVIEWED rather than waiving or substituting review (coding-loop reconciliation referenced, not modified). Thinking budgets are stated per run type without contradiction (closure delegate low, at most medium; parallel fix/final runs medium-high with the sequential-thinking Skill and MCP tool forced), and closure output is a proposal plus mechanical merge and record-keeping only — the final decision stays with the coordinator and the operator approval gates. `system-prompt/1-system-template.md` clarifies that the shell-dispatch redirection excepts Goose delegate subagents under the 2026-11-21 light-route decision while Agora app subagents stay prohibited. Repository changes only; no deployment.
- Review coordination (2026-11-21, operator decision): cap independent review at two rounds per task within the broader six-attempt / four-running-context budget; preserve full-file review coverage, align retrospective and coding workflow reviewer dispatch, clarify builder credential approval, and genericize the escalation log path. Repository changes do not establish deployment.
- Repository routing contract (2026-11-21): default executable repository, project, setup and system work to Goose; retain bounded coordinator duties and qualified independent Goose review; restrict optional Manus research to authorized public-data and verified free-tier gates. Align the prompt template, bridge Skill and templates, coding loop, role and spend documents, and agent guidance. These are repository changes only, not evidence of deployment, app configuration, available routes or spending. Earlier subagent permission and deployment-status claims are historical or unverified.
- `system-prompt/1-system-template.md` (2026-11-21, operator decision): subagent-free replacement of the main System template (subagent-permission wording superseded 2026-11-21 by the swarm-roles decision below: Goose delegate subagents are permitted for light-route orchestrators within brief caps) - Agora subagents are removed from the operating model (app configuration is not verified here); delegated work runs exclusively through the established shell-dispatch routes (Goose, Manus); independent qualified review is a separate Goose dispatch on the specialist route (UNREVIEWED fallback when unavailable); new tool-economy and targeted-reading rules keep the context window lean. The 2026-11-20 coordinator/builder/reviewer/researcher swarm wording is superseded; the six-attempt coordination budget and spend discipline are retained, with subagent contexts no longer counted (superseded 2026-11-21: delegate subagent contexts count again within the unchanged budget; see the swarm-roles entry in Added). A misplaced `docs/40` side copy and its `docs/3` pointer were reverted in the same change.
- Governance documentation clarifies independent reviewer authority, dispatch approval boundaries and the partially delivered Subagents status; entry-point indexes now link current guidance and task cards without implying a live inventory.
- `agora-goose-bridge` brief template (2026-11-17, behaviour pilot): the budget field now asks for the cost ceiling, or states that none applies and names the outer bound. A behaviour pilot found this field under-specified in a real brief.
- `agora-goose-bridge` and `docs/34` (2026-11-17, coherence audit): the operator-facing report contract now names the same three parts everywhere (`Dispatched`, `Returned`, `Assessment`) instead of describing two blocks in one place and three in another; the Skill states that its templates and the shared record live in the shared skills repository and are not contained in a deployed copy, and that the project-specific procedure lives in the project repository. The generic contract and the project procedure no longer compete for the same wording.
- `docs/34` (2026-11-17): the shared record states where a project-specific operating procedure lives — in the project repository, not in the shared skills repository — and that neither side copies the other. The project's procedure is `docs/collaboration-workflow.md` in that project.
- `agora-goose-bridge` (2026-11-17, operator instruction): the Skill now carries the delegation policy — the coding agent is the default route for project work (web research about the project, options analysis, low and medium increments are dispatched before the operator is asked), impact tiers decide who authorises a dispatch (low and medium proceed inside the brief; high needs explicit confirmation by the coordinating agent or the operator), every brief and report states its tier and authorisation source, and the operator talks to the coordinating agent only. `docs/34` records the same policy and the decision log; the brief and report templates carry the new fields.
- Skill record cleanup (2026-11-17, operator instruction, merge `e40d1b2`): removed the five per-skill `LICENSE.txt` files (licensing is expressed by the repository-root `LICENSE` and the `license: MIT` frontmatter field; ADR-0021), removed the provenance/origin sections from five ported Skills (`code-review`, `python-tdd`, `spec-first`, `project-workflow-router`, `project-reasoning`), and removed the self-history `## Sources` sections from `github-release-workflow` and `multi-source-research`. `## Sources` sections remain only where content was genuinely adopted from external material (`android-code-review`, `android-dev-tdd`, `android-spec-first`, `sequential-thinking-workflow`, `secret-and-key-handling`).
- Identity, execution context and role (2026-11-12, operator GO): the system template separates supplied identity, main-chat vs isolated-worker context, model-class qualification and current task role; a manually selected model may own the main chat without gaining worker-only restrictions or delegated authority; policy is read before current-stack/role questions; stale memory never overrides it. `docs/33` states schema selectability separately from execution.
- System prompt and role structure (2026-11-12, operator GO): `system-prompt/1-system-template.md` gains an "Operator control and peer roles" section (manual switching, supplied identity, no guessed routes, policy lookup) with no concrete model IDs; `docs/33` gains a generic model-profile structure (Essence, Map, Route and evidence, Connections).
- Bounded-checker role (2026-11-12, operator delegation to fresh-context review): `docs/33` adds an optional bounded-checker tier — checklist-based checks, summaries and a non-authoritative first-pass issue scan; it never replaces or narrows required independent qualified review and is not added automatically. Author–reviewer separation states explicitly that a scan is not review.
- Branch deletion gate (2026-11-12, operator decision): `AGENTS.md` gains a branch-deletion gate — default RETAIN after a verified merge; deletion requires exact-ref identity, a fresh fetch, ancestry or approved squash/rebase evidence, a paginated open-PR check, an expected-SHA conditional remote delete, and an explicit operator GO or an operator-delegated PASS; `docs/33` aligns its cleanup and deletion wording.
- Clarified in `docs/33` that observed facts never grant authorization and cleanup needs separate operator approval.
- Updated task cards for daily sweep freshness, safe graph snapshots, verified backups, bounded replication checks, local-only sync proposals, Skill mirror mapping, observability evidence, and upstream checkpoint handling.
- Audit fixes (2026-11-12): `multi-source-research` Dependencies now list conditional routes; `tasks/drift-watch-daily.md` now matches the live daily lite run (all seven days, graph snapshots through validated scratch copies, no content diff); `tasks/self-improvement-retrospective-weekly.md` adds the architecture-audit and working-state inputs and the unverified-status rule; `tasks/README.md` index lists the monthly audit.
- `context-management` (2026-11-10): the catalog description and the first `Load when` bullet now mandate loading before preparing a subagent brief or initiating delegation (short-task and domain-Skill exclusions apply only when no handoff is involved), and a responsibility boundary separates kernel briefing rules, `model-escalation-protocol` budgets, and this Skill's transfer-fidelity/access/lifecycle scope. Resolves an observed miss where the Skill was not loaded before a delegation.
- `multi-source-research` (2026-11-10): new `External input digesting` workflow step — long-form external inputs that yield adoption candidates or durable conclusions get a provenance-marked digest (source, dates, input form, claim locators, source claims vs. verified facts vs. interpretations, adopt/modify/reject candidates) before use; persistence routes through `memory-master-index`, procedural adoption through `self-improvement-loop` and `skill-governance`; digest-only extraction requires no research Level. New first `Load when` bullet; catalog description extended.
- Worker retention (2026-11-10, operator request): the System template, `context-management` §7, and the `agents/` templates now retain workers until the operator confirms overall task completion, with explicit early-release authorization; retention grants no additional execution, slots, spawn attempts, or permissions; slot conflicts require an explicit release-or-defer decision; continuation requires refreshed context and rechecked permissions; a retained worker is never an independent reviewer of its own artifact. Supersedes the 2026-11-01 mandatory delete-on-delivery rule.
- `coding-loop` §4 (2026-11-10): the one-off scheduled-task review fallback was removed — scheduled Tasks and Loops are not review fallbacks (conflict with the kernel `task_create` policy); when no qualified fresh-context reviewer is available or the budget is exhausted, the work is reported as unreviewed. The reviewer prompt contract now carries the reviewed revision or content hashes, and a verdict covers only the inspected artifact state.
- `agents/README.md` (2026-11-10): lifecycle principle renamed to spawn → wait → verify → retain-or-release per the kernel policy; the review-fallback pointer now requires reporting unreviewed work instead of the removed one-off task fallback.
- `agents/context-quarantine.md`, `agents/fresh-review.md`, `agents/research-fan-out.md` (2026-11-10): deletion-on-delivery steps replaced with kernel lifecycle-policy references, retained-worker caveats (quarantine persists; refreshed continuation context; retained conclusions are not automatically current; a retained reviewer is not fresh).
- `tasks/self-improvement-retrospective-weekly.md` (2026-11-10): the reviewer step and hard rules aligned with the kernel worker lifecycle policy — the reviewer is retained or released per policy instead of deleted immediately after the verdict.
- `AGENTS.md` (2026-11-10): the Definition-of-done review bullet now requires an approved reviewer mechanism and reports unavailable review as unreviewed instead of the removed one-off task fallback.
- `tasks/self-improvement-retrospective-weekly.md` (2026-11-10): Reads and workflow now cover operator substrate notes (`pending-delta` files) and a dedicated strategic-assessment report section — stated variants including keeping the current approach, facts vs. hypotheses, verified vs. unverified, and a scope-coverage assessment for recurring cross-repository optimization; the section changes no permissions, limits, or approval gates.
- `tasks/self-improvement-retrospective-weekly.md` (2026-11-10): the hard-rules text now mentions the task's single narrow diagnostic memory-edit exception (fixed rules, max 1 attempt) instead of an unqualified read-only statement.


- `model-escalation-protocol` (2026-11-09): §6a role-tier placeholders aligned with the §6 tier vocabulary — `<approved specialist>`, `<approved structured worker>`, `<approved light worker>` instead of capability-level `<strongest approved model>`/`<mid-tier model>`/`<cheap model>`. Resolves the mirror-check drift finding from 2026-11-08/09; direction decided by the operator (the local role-tier formulation is the newer truth; the §1/§6 instance overlay tables and their local notes remain local-only per docs/30).
- System template + `tool-execution-contract` (2026-11-09): skill re-read rule aligned with context loss. Kernel sentence now allows refresh when a Skill's full instructions are no longer available in the current context (e.g., after context compaction); TEC Workflow step 2 replaces the rigid "at most once per conversation" with availability-based reuse. Resolves the conflict the S6 post-compaction probe would have hit; MEP T9 keeps its "without new information" qualifier, so a justified post-compaction re-read is not a violation.
- `android-spec-first` (2026-11-09): catalog description now names it as the entry point of the Android trio and routes to `android-dev-tdd` and `android-code-review`; the trio entry-point hint previously lived only in the removed `tool-execution-contract` routing list.
- `tool-execution-contract` (2026-11-09): the hand-maintained `## Domain routing` skill list was replaced by a short reference to the Skill Catalog in the System prompt (the `<skill_catalog>` wrapper around the `{skill_catalog}` variable; generated from installed Skills). Removes recurring routing-list drift (the new `context-management` Skill was already missing from the list on its merge day); saves ~300 tokens per contract load. Dependency chains and entry points remain in each Skill's own Dependencies section; the section now also states the fallback when the catalog or Skill access is unavailable (catalog is frozen per generation and invisible to the compactor). The tool list and official manual stay authoritative for tool names.

- ADR-0022 supersession recorded (2026-12-04, operator GO): the controlled Git-operations decision is withdrawn because its adopted Skill, `docs/38` and `docs/39` were removed in GOOSE-CLEANUP; there is no successor ADR and the applicable rules live in `docs/33` and `AGENTS.md`. `decisions/README.md` mirrors the status. `scripts/growth-baseline.txt` annotates its six retired entries in place instead of removing them, because `scripts/check_growth.py` is add-only and fail-closed.
- System template made route-neutral (2026-12-05, operator GO): `system-prompt/1-system-template.md` names "the approved worker route" instead of Goose, including the section title; no rule, permission, budget, GO gate, evidence or review requirement changed, and the repository template is not deployment evidence (the app paste remains operator work).

### Added
- Stack owner/derivation map v1 in `docs/0-overview.md` (STACK-UNIFY phase 1): an explicitly non-authoritative index mapping artifact classes to their canonical owner documents across the Agora and Goose layers, with optional/unverified rows for Manus (external research, `docs/36` draft) and an Obsidian operator vault, each naming the owner, the public/private boundary and the derivation/verification path. Navigation only; no rule, permission or owner changed.
- Worktree-based isolation for parallel Goose dispatches (scripts/goose-worktree.sh) with the coordinator merge-back procedure.
- Parallel review-and-fix pipeline (2026-11-21, operator decision): medium and complex changes run R1 specialist review (medium-high reasoning, exhaustive findings) → parallel fix round (two light-route worker runs with forced sequential-thinking Skill and MCP, disjoint file scopes, findings plus further fixes in the same round) → R2 review → parallel final round → closure by one delegate on a low thinking budget (at most medium). Adds thinking-budget rules (closure low, parallel analysis/fix medium-high), per-run context packs with explicit disjoint file ownership and structured result blocks, coordinator merge rules, and a critical-infrastructure fan-out ban (authentication, secrets, deploy keys, CI, system services, exchange, gateway). Applied to the `model-escalation-protocol` and `agora-goose-bridge` Skills and `docs/34`; repository changes do not establish deployment.
- Swarm roles and Terra last-instance routing (2026-11-21, operator decision): default work, coordination and implementation routes are GLM Flash / Luna; Terra is reserved for last-instance escalation and qualified independent review only; Goose builtin `delegate` subagents are permanently allowed for orchestrators on the light routes within brief caps (small max_turns, restricted extensions, working directory inside the parent, no nested delegates, evidence-only output) and every delegate counts against the unchanged task budget (six delegated-context attempts / four running per task; review cap two rounds); per-dispatch USD figures stay UNVERIFIED until an operator-supplied price table exists. Applied to the `agora-goose-bridge` Skill, its brief and report templates, `model-escalation-protocol` and `docs/34`; superseded role and child-agent wording stays labeled as history.
- `skills/shell/goose-git-ops` (2026-11-21, operator decision): controlled Git-operations workflow adopted from the `docs/38`+`docs/39` proposal drafts — the agent prepares an immutable operation package and requests commit/push/merge through a controller, fresh gate context, and an isolated broker; gate `PASS` is never permission. Advisory mode only until the broker infrastructure is implemented and independently verified (ADR-0022); manifest counts updated (36 skills, 23 ADRs).
- `skills/coordination/agora-goose-bridge` (2026-11-20, operator request): the Skill then matched the operating reality (delegated-subagent authorisation superseded 2026-11-21: Goose delegates are permitted only for light-route orchestrators within brief caps) — swarm role table (swarm lead / builder / qualified reviewer / mechanical worker / free-tier researcher) with assignment rules, the six-attempt / four-running-contexts coordination budget with spend discipline (pre-flight scope check, dispatch sizing, brief economy, cheapest-sufficient-route, two-numbers budget), explicit delegated-subagent authorisation and time bound in the brief template, a delegated-subagents line in the report template, and matching verification and forbidden-behavior items. `docs/34` decision log records the change.
- `system-prompt/1-system-template.md` (2026-11-20, operator instruction): template synced with the operator-approved deployed system prompt — six-attempt / four-running-contexts coordination budget, "Agora, Goose, and Manus" division with free-tier-first external research (use-class recording, per-task credit checks), "Spend discipline" section (two-numbers budget policy, cheapest-sufficient-route, pre-flight scope checks, dispatch sizing, track/analyze/improve loop), and "Roles and handoffs" with the standing project-decision delegation; instance-specific values are placeholders resolved by the instance overlay. The 2026-11-06 two-attempt default budget is superseded.
- `docs/37` (2026-11-20, operator instruction): dispatch spend discipline and spend observability — the two-numbers policy (provider hard cap vs lower daily working target), cheapest-sufficient-route rule, brief economy, coordinator pre-flight scope checks, dispatch sizing against timeout kills, free-tier external research agent first, and the track/analyze/improve observability loop backed by per-request token logging in the local forward proxy. Token prices are unverified; cost estimates require an operator-supplied price table.
- `docs/34` (2026-11-20): lessons from a full-cycle dispatch day — swarm parallelism with disjoint scopes, pre-flight scope checks, dispatch sizing, explicit subagent authorization in briefs, and the role of failed reviews in the process.
- `docs/36`: preservation draft of a proposed coordinator, coding-agent and optional external-research workflow. It records unresolved accounting, access, spending and review gates; it is not an operating contract or an independently reviewed final architecture.
- `docs/35` (2026-11-17, operator GO): a public, generic adaptation guide for the two-agent operating procedure; it links to the authoritative shared dispatch contract and coding workflow, while keeping project topology, commands, paths, and approved deviations in a private project adapter.
- `docs/34` Part 1 (2026-11-17, operator instruction): a case study of the two-agent working environment. It describes how the reference cloud agent product works according to its own documentation (persistent project workspaces with a master instruction and a knowledge base, file-based skills with progressive disclosure, scheduled and event-triggered routines, parallel decomposition, local execution with permission modes, running against the user's own provider key, and the vendor-stated cost model), what users report about it, and how the local two-agent workflow corresponds: roles, dispatch modes, impact tiers, the brief and report contract, the task cycle, a first dispatch, the record discipline and the operator card. Every community comment is classified before it is used — unmarked opinion, self-promotion, or promotion with a disclosure — and the document states what the evidence cannot prove, including that the forum sample is four threads in one subreddit over ten days (comment dates 2026-11-07 to 2026-11-16) and that no performance comparison with any product was made. The source registry records access dates and the archive used to read the forum material.
- `agora-goose-bridge` Skill (2026-11-16, operator GO, merge `1db96f8`): two-agent workflow between the Agora chat agent and a Goose coding agent — shared brief and proposal report templates, three dispatch modes (execute, ideate, review), and the shared workflow record `docs/34-agora-goose-bridge.md`; `docs/0-overview.md` maps the new document and `manifest.yaml` records the `agent-skill-set` component (inventory_version 7, 35 Skills).
- Light-worker tier (2026-11-11, operator decision): docs/33 role matrix gains a Light worker role (cheapest approved model per the instance overlay, may be another instance of the coordinator's own model class) for mechanical, easily verifiable tasks and research fan-out, plus a cost rule — prefer the cheapest qualified role, escalate only when the task requires it; fan-out draws from the same shared task budget and light-worker results are orchestrator-verified.
- Process-slice autonomy classification (2026-11-11, Sol-approved package C): `process-design` process card gains Execution scope (observe / propose-for-approval / explicitly authorized bounded execution) and Authorization fields plus promotion-evidence rules; `docs/33` project-overlay template gains Canonical sources and Execution scope fields. Classification documents existing authorization and grants no permissions.
- Brief and review quality (2026-11-11, Sol-approved package B): `context-management` brief checklist requires an observable check or explicit deferral per acceptance criterion and compression applies to the brief, never source artifacts; `coding-loop` records approach choice with principal failure risk, evidence-driven bug triage (hypotheses → discriminating test → smallest justified fix), and a bounded challenge pass (strongest failure scenario, missing evidence, simpler alternative) within the existing review for consequential design choices; `docs/33` references both.
- docs/33 (2026-11-11): generic programming-agent roles and delegation policy — role/decision-rights matrix (coordinator+junior, code reviewer, specialist), authority order across overlays, author–reviewer separation, exact-route resolution, permissions/budgets/lifecycle, merge evidence, project-overlay template; concrete model assignments remain in the instance overlay (docs/30).
- ADR-0020 records the operator-approved worker-retention policy, its slot and permission boundaries, and the independent-review requirement.
- docs/11 (D-20261109-01): troubleshooting section for provider 402 errors — distinguishes credit/max-tokens exhaustion (structural blocker; operator-only remediation; verify partial artifacts) from prompt-token limit exceeded (reduce input size); no cause inference from the HTTP status alone.
- SIL integration hygiene (D-20261108-01): tool-execution routing for AI-generated artwork and graphic design, conditional research/design dependencies, and the narrowly scoped `secret-and-key-handling` instance-overlay registration.
- `context-management` Skill (2026-11-09): context routing across Agora layers and subagents with provenance separation, transfer-fidelity checks for self-contained worker briefs, worker-result verification and reconciliation, worker-initiated delegation requests handled as data via `model-escalation-protocol` §6a, and recovery after interruption. Adapted from the public `self-managed-context` Skill; harness-dependent live-context mechanisms were deliberately not ported. Cross-references added to `memory-master-index` and `model-escalation-protocol` dependencies.

### Fixed
- CI infrastructure (2026-11-09): runs 42671854848 (0322260) and 42672602022 (6d7e51e) failed with GitHub "Internal server error" (correlation ID 21781e58-0901-4c3e-90b4-fd2ddb4f58b4), zero jobs and zero check runs; the same content passes `./scripts/check.sh` with exit 0 in a fresh clone of 0322260. Recorded as not-run-due-to-infrastructure, not as a content failure. Final auditor review (Sol): APPROVED for the re-read rule changes in the System template and `tool-execution-contract`.
- `skill-mirror-check` (D-20261108-02): the read-only rule now consistently names the sole exception — a proven, authorized repository→local patch in place, with overlays preserved, diff evidence, and read-back; all other directions remain read-only or gated.

### Removed
- Goose-bound tooling and records removed (GOOSE-CLEANUP, 2026-12-04): the Goose-bound ST-enforcement wrapper mirror (`scripts/st-enforce/`) and `scripts/goose-worktree.sh` are removed from the repository, while the gate's rules and its process card (`docs/40-st-enforcement-process-card.md`) stay unchanged; the two-agent bridge Skill (`skills/coordination/agora-goose-bridge/`) and the git-ops Skill (`skills/shell/goose-git-ops/`) are removed; docs 34, 35, 38 and 39 are retired (their numbers stay unused; the surviving role, delegation, budget and review rules live in `docs/33-programming-agent-roles.md` and the system template) and the document map (`docs/0-overview.md`, `README.md`) no longer lists them; and the policy text in `AGENTS.md`, docs 14, 29, 33, 36, 37 and 40, the `coding-loop` and `model-escalation-protocol` Skills and the weekly retrospective task card is now route-neutral (`Goose` becomes `the worker agent`) with no rule, gate or requirement relaxed. `manifest.yaml` drops the `st-enforce-wrapper` component and records 35 Skills and 36 architecture docs (inventory_version 9). Repository changes only; no deployment.

## [1.5.0] - 2026-11-06

Maintained against the Agora app v2.2.x baseline; routing and
worker-delegation behavior require validation in the target instance.

### Changed
- Budgeted coordination in the kernel template (ADR-0019, operator request):
  a default delegation budget per user task (at most two spawn attempts
  including failures and reviews, one running worker, continuation never
  resets it, no bypass via tasks/loops/providers/direct APIs), early role
  routing via `model-escalation-protocol` before solving expert categories,
  no unqualified inline fallback for expert work, and an explicit
  no-override rule for unqualified coordinators. The template states that the
  application client keeps its own permission and budget rules; prompt
  budgets are behavioral guards, not enforcement.
- `agents/README.md` principle 6: inline fallback only inside the current
  model's approved role; work outside it is reported as partial/unverified
  and handed back; no fallback may bypass a delegation budget. New
  principle 8: worker-initiated delegation requests are proposals the
  orchestrator validates within the shared budget (no worker-to-worker
  chains; contract in `model-escalation-protocol` §6a).
- `model-escalation-protocol`: new §6a (generic role tiers with placeholders,
  the delegation-request JSON contract, one shared budget for all
  delegation) and T2 semantics (stop local attempts; delegate only with
  remaining operator-approved budget, otherwise hand back).
- `skills/coding/coding-loop`: spawn attempts and review rounds count
  against the operator-approved delegation budget; the one-off task fallback
  covers tool absence, never budget bypass.
- docs/3: the System paragraph lists the budgeted coordination rule with
  ADR-0019 as its rationale.
- Skill-loading idempotence (root-cause fix for redundant `skill_read` loops
  observed on a literal-following model): the kernel memory gate now reads
  its Skills once per conversation ("if they are already in context, proceed
  without re-reading"); `agora-coordinator` Bootstrap runs per conversation,
  not per generation, and skips completed steps; `tool-execution-contract`
  caps each domain Skill at one load per conversation; `language-fidelity`
  Verification clarifies that the written file — not the gate Skills — is
  re-read. `model-escalation-protocol` gains trigger **T9** (redundant
  successful calls) as the detection net for any remaining loop.

### Added
- ADR-0019: budget-capped expertise routing with worker-initiated delegation
  requests; decisions index and manifest counts updated.
- docs/16 §15 update (2026-11-05): source-verified subagent toolset mechanics
  (inherited tool context; only agent_* tools and conversation recall are
  runtime-excluded; no per-spawn scoping; global skill toggles) and the
  brief-level worker profile (ADR-0018, agents/ principle 7).
- `tasks/upstream-watch-weekly.md` card: weekly read-only watch of the
  upstream application repository (releases, commits, tracked issue
  reactions, open pull requests) with material-finding-only notifications;
  manifest task-cards count updated.
- `agents/` principle 7 (scoped skills in the brief): every subagent brief
  declares its skill scope — default none, named Skills only when the
  procedure benefits — and all three templates carry the explicit
  skill-scope line. Grounded in source verification of the v2.2.0 subagent
  toolset (no per-spawn scoping; the catalog is inherited via the prompt
  template; skill access is global-toggle only).
- ADR-0018: worker capability scope lives in the brief until the runtime
  provides per-spawn scoping; the shared skill catalog stays the single
  source of truth (no worker namespace), skill writes remain forbidden to
  workers, and worker-question escalation is owned by the orchestrator.
- New `design` family with two Skills: `graphic-design-art-director` (brief,
  visual direction, vector and print production, verified handoff) and
  `ai-drawing-workflow` (CPU-only generation pipeline for print-ready
  line art and pencil sketches, A-series 300 dpi outputs, mandatory visual
  verification). Both are generalized, anonymized procedures; instance paths
  and model picks stay in the deployed overlay.
- Daily drift-watch task: a fast detector of Skills drift (repository ↔
  deployed store ↔ remote/local `main`) with a count invariant and a
  find-only notification policy; the weekly mirror-check remains the
  classification and repair authority.
- `agents/` library: reusable subagent task templates — `fresh-review`
  (fresh-context review of consequential results, generalizing the coding-loop
  reviewer contract), `research-fan-out` (bounded research delegation per
  independent sub-question), and `context-quarantine` (read-only analysis of
  context-heavy side tasks), plus a README defining delegation triggers, the
  spawn → wait → verify → delete lifecycle, and the rule that a subagent
  verdict never substitutes for an approval gate. Manifest gains the matching
  `agent-templates` entry.
- `secret-and-key-handling` Skill (shell family): secrets and keys are
  generated and rotated only through scripts (CSPRNG, ssh-keygen), never
  written or displayed by the agent; script outputs are limited to
  fingerprints, application happens through applier scripts, and delivery to
  operator devices carries exactly one current version. Includes repository /
  deploy key rules (one key per repository, Ed25519, fingerprint verification,
  platform-side registration by the operator) and honest limits (sudoers
  narrowing is the full wall, not this pattern).

### Changed
- Subagents: no user interaction from workers — every brief in `agents/`
  (new README principle plus a hard rule inside all three task templates)
  and the kernel coordination sentence now forbid a subagent from calling
  `ask_user` or creating/deleting Tasks, Loops, Skills, or memory; an
  isolated worker reports open questions and needed decisions in its final
  result instead. Trigger: observed 2026-11-03 — one spawned subagent
  reported the full agentic toolset (`ask_user`, task/loop management,
  memory/skill create-or-delete), so a blocking popup from a worker stalls
  the orchestrator's wait and the user's cycle; the policy is fail-safe for
  workers with narrower toolsets.
- System template: the opening names the assistant a coordinator of subagents
  and adds the coordination sentence — drive multi-step work through the lean
  ReAct loop, maintain the to-do list (record items, keep them current, check
  them off as each step completes), delegate suitable subtasks to subagents
  instead of doing everything inline, and delete every subagent once its task
  is done. Operator request: the agent under-used subagents and skipped
  to-do-list upkeep; cleanup of finished subagents is now explicit kernel text.
- Skills: delegation wiring for subagents — `multi-source-research` may
  delegate bounded fan-out via `agents/research-fan-out.md`, `coding-loop`
  points to the generic `agents/fresh-review.md` contract, and
  `agora-coordinator`'s Subagents row reflects the verified state with a
  pointer to the templates. `docs/16` §15 records the practice: Skills
  orchestrate subagents; they do not replace them.
- System template: the two subagent sentences refined after a fresh-context
  review (verdict KEEP-WITH-FIXES) — delegation triggers are thresholded
  (independent, parallelizable, or context-heavy work; small sequential tasks
  stay inline), deletion requires a delivered result and a prior wait with a
  rejected deletion noted rather than retried, review briefs must be fully
  self-contained, evidence is verified against primary artifacts, and a
  subagent verdict never substitutes for an approval gate or a governance
  Skill.
- System template: one sentence in the tool-use paragraph now asks the model
  to delegate the judgment of consequential results (code, deltas, memory or
  Skill edits, security-sensitive claims) to a fresh-context subagent when the
  toolset provides one — the reviewer receives only the task text, never the
  author's reasoning, and is deleted after its verdict. `AGENTS.md` Definition
  of done gains the matching bullet. Rationale: fresh-context review was
  already mandatory inside `coding-loop` and the weekly retrospective task, but
  ordinary chat work had no review discipline; self-certification is the known
  weak point of agent-run verification.
- Skills: declared previously missing dependencies (`coding-loop` →
  `process-design` and `self-improvement-loop`, `skill-mirror-check` →
  `github-release-workflow`), added the `process-design` row to the
  tool-execution-contract domain routing, and normalized two Skill
  references in the coordinator workflow (dropped `.md` suffixes).
  Mechanical hygiene from the weekly audit; no decision rules changed.
- System template: friendly, collegial register as kernel text — an informal
  user always gets their language's informal second person (imperatives
  included, never the formal pronoun); agentic runs keep the lean ReAct loop,
  and the register governs user-facing prose only.
- System template: model self-identification opening — the kernel opens with
  `You are <current_model_id>{current_model_id}</current_model_id>, …` so every
  response names the model that produced it (multi-model routing); keep the
  wrapper only with an app version that offers the variable in its editor.
- Weekly retrospective (v5): self-review of the task's own prompt (at most one
  procedural `SELF:` delta; the permission scope may only be tightened, never
  widened) and a read-only live-task audit (`task-drift` findings:
  card↔instance drift, ghost tasks, schedule collisions, tool-name drift in
  prompts).
- Weekly stack observability (v8): upstream release check of the agent
  application (metadata-only API read) against the compatibility baseline; a
  newer upstream becomes a decision-log proposal, never an autonomous upgrade.
- docs/11 troubleshooting: SSH device may require a host-key re-pin (trust-and-pin
  step) after an app upgrade; adding a client key does not resolve the
  `HostKey has been changed` error — a client key is a client identity, not a
  host-key pin. Verify server fingerprints from an independent transport before
  re-accepting.
- Weekly retrospective: delta proposals receive a delegated fresh-context
  review before the operator gate (one read-only subagent, verdict in the
  final message, at most 2 attempts, graceful degradation) and the analysis is
  structured with the sequential-thinking Skill; the task card and docs/29 now
  carry both steps.
- Weekly repository sync: task card aligned with the live task — manifest
  drift check, task-card scope, the local repository-graph snapshot (never
  committed), and the mandatory check.sh gate.

### Fixed

- tool-execution-contract Skill: the `Asking the user (ask_user)` section is
  now actually present in the Skill text — the v1.4.0 port recorded the
  section (docs/8 carries the docs-side part), but the Skill file had been
  left without it; text ported from the deployed Skill.

## [1.4.0] - 2026-10-31

Tool-name canonization to the canonical v2.2.0 forms with an app v2.2.x
compatibility baseline; file-based active memory replacing injected Active
Memory (ADR-0017); the coding-loop Skill and docs/32 (ADR-0016) with subagent
reviewer mechanics; external-skills policy; credential hygiene and
connectivity audit in the weekly observability loop; system-template
compression.

### Changed
- Canonical tool names: repository texts updated from pre-2.2.0 legacy names
  (`read_skill_file`-style) to the canonical v2.2.0 forms (`memory_*`, `skill_*`,
  `task_*`, `conversation_*`, `shell_*`); historical mentions kept verbatim
  (docs/20 version table and incident record).
- `update_active_memory` references resolved: no Active Memory update tool
  exists from v2.2.0 (file-based AM per ADR-0017).
- Compatibility: maintained against Agora app v2.2.x (canonical tool
  names, `ask_user`, todo tools, subagents); the app license from v2.2.0 is
  GPL-3.0 — this repository stays MIT.
- docs/16: marked partially delivered — app v2.2.0 Subagents cover bounded
  manager/worker delegation; run-time profiles and the capability registry
  remain open.
- coding-loop: second-agent review's primary mechanism is a subagent
  (spawn → wait → delete; verdict in the final message); the one-off
  scheduled task is demoted to an explicit fallback when subagents are
  unavailable; review prompt contract covers both variants.
- System template refactor: persistent-write gate and tool-call paragraphs
  compressed (kernel keeps trigger, routing, read-back, approval scope —
  ADR-0003); four sentences adopted from the upstream v2.2.0 default (math
  delimiters, tool necessity, capability claim, device naming); docs/20
  normative quote synced.

### Added
- `ask_user` user-interaction family: new section in `tool-execution-contract`,
  new section in docs/8, capability rows in `agora-coordinator` (ask_user, todo
  tools, subagents).
- Credential hygiene and connectivity audit in the weekly observability loop:
  docs/8 section (metadata-only credential inspection, hard blocklist, report
  self-scan) and task-card additions (connectivity step across four stack
  nodes, architectural deltas in the meta-review).

- New Skill `skills/memory-governance/file-based-active-memory/SKILL.md`: content
  policy and read/write discipline for the working state file that replaces
  injected Active Memory (file-based active memory); ADR-0017; docs/4 rewritten
  as the file-based-AM design; manifest skill-set 25→24, decision-records 17→18.
- New Skill `skills/coding/coding-loop/SKILL.md`: goal-based coding loop (spec
  gate, small increments, tested steps, second-agent review, bounded fix
  rounds, anti-reward-hacking guards). New `coding` family with Treat line,
  TEC domain routing row, manifest skill-set 27→28.
- New `docs/32-coding-workflow.md`: the coding layer — loop in practice,
  scripts-repository versioning pattern, per-effect-class testing policy;
  ADR-0016 (human-gated coding loop as a Skill); routing in docs/0 + README;
  manifest docs 31→32, decisions 16→17.
- coding-loop Skill: reviewer mechanics specified — the fresh-context reviewer
  is a one-off scheduled task (self-contained prompt, single review file,
  deleted after the verdict is verified, must not recur); a Loop or a
  same-conversation re-read does not count as a fresh context (D-20261030-03).
  Task-management tool names (`create_task`/`delete_task`/`list_tasks`) named
  with a defer note to the current toolset. Review-task prompt contract added:
  the creating agent owns the reviewer's prompt (role, reads, checks, single
  write target, hard rules — fill-in template; missing item = task not ready
  to create).

### Changed

- Memory gate (kernel sentence, docs/20) and the memory-governance Skills:
  current-status writes route to file tools via `file-based-active-memory`; the
  maintained instance no longer uses injected Active Memory
  (`update_active_memory` unused); docs/1, 2, 3, 5, 6, 13, 18, 22, 30 aligned.
- coding-loop Skill hardening from the first dogfood run (D-20261030-04):
  spec gate now requires a test path per behavior and malformed-input
  coverage; reviewer mechanics add the shell-time rule for the cron (`date`,
  never conversation context; verify `next_run_at`), diff freshness proof,
  final-content attachment for edits, immediate task deletion after the
  verdict (one-off crons recur yearly), a two-sleep-check wait pattern, a
  fix-round review policy (minor fixes = re-tests; behavior/spec fixes =
  fresh re-review), and independent second-method verification at the
  acceptance gate.
- `docs/32` testing policy: test framework convention added (standard-library
  `unittest` default, `python3 <test>.py`).

### Changed

- `docs/5-skills.md`: new External Skills Policy section — default no-import,
  SIL-signal-gated exception, permissive-license check, adapt-never-verbatim
  pipeline (ADR-0015 cross-reference).
- `docs/32`: boundary note — trivial mechanical tweaks to mirrored scripts
  (for example source-list edits) follow the change procedure and testing
  policy directly; the full coding loop is for spec-driven implementation.
- `skills/memory-governance/file-based-active-memory/SKILL.md`: Verification
  extended — status bullets referencing a detail source are verified against
  that source before propagation (observed failure 2026-10-31).

### Removed

- Retired Skills `active-memory-design` and `active-memory-authority` (the
  file-based-AM switch; their invariants moved into `file-based-active-memory`).
- Removed the `active-memory/` template and example (injected-AM templates;
  content recoverable from git history).
- Removed the repo-only `skills/examples/` family (two minimal format demos
  and the event photo-sharing operator template): zero local use, removes
  the 28-vs-25 skill-count mismatch and the weekly mirror-check repo-only
  exception; content remains recoverable from git history. Manifest skill-set
  28→25; mirror-check coverage clause and docs/2 example note updated.

## [1.3.0] - 2026-10-30

Checker hardening and privacy purge, process-design Skill, night task
schedule, self-improvement loop v3.1 (full-catalog audit + outcome
tracking), repo-graph observability loop.

### Added

- New Skill `skills/coordination/process-design/SKILL.md`: specification-first
  design of repeatable, safe, and stable processes (process card template,
  per-step verification, loud failure, rollback, review cycle) plus rendering
  of an external one-page methodology artifact derived from the same source.
  Refined from research before release: last-validated card metadata,
  escalation criteria, per-step freedom levels, notification tiers and
  hygiene, and a supervised first-run validation rule. Added script safety
  gate: static scan of agent-written scripts, dry-run default, test on a
  copy, read-only inputs, checksum proof of untouched input, atomic writes.

- `check_format.py` now resolves `Dependencies` entries: every backticked
  reference must match an existing Skill directory
  (`skills/**/<name>/SKILL.md`).

- `privacy_scan.py` extended: Czech-prose detection outside code fences
  (3+ diacritic glyphs per line; the repository is English-only) and
  versioned model-identifier patterns (product names like "Claude Code"
  do not match — a digit is required).

- `skill-mirror-check` Skill + weekly task card — verifies that deployed local
  Skills match the repository source of truth (fresh read + diff per Skill,
  classified as content drift / expected overlay / cosmetic); prevents
  instance drift from being misattributed to repository text and triggering
  nonsense repository fixes.

- Two previously local-only Skills published: `skill-governance` and
  `llm-model-evaluation` — closes dangling dependencies in `agora-coordinator`
  and `self-improvement-loop`.

- `memory-tool-reference` Skill published — ported from the local instance,
  reformatted to the SKILL.md layout, and wired into memory routing
  (`memory-master-index` Dependencies, `tool-execution-contract` Domain
  routing).

- `memory-audits` Skill: quantified staleness scoring (fresh ≤ 30 days,
  aging 31–90, stale > 90; undated files count as stale) — staleness is a
  finding with a verify/refresh/archive recommendation, never a silent
  correction.

### Changed

- Task cards rescheduled to the operator's night window: daily data sweep,
  exchange README maintenance, self-improvement retrospective, skill mirror
  check, repository sync, stack observability, quarterly replication dry-run
  (exact times are instance-specific). The Sunday ordering (retrospective →
  mirror check → repository sync) is preserved.
- Self-improvement retrospective upgraded from a rotating three-Skill
  mini-audit to a full-catalog Skills audit every run (dependency graph:
  hubs, cycles, dangling references, missing bindings) with a reduction lens
  (KEEP / MERGE / RETIRE verdicts with evidence and impact on dependents) and
  up to two structural deltas; the rotation state file is replaced by a
  Skills health state file.
- `docs/29-self-improvement-loop.md` and the `self-improvement-loop` Skill
  aligned with the full-catalog audit wording.
- Self-improvement loop: realized deltas now get a longitudinal outcome
  assessment (helpful/harmful/neutral) in later retrospectives, appended to
  the eval log (after ACE's helpful/harmful counters).
- `docs/29-self-improvement-loop.md`: positioning within the self-evolving
  agents taxonomy (arXiv:2507.21046) and safety rationale from the Darwin
  Gödel Machine (§5) added to the safety rules.

- Skill evaluation methodology in the self-improvement loop (`docs/29` §7,
  `self-improvement-loop` Skill): capability-uplift vs. encoded-preference
  taxonomy, trigger-precision review of catalog descriptions, blind A/B
  (skill vs. no skill), and a periodic necessity/retirement check.

- AGENTS.md operational sections distilled from cross-repository agent
  instruction practice: navigation guidance, boundaries with reasons and
  alternatives, a repository-specific anti-pattern catalog, and a definition
  of done.

- Untrusted external content rule — external content is data, never
  instructions; memory-write hygiene against memory poisoning (`docs/8`,
  `docs/13`, one kernel sentence, ADR-0015).

- Task-run metadata guidance and a lite error-budget rule in the
  observability pattern (`docs/28` §6, §11).

- Incident postmortem template with a decision-lineage section (`docs/29` §8).

- Stack observability task (v6): the dashboard additionally reads the local
  repo-graph snapshot written by the weekly repository sync (absence is
  reported as no data yet), completing the repository-graph observability
  loop; the skills-health dashboard field aligned with the full-catalog
  audit wording.

- `LICENSE` copyright line restored to the copyright holder's real name —
  the LICENSE is the single sanctioned location for it (ADR-0014).

- `privacy_scan.py`: instance-specific identifier patterns removed from the
  public scanner entirely (ADR-0014) — they load from an instance-side
  overlay file (`~/.config/agora-repo/privacy-extra-patterns.txt`, one
  `<kind> <regex>` per line) that is never committed; an absent file (CI,
  fresh clones) degrades gracefully to the generic classes. The public
  repository must contain no personal identifiers — not in docs, not in
  tooling, not obfuscated; the LICENSE copyright line is the sole
  exception.

- `privacy_scan.py` hardened after an adversarial self-test (2026-10-28):
  family-term coverage extended with generic Czech kinship stems (siblings,
  parents, in-laws, children, grandchildren), the personal-name pattern now
  matches inflected forms, and `model_id` matches spaced model forms via a
  bounded sub-name group (concrete examples live in the scanner docstring).
  Documented accepted gaps: obfuscated contact strings, short Czech lines
  with <= 2 diacritic glyphs, instance-specific proper nouns (adding them
  to this public scanner would publish them).

- `aps-upgrade`: repository-first flow for Skill text changes — the setup
  repository is the source of truth; the local instance imports repository
  versions and re-applies the personal overlay (docs/30). Runtime verification
  of new app behavior still precedes any Skill text change.

- `model-escalation-protocol`: Load-when narrowed — the first bullet now
  requires a preventive T7 condition (irreversible action, multi-file
  refactor, 3+ mutually dependent unknowns, money/publication/career) or an
  already-fired trigger; routine multi-step tasks are covered by
  `sequential-thinking-workflow` + `tool-execution-contract` alone
  (D-20261028-04; dogfood eval pending).

### Fixed

- Dependency and format consistency across Skills: `.md` suffixes in
  `self-improvement-loop` Dependencies, prose Dependencies sections
  (`multi-source-research`, `sequential-thinking-workflow`), self-referencing
  description prefixes (`language-fidelity`, `model-escalation-protocol`),
  missing cross-links (`agora-coordinator` → memory audit routing,
  `github-release-workflow`/`cad-spec-driven-workflow` →
  `shell-and-device-operations`), and extended Domain routing in
  `tool-execution-contract`.

- `memory-file-operations`: restored the Saved Memory file taxonomy
  (living topic file / session log / hybrid / buffer with write triggers) that
  was lost during generalization; the local instance relies on it for
  session-log naming and living-file maintenance.

- Broken external MADR link in `decisions/README.md` — now points to the
  official project page (https://adr.github.io/madr/). External URLs are not
  covered by `check_links.py`; they are covered by the quarterly replication
  dry-run.

- Skills deep-audit fixes (2026-10-28): `docs/5` coordinator composition
  diagram updated to the current six dependencies (stale "local instance
  Skill" note removed; peer dependency cycles documented as intentional);
  `tool-execution-contract` Domain routing further extended by
  `language-fidelity`, `model-escalation-protocol`, `llm-model-evaluation`,
  and `aps-upgrade`; description capitalization (`language-fidelity`,
  `model-escalation-protocol`), `memory-master-index` H1 title,
  chronological Sources order in `github-release-workflow`, and a trimmed
  catalog description for `self-improvement-loop`.

## [1.2.0] - 2026-10-27

P2 milestone: SKILL.md layout, CI gate, platform layer, replication golden task.

### Added

- `.github/workflows/check.yml` — CI gate running `scripts/check.sh` on push
  to `main` and pull requests; least privilege, no secrets (ADR-0010,
  supersedes the CI deferral in ADR-0005).
- Skills migrated to the Agent Skills (`SKILL.md`) layout: one directory per
  Skill under `skills/`, YAML frontmatter (`name`, `description`, `license`)
  plus the existing 10-section body (ADR-0011); `check_format.py` now
  validates frontmatter, naming rules, and description consistency.
- ADR-0012 — the repository remains public; sensitive material belongs to the
  private instance overlay, not this repository.
- `agora-coordinator` Skill now routes systemic findings (repeated failures,
  drift patterns) into the self-improvement loop as evaluated deltas instead
  of ad-hoc direct edits.
- `platform/` — parameterized host-level systemd unit templates (MCP server,
  sequential-thinking bridge, exchange watcher service + timer) with an
  install manifest and `docs/31` (ADR-0013, minimal scope per the dry-run
  gate); the privacy scan now covers `.service` and `.timer` files.
- Golden task: a quarterly replication dry-run (fresh-agent simulation over a
  clean clone) is now a scheduled task; card in `tasks/` (docs/29).

### Fixed

- Stale Skill references after the SKILL.md migration (`docs/5`, `docs/20`,
  `docs/21`, `docs/28`) and CI-era drift: README status line, `docs/29`
  verification step, `tasks/repo-sync-weekly` card, and the
  `github-release-workflow` Skill now reflect the CI gate; the coordinator
  Skill capability table was re-verified against runtime.
- Kernel Skill naming: the System template memory gate and the `docs/20`
  normative text now quote repository-layout Skill names (directory names, no
  `.md` suffix), consistent with the import rule in `docs/2`; the `docs/5`
  naming note explains store suffix differences (both forms resolve in the
  maintained instance — verified 2026-10-27). Replication dry-run GAP-2.
- `manifest.yaml`: glob sources carry machine-checkable `files` counts
  (inventory v3) and a new `check_inventory.py` enforces them in `check.sh` —
  the inventory no longer drifts in prose (replication dry-run GAP-1).
- `docs/2` and README: tool names quoted by the kernel gate are documented as
  app-version-coupled, with import-time re-verification guidance.

## [1.1.0] - 2026-10-27

P1 milestone: validation, inventory, and decision records complete.

### Added

- `manifest.yaml` — machine-readable component inventory (source → deployment
  target) for drift detection; the privacy scan now covers YAML files too.
- `decisions/` — architecture decision records (MADR-lite): 8 seeded ADRs
  (add-on-layer policy, docs numbering, kernel rules, tool-call budget,
  validation-as-code, MCP transport, inventory, task cards) + format index.
- `docs/30-instance-overlay.md` + ADR-0009 — instance overlay pattern:
  public generic base ↔ private localized instance, derivation and export
  rules, privacy gates.

### Fixed

- `docs/2-installation.md`: added a prerequisites section (python3/git/bash for repository validation); replaced the stale partial Skill table with the flat-name rule (file name without `.md`), so the document no longer drifts when Skills are added.
- `AGENTS.md`: documented the validation prerequisites.

### Changed

- `skill-mirror-check`: drift policy now encodes the operator's standing
  authorization (2026-10-28) — on confirmed content drift with the repository
  clearly newer, the repository version is re-imported into the local store
  in place, recorded with diff evidence; repository ports and ambiguous
  directions still require operator GO. Weekly task card aligned.

## [1.0.0] - 2026-10-27

First tagged release: the governance layer as of `main` @ `dfae1bc`.

### Added

- `AGENTS.md` — agent-facing entry point: precedence rule, repository map,
  mandatory conventions, validation entry point.
- `scripts/check.sh` — one-command validation: Skill format compliance,
  personal-identifier scan, relative link integrity.
- `CHANGELOG.md` — this file; versioning policy (semantic version tags).

### Compatibility

- Maintained against Agora app releases from F-Droid; current app baseline is
  the v2.1.x line (see `docs/22-platform-architecture.md`, §6).