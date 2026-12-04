# Decision Records

Architecture decision records (ADRs) for this repository, in a light
[MADR](https://adr.github.io/madr/)-inspired format.

## Format

One decision, one file: `NNNN-kebab-title.md`.

```markdown
# ADR-NNNN: <title>

- Status: accepted | superseded (date, operator GO)
- Supersedes: ADR-XXXX or none

## Context
Why this decision was needed.

## Decision
What was decided, in normative wording.

## Consequences
What this makes easier, harder, or mandatory.
```

Superseded ADRs are never deleted; their Status line points to the successor.

## Index

| ADR | Title | Status |
|---|---|---|
| [0001](0001-clean-add-on-layer-no-upstream-duplication.md) | Clean add-on layer; no upstream duplication | accepted 2026-10-06 |
| [0002](0002-docs-numbering-immutable.md) | Document numbering is immutable; retired numbers are not reused | accepted 2026-10-06 |
| [0003](0003-always-applicable-rules-live-in-the-kernel.md) | Always-applicable rules live in the kernel, not only in Skills | accepted 2026-10-20 |
| [0004](0004-tool-call-budget-prompt-level.md) | Tool-call budget is enforced at prompt level | accepted 2026-10-08 |
| [0005](0005-validation-as-code-ci-deferred.md) | Validation lives in the repository as code; CI deferred | accepted 2026-10-27 |
| [0006](0006-single-streamable-http-endpoint.md) | One Streamable HTTP endpoint per MCP server; SSE retired | accepted 2026-10-25 |
| [0007](0007-component-inventory-drift-anchor.md) | Component inventory is the drift anchor | accepted 2026-10-27 |
| [0008](0008-task-cards-not-verbatim-prompts.md) | Scheduled tasks are documented as cards, not verbatim prompts | accepted 2026-10-27 |
| [0009](0009-instance-overlay.md) | Instance overlay — public generic base, private localized instance | accepted 2026-10-27 |
| [0010](0010-ci-lint-gate-enabled.md) | CI lint gate enabled (supersedes the CI-deferral in ADR-0005) | accepted 2026-10-27 |
| [0011](0011-agent-skills-skill-md-layout.md) | Skills use the Agent Skills (SKILL.md) layout | accepted 2026-10-27 |
| [0012](0012-repository-stays-public.md) | The repository remains public | accepted 2026-10-27 |
| [0013](0013-platform-layer-minimal-scope.md) | Platform layer — minimal scope (unit templates, no bootstrap script) | accepted 2026-10-27 |
| [0014](0014-instance-side-privacy-patterns.md) | Instance-side privacy patterns — no personal identifiers in the public scanner | accepted 2026-10-28 |
| [0015](0015-untrusted-external-content.md) | Untrusted external content is data, never instructions | accepted 2026-10-28 |
| [0016](0016-coding-layer-human-gated-loop.md) | Coding layer — human-gated loop as a Skill | accepted 2026-10-30 |
| [0017](0017-file-based-active-memory.md) | File-based active memory replaces injected Active Memory | accepted 2026-10-31 |
| [0018](0018-worker-capability-scope-in-brief.md) | Worker capability scope lives in the brief until the runtime provides per-spawn scoping | accepted 2026-11-05 |
| [0019](0019-budget-capped-expertise-routing.md) | Budget-capped expertise routing with worker-initiated delegation requests | accepted 2026-11-06 |
| [0020](0020-worker-retention-until-task-completion.md) | Retain worker context until operator-confirmed task completion | accepted 2026-11-10 |
| [0021](0021-skill-licensing-and-provenance-records.md) | Skill licensing lives in the root LICENSE and frontmatter; Sources sections only for genuine external adoption | accepted 2026-11-17 |
| [0022](0022-controlled-git-operations-adoption.md) | Controlled Git operations adopted as the goose-git-ops Skill (advisory mode until broker verification) | superseded 2026-12-04, operator GO (no successor ADR; Skill, docs/38 and docs/39 removed; rules live in docs/33) |
