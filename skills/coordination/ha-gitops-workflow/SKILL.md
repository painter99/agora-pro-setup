---
name: ha-gitops-workflow
description: "GitOps change workflow for Home Assistant configuration and server fleet services: repository-first edits, deployment, verification, rollback, and token boundaries."
license: MIT
---
# Skill: ha-gitops-workflow
## Catalog description
GitOps change workflow for Home Assistant configuration and server fleet services: repository-first edits, deployment, verification, rollback, and token boundaries.
## Purpose
Keep the smart-home configuration and server services versioned, reproducible, and auditable: every change lands in the owning repository first, is deployed by the defined mechanism, and is verified against observable output. Prevents untracked edits, configuration drift, and secret leakage. The rule was established by the operator on 2026-12-01: repository edits only; access tokens are for inspection and fine-tuning, never for persistent changes.
## Load when
- changing any Home Assistant configuration, automation, zone, template, or integration setting;
- changing or deploying a server-side service or systemd unit that belongs to a fleet repository;
- creating a new service, script, or automation that will run persistently;
- troubleshooting drift between a repository and the running system;
- rotating or handling access tokens, deploy keys, or per-repo SSH identities.
## Do not load when
- one-off read-only inspection with no persistent change;
- work in repositories unrelated to the home infrastructure (use `github-release-workflow`);
- transient testing that leaves no persistent state (still prefer repo-first for anything worth keeping).
## Dependencies
- `tool-execution-contract` — inspection, approval, retry, and verification discipline.
- `github-release-workflow` — branches, GO-before-push, merge, privacy scan for the setup repository.
- `shell-and-device-operations` — safe shell execution and file operations.
- Context (Saved Memory): the fleet workflow state file (repository roles, tokens, deployed commits, pending items).
## Workflow
1. **Classify the target.** Determine which repository owns the artifact:
   - *HA configuration repository* (pulled automatically by the Home Assistant instance): `configuration.yaml`, automations, scripts, scenes, blueprints, YAML-defined zones and templates.
   - *Server fleet repository* (deployed manually): server-side scripts, systemd services and timers, deployment documentation.
   - If the artifact belongs to neither, decide the owner before editing — never create untracked persistent state. Mirrors of system tooling are not deployment sources.
2. **Edit in the repository first.** Make the change as a commit in the owning repository (topic branch for larger changes). Validate syntax before pushing (YAML parse, Python compile). Scan the diff for secrets, tokens, personal data, and unrelated changes.
3. **Push, then deploy.**
   - HA configuration: push; the instance pulls automatically (check the pull interval). Then apply the required reload (automations reload; note that zones and other start-time settings need a full restart).
   - Server fleet: push; deploy manually to the target paths, preserving owner and mode; for unit changes run `systemctl daemon-reload`; verify the timer state afterwards.
4. **Verify against observable output.** Read back the deployed state (API/entity state, `systemctl` status, diff between repository and deployed copy, and a real end-to-end signal such as a delivered notification). A passing syntax check is not verification of behavior.
5. **Record the deployed commit** in the workflow state file. An untracked running version is a process defect even if it works.
6. **Rollback when needed:** `git checkout` the previous commit, redeploy, re-verify. Keep pre-deployment backups of deployed copies outside the repository, never containing secrets.
7. **Token boundaries.** Access tokens (Home Assistant long-lived tokens, API keys) live outside repositories with restrictive permissions; they are used for inspection, reload, test triggers, and integration setup — never as a substitute for a repository change, never printed, never committed. Rotate on schedule or after exposure; per-repository deploy keys stay isolated (a new repository gets its own key).
8. **Parallel-run before cutover.** When replacing an existing mechanism (e.g., moving a reminder system into HA), run both old and new in parallel until the new one is observed working, then retire the old one as a separate approved step.
## Forbidden behavior
- Never edit Home Assistant configuration through the UI or directly on disk without a repository commit.
- Never edit deployed server files without a repository commit.
- Never commit tokens, private keys, credentials, or personal data; `.gitignore` does not replace content review.
- Never treat a syntax-valid change as deployed without behavioral verification.
- Never let a UI-editable warning for YAML-defined entities tempt a UI override — it is the expected consequence of repository ownership.
- Never disable the old mechanism before the new one is observed working.
## Verification
- Repository and deployed copies match (diff or checksum).
- The change is observable in the running system (entity state, service status, delivered message).
- The deployed commit is recorded in the workflow state file.
- No secrets in the pushed history (scan before push; history cannot be cleanly removed later).
## Output contract
Report: repository and commit, deployment method used, verification evidence (read-back, diff, end-to-end signal), any parallel-run or cutover state, and pending items. Label anything unverified explicitly.
## Hard limits
- One repository per change; do not mix unrelated changes in one commit.
- Restart of the Home Assistant instance only with operator approval (it is a service interruption).
## Repository / context awareness
- The operator's fleet state (repository names, paths, key locations, deployed commits, open items) lives in the Saved Memory workflow state file — read it before acting; this Skill defines the procedure, not the concrete instance data.
- Deployment mechanics may differ per repository (automatic pull vs. manual deploy); the owning repository's README is authoritative for its own flow.
