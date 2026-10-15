---
name: agent-hook-hardening
description: Review or write fail-closed hook configurations for Claude Code, Cursor, Codex, Gemini, and Copilot so a hook's failure, timeout, or malformed output blocks the tool call instead of silently allowing it. Use when asked to harden hooks, review a PreToolUse/PostToolUse hook config, make a hook fail closed, or audit whether an agent's hook setup actually blocks on error.
license: MIT
---

# Agent Hook Hardening

The near-universal trap: hook frameworks default to **fail-open**. If the
hook command errors, times out, or returns output the host can't parse,
the tool call proceeds anyway unless you explicitly configured otherwise.
A hook that "looks like" enforcement but fails open is worse than no hook,
because it reads as covering a risk it doesn't cover.

## Per-host defaults (verify against current docs before relying on this —
hook schemas change)

- **Claude Code**: a hook command exiting non-zero or timing out is
  treated as non-blocking *unless* the hook config sets
  `"onFailure": "block"` explicitly. Check every `PreToolUse`/`PostToolUse`
  entry for this field — its absence means fail-open.
- **Cursor**: hooks default open; set `"failClosed": true` explicitly in
  the hook config to block on hook error.
- **Gemini**: malformed hook output defaults to allow — a hook that
  crashes before producing valid output doesn't block anything by default.
- **Codex**: if the hook's output doesn't match the expected schema, the
  tool call runs anyway rather than being blocked.

Across all of these, the fix is the same shape: find the fail-mode setting
and set it to block, then test it by making the hook exit non-zero (or
output garbage) and confirming the tool call is actually refused — don't
just confirm the config key is present, confirm the behavior.

## Known bypass to check for

A `PreToolUse` hook scoped only to an `Edit`-type tool can be defeated by
an agent writing the same file through a `Bash`/shell tool instead — the
hook never fires because it's watching the wrong tool name, not because it
failed. When reviewing a hook config: check whether *every* tool capable
of the same effect (file write, network call, process exec) is covered,
not just the one named tool. If the host supports matching `"*"` for the
tool matcher, prefer that for anything security-relevant, and treat a
narrow matcher as a known gap unless you've confirmed no other tool
reaches the same effect.

## Review checklist

- [ ] Every `PreToolUse`/`PostToolUse` hook that matters for security sets
  the host's explicit fail-closed option (see table above) — don't assume
  the default.
- [ ] The hook's own internal error paths exit with the "block" exit code
  (commonly `2` for Claude Code), not `0` or an uncaught-exception exit
  code the host might treat as non-blocking.
- [ ] The tool matcher covers every tool that can produce the same effect,
  not just the most obvious one (see bypass above).
- [ ] The hook is deployed somewhere the agent/user can't simply delete or
  edit it to disable it (e.g. managed/org-level settings), if that threat
  is in scope — otherwise document that a local user can turn it off.
- [ ] Test the fail path, not just the happy path: make the hook crash or
  time out and confirm the tool call is actually blocked.

## What this skill does not do

It does not prevent an agent from disabling or editing the hook config
itself if it has filesystem/settings access — only a host's managed/
org-enforced settings can do that, and whether a given host supports it
should be checked per-host, not assumed. It does not cover hosts not
listed above.
