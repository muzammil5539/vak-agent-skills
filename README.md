# vak-agent-skills

Instruction-only agent skills for writing default-deny agent policies,
reviewing them, threat-modelling an agent's tool access, reading a
hash-chained audit log, and fail-closed hardening of hook configs across
Claude Code, Cursor, Codex, Gemini and Copilot.

These skills are independent of, but informed by, [VAK (Verifiable Agent
Kernel)](https://github.com/muzammil5539/Verifiable-Agent-Kernel-VAK-), which
is **alpha software**: no CLI, no tagged release yet. No skill here shells
out to a `vak` binary or depends on unreleased VAK code — they teach the
concepts and file formats so they're useful with or without VAK installed.

A sixth piece, a `vak-guard` plugin that wires these checks into
PreToolUse/PostToolUse hooks and calls a real `vak` CLI, is intentionally
**not included yet** — it depends on a CLI that doesn't exist in VAK today.
It will ship once that CLI lands.

## Skills

| Skill | What it does |
|---|---|
| [`policy-authoring`](skills/policy-authoring/SKILL.md) | Write default-deny agent policies in YAML ABAC or Cedar, with worked examples |
| [`policy-review`](skills/policy-review/SKILL.md) | Checklist audit of an existing policy set for over-permissive or shadowed rules |
| [`agent-threat-model`](skills/agent-threat-model/SKILL.md) | Map an agent's tools, data flows and trust boundaries into a threat model and policy outline |
| [`audit-log-reading`](skills/audit-log-reading/SKILL.md) | Read a hash-chained JSONL audit log and manually verify the chain |
| [`agent-hook-hardening`](skills/agent-hook-hardening/SKILL.md) | Review or write fail-closed hook configs for Claude Code, Cursor, Codex, Gemini, Copilot |

## Install

Each skill is a self-contained folder under `skills/<name>/` with a
`SKILL.md`. Copy the folder(s) you want into your agent's skills directory
(e.g. `.claude/skills/`, `.agents/skills/`), or point an installer
(`npx skills add`, `gh skill install`) at this repo.

## Scope and honesty

- No network calls, no third-party dependencies, no install steps.
- No claim here says a skill "prevents" or "secures" anything by itself —
  see each `SKILL.md`'s own caveats.
- Claims about VAK are limited to what's verified in its own `TODO.md`,
  never the README's "production-ready" language.

## License

MIT — see [LICENSE](LICENSE).
