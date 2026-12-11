# vak-agent-skills

Instruction-only agent skills for writing default-deny agent policies,
reviewing them, threat-modelling an agent's tool access, reading a
tamper-evident audit log, and fail-closed hardening of hook configs across
Claude Code, Cursor, Codex, Gemini and Copilot.

These skills are independent of, but informed by, [VAK (Verifiable Agent
Kernel)](https://github.com/muzammil5539/Verifiable-Agent-Kernel-VAK-), which
is **alpha software** with no tagged release yet. They teach the concepts and
file formats, so they're useful with or without VAK installed. Where VAK is
installed, `policy-authoring` and `audit-log-reading` also show how to test a
policy and verify a log with its `vak` command (built from source for now).
Their VAK references were checked against VAK 0.4.0.

A `vak-guard` plugin that runs VAK's checks from PreToolUse hooks is **not
included yet**. `vak check` decides on the tool name only and doesn't run
VAK's argument-reading guards, so a hook built on it today would do no more
than an agent's own permission allowlist. It will ship once VAK can run its
guards on a call without executing it.

## Skills

| Skill | What it does |
|---|---|
| [`policy-authoring`](skills/policy-authoring/SKILL.md) | Write default-deny agent policies in YAML ABAC or Cedar, with worked examples |
| [`policy-review`](skills/policy-review/SKILL.md) | Checklist audit of an existing policy set for over-permissive or shadowed rules |
| [`agent-threat-model`](skills/agent-threat-model/SKILL.md) | Map an agent's tools, data flows and trust boundaries into a threat model and policy outline |
| [`audit-log-reading`](skills/audit-log-reading/SKILL.md) | Read and verify a hash-chained or Merkle-tree audit log, including VAK's logs and receipts |
| [`agent-hook-hardening`](skills/agent-hook-hardening/SKILL.md) | Review or write fail-closed hook configs for Claude Code, Cursor, Codex, Gemini, Copilot |

## Install

Each skill is a self-contained folder under `skills/<name>/` with a
`SKILL.md`. Copy the folder(s) you want into your agent's skills directory
(e.g. `.claude/skills/`, `.agents/skills/`), or point an installer
(`npx skills add`, `gh skill install`) at this repo.

## Scope and honesty

- No network calls and no install steps. The optional Python check in
  `audit-log-reading` uses the `cryptography` package.
- No claim here says a skill "prevents" or "secures" anything by itself —
  see each `SKILL.md`'s own caveats.
- Claims about VAK are ones tested against its code, never marketing
  language.

## License

MIT — see [LICENSE](LICENSE).
