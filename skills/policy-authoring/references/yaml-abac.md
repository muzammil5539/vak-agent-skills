# YAML ABAC rule fields

A rule-based ABAC policy entry typically carries these fields:

- `id` — unique string, stable across edits (used in audit logs and in
  `policy-review` to spot duplicates/shadowing).
- `effect` — `permit` or `deny`. Default behavior for anything unmatched
  must be `deny`.
- `action` — a glob or exact action name (`read`, `write`, `exec:*`,
  `network:connect`). Prefer exact names; use globs only for a genuinely
  open-ended family of sub-actions you've enumerated the risk of.
- `resource` — a glob or exact resource identifier (file path prefix, URL
  pattern, table name). Same preference for exact over glob.
- `conditions` — attribute comparisons, e.g. `{ field: "size_bytes", op:
  "lt", value: 10485760 }`, `{ field: "env", op: "eq", value: "staging" }`.
  Operators are typically `eq`, `ne`, `lt`, `lte`, `gt`, `gte`, `in`,
  `matches` (regex/glob). Keep conditions few and legible — a rule with 6
  ANDed conditions is a rule nobody will re-derive the intent of later.
- `priority` — integer; higher priority evaluated first. Used to let a
  narrow deny pre-empt a broader permit without reordering the file. Don't
  rely on file order alone if the engine supports `priority` — make the
  precedence explicit.

## Minimal shape

```yaml
rules:
  - id: deny-prod-delete
    effect: deny
    action: "delete"
    resource: "prod:*"
    priority: 100

  - id: permit-read-repo
    effect: permit
    action: "read"
    resource: "repo:./**"
    conditions:
      - field: "size_bytes"
        op: "lt"
        value: 10485760
    priority: 10
```

Anything not matched by a `permit` rule is denied — don't write a trailing
`deny: *` rule unless the engine requires an explicit default; check its
docs, since some engines default-permit instead and that single setting
is the most important thing to get right.
