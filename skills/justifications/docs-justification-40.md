Owner: coordination role (ST-enforcement gate documentation maintenance)
Overlap / alternatives: `docs/33` covers agent roles, delegation, budgets and author–reviewer separation; `docs/14` covers the adaptive ST workflow Skill. Delta: neither documents the deterministic wrapper gate that enforces ST evidence on dispatches, its audit rules, or its failure and rollback model.
Why an existing doc cannot hold it: `docs/33` is the binding role and delegation contract; a separate process card keeps the gate's own enforcement limits, ledger semantics and deployment status in one place without overloading the roles doc.
Links: `docs/33-programming-agent-roles.md`, `docs/14-sequential-thinking-workflow.md`, `docs/30-instance-overlay.md`, Skill `model-escalation-protocol`, Skill `sequential-thinking-workflow`.
Maintenance owner: coordination role (ST-enforcement gate documentation maintenance)
Expected reader: coordinators and reviewers who dispatch worker runs and must accept or reject dispatch results based on wrapper evidence.
