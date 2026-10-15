# Security

These skills are instruction-only Markdown (no scripts, no network calls, no
dependencies). Risk from installing them is limited to prompt content, not
code execution.

## Reporting

Open a GitHub issue, or email the address on the maintainer's GitHub profile,
for anything security-relevant (a skill instructing unsafe behavior, a
supply-chain concern, a typosquat of this repo's name).

## What these skills do not protect against

- They do not enforce anything at runtime. `policy-authoring`,
  `policy-review`, `agent-threat-model`, and `audit-log-reading` are
  reference/checklist material an agent or human follows voluntarily.
- `agent-hook-hardening` documents how to configure hooks to fail closed,
  but a user or agent with filesystem access can still edit or remove hook
  config, and some hosts' sandboxes don't cover every tool (e.g. a `Bash`
  write can bypass a `PreToolUse` hook scoped to `Edit`).
- None of this repo's content has been audited by a third party.
