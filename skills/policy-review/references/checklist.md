# Policy review checklist

- [ ] **Default is deny.** Confirm the engine actually default-denies
  unmatched requests (don't assume — check the engine's docs). If it
  default-permits, the whole file needs a trailing explicit deny-all at
  lowest priority, and that must be verified, not assumed present.
- [ ] **Destructive actions have an explicit, broad forbid/deny** (delete,
  force-push, send-money, drop-table, modify-security-config), independent
  of whatever permits currently exist, so a future broad permit can't
  silently re-enable them.
- [ ] **No permit rule uses an unscoped glob** (`*`, `**`, `resource: "*"`)
  on action/resource without a condition narrowing it (path prefix, size
  limit, environment tag). Flag every bare `*`.
- [ ] **No shadowed rules.** A narrower deny placed *after* (lower
  priority than) a broader permit that already matches the same
  action+resource is dead — the broader rule wins first. Check priority
  order, not file order, if the engine uses priority.
- [ ] **No duplicate/conflicting `id`s** — some engines silently take the
  last one, which is a likely source of "I thought I denied that."
  Also an unexpected default-permit (see above).
- [ ] **Broad permit + narrower deny inherits risk for future resources.**
  See the payments-example in `SKILL.md` — ask "what happens when a new
  resource/action appears under this permit's glob?" for every broad
  permit.
- [ ] **Conditions are legible.** A rule with many ANDed conditions is a
  rule whose intent nobody will reconstruct in six months — flag it for
  simplification even if it's not currently wrong.
- [ ] **Secrets/credentials paths are explicitly denied for read**, not
  just excluded from a permit's glob (an exclusion is easy to regress; an
  explicit deny survives edits to the permit).
- [ ] **Every rule that exists is still reachable.** A rule that can never
  match (typo'd attribute name, impossible condition) is worse than
  useless — it reads as covering a risk it doesn't cover.
