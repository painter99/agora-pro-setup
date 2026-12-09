# Growth justification: spend-reporting

Problem: Every conversation that quotes a balance, a daily cost or remaining budget does it from memory, from an earlier message, or from the task ledger, and each source is wrong in a different way: stale, undercounted, or estimated.
Trigger / anti-trigger: Load whenever a money figure will appear (balance, credits, daily spend, task cost, budget decision). Do not load for tasks with no cost statement, or when the operator asks for a historical total from the provider's billing page.
Existing alternatives and overlap: `tool-execution-contract` covers verification of actions, not of measurements; `model-escalation-protocol` covers routing cost, not measurement; no existing Skill names a command or an output form.
Evidence / usage: observed on 2026-12-09: a balance repeated from an earlier message was two cents stale, and a ledger-derived daily figure (0.95 USD) understated the provider's real number (1.50 USD).
Why a skill extension is insufficient: no current Skill owns spend measurement; adding a section to a tooling Skill would leave it unloaded whenever money is discussed outside that context.
Safety / dependencies: reads a provider key from the environment or a file; the key is never printed and never passed in argv. Requires `curl`, `jq` and network access to the provider API.
Eval: two consecutive runs in one session must show a non-increasing balance and a fresh timestamp; `--json` must parse with the documented fields.
Owner: operator (single-user instance).
