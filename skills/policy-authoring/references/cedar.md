# Cedar policy basics for agent tool-call authorization

Cedar policies are `permit`/`forbid` statements evaluated against a
principal (the agent/identity), action, resource and context. The
authorization model: collect all matching policies; if any `forbid`
matches, the request is denied regardless of any `permit` — **forbid
overrides permit**, unconditionally. There is no default-permit mode in
Cedar; an unmatched request is denied by construction, which is why it's a
good fit for default-deny agent policies.

## Minimal schema shape

A schema (`*.cedarschema`) declares entity types and the actions valid
between them, e.g. an `Agent` principal, `Tool` resource, and actions like
`Invoke`. Validate every policy against the schema before shipping — a
typo in an attribute name fails silently as "never matches" rather than as
a parse error in some tooling, which is worse than a crash.

## Example: default deny with narrow permit and a hard forbid

```cedar
// default.cedar — base policy set

forbid (
    principal,
    action == Action::"delete",
    resource
) when {
    resource.tags.contains("production")
};

permit (
    principal == Agent::"code-assistant",
    action == Action::"read",
    resource
) when {
    resource.path like "repo/*"
};
```

The `forbid` has no `principal` or `resource` restriction and fires on
`action == delete` against anything tagged `production` — this stays true
even if a later `permit` is added for a different principal and happens to
also match delete-on-production. That's the property worth testing: write
the destructive-action forbids first, broad, and keep them that way as the
rest of the policy grows.

## Property checking (if your engine supports it)

Some Cedar-based systems add an SMT/solver pass that checks properties like
"no permit without the required attribute present" or "forbid still wins
in all reachable states" ahead of time, rather than only at request time.
If the host you're deploying to has this (check its docs — don't assume),
run it before shipping; it catches logic errors instructions-review alone
misses, such as a `permit` whose `when` condition is accidentally always
true.

## Worked file

See `../assets/examples/policy.cedar` for a fuller annotated example.
