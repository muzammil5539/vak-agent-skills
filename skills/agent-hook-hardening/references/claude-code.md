# Claude Code hooks: fail-closed checklist

- Hook events relevant to enforcement: `PreToolUse` (before a tool runs,
  can block it) and `PostToolUse` (after — can't undo the call, useful for
  logging/alerting).
- A `PreToolUse` hook that exits non-zero is **not blocking by default** —
  set `"onFailure": "block"` in the hook's config entry explicitly.
- Matcher: match `"*"` for tool name if the hook is meant to be a backstop
  across all tools, since `if`/matcher filters are best-effort and a
  narrowly-matched hook leaves every other tool uncovered.
- A sandboxed tool call does not necessarily mean every tool is covered —
  confirm which tools the host's sandbox applies to; non-Bash tools may
  not be covered the same way.
- Known bypass: a `PreToolUse` hook scoped to `Edit` was defeated by an
  agent writing the target file via `Bash` instead (tracked in Claude
  Code's issue tracker as a reported bypass) — match `"*"` or explicitly
  include every write-capable tool.
- For org-enforced hooks that a user/agent can't disable locally, use
  managed settings (`allowManagedHooksOnly` plus force-enabled plugins) —
  without this, a local user can edit or remove the hook.
