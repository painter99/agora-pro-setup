---
name: spend-reporting
description: "Measure provider spend and balance before quoting a money figure: one command, one line, with the measurement time. Never recall a figure from memory or from the task ledger."
license: MIT
---

# Skill: spend-reporting

## Catalog description
Measure provider spend and balance before quoting a money figure: one command, one line, with the measurement time. Never recall a figure from memory or from the task ledger.

## Purpose
Keep every money figure in a conversation traceable to a measurement taken at that moment. A balance or a daily cost changes with every request, so a number that was correct earlier in the session is not evidence now.

## Load when
- the answer will contain a balance, remaining credits, daily spend or the cost of a task;
- the operator asks how much something costs or how much budget is left;
- a budget decision is being made: which route, which model, whether to continue.

## Do not load when
- the answer contains no money figure;
- the task is pure code, text or system work with no cost statement;
- the operator asks for a historical total from the provider's own billing page.

## Dependencies
- shell access to the host that runs the agent stack;
- curl and jq;
- a provider key in `OLLAMA_API_KEY`, or in a readable file given by `OLLAMA_KEY_FILE`;
- the reference implementation `ollama-usage.sh` in this Skill directory.

## Workflow
1. Run `ollama-usage.sh report`. Add `--json` when the value must be parsed rather than quoted.
2. Read the single line: remaining balance, spend since local midnight, seven-day total with average and peak, and the measurement time.
3. Quote the figures with the measurement time, in the operator's language.
4. If the command fails, report the failure and its cause. Do not continue with an older number.
5. For a per-model breakdown run `ollama-usage.sh 7d`, and name the dominant cost before proposing savings.

## Forbidden behavior
- Quoting a balance or a cost from memory, from an earlier message, or from a summary.
- Deriving spend from the task ledger: it records dispatched tasks only, never the conversation.
- Estimating money from token counts by hand; provider prices change.
- Silently falling back to an older figure when the measurement fails.
- Printing the provider key or passing it in a command line argument.

## Verification
- The output carries a measurement timestamp from the current run.
- Two runs in the same session show a non-increasing balance.
- `--json` parses and contains `balance_usd`, `today_usd`, `week_avg_usd` and `measured_at`.

## Output contract
One sentence in the operator's language, carrying the measurement time and three figures:

```
Measured 2026-12-09 13:22 CET: balance 23,3371 USD, today 1,62 USD, 7-day average 5,24 USD/day.
```

A figure without a timestamp is a claim, not a measurement.
