---
name: policy-authoring
description: Write default-deny agent/tool-call policies in YAML ABAC or Cedar syntax, with worked examples and a self-review pass. Use when asked to write, draft, or scaffold an access-control policy for an AI agent's tool calls, write a Cedar policy, write default-deny rules, or restrict what tools/actions an agent may use.
license: MIT
---

# Policy Authoring

Write a policy that is **default-deny**: nothing is permitted unless an
explicit rule permits it, and any explicit deny wins over any permit
("forbid overrides permit"). This is the one property worth checking before
anything else — most insecure agent policies are insecure because they
default-allow and bolt denies on top.

## Process

1. **List the tools/actions the agent actually needs**, not the tools it
   could conceivably use. Every tool not listed is denied by default — that
   is the point.
2. **Pick a representation** (see `references/yaml-abac.md` or
   `references/cedar.md`) based on what the host consumes. For VAK, use
   `references/vak.md`: it has the exact rule format VAK loads and the guard
   settings that sit next to it. If the host has
   no opinion, prefer Cedar for anything with more than ~10 rules — it has
   schema validation and the forbid/permit interaction is explicit rather
   than relying on rule ordering.
3. **Write explicit denies first** for anything destructive or irreversible
   (deleting data, sending money, pushing to production, modifying
   security config), even if no permit rule would currently match it. A
   future broad permit rule should not silently re-enable it.
4. **Write narrow permits**: scope `resource` and `action` as tightly as
   the task allows. A glob like `files:*` defeats the purpose of ABAC —
   scope to a path prefix or a named resource set instead.
5. **Self-review** with the checklist in the `policy-review` skill
   (`references/checklist.md` there) before handing the policy back.
6. **Test it** where the engine lets you. With VAK, `vak check` tests the
   rules without running the tool; write one allowed and one refused call
   per rule (`references/vak.md` shows how to test the guards too).

## Worked examples

See `assets/examples/` for a minimal default-deny YAML policy and a Cedar
equivalent, both annotated. Start from the closer one and narrow it — don't
write from scratch.

## What this skill does not do

It does not enforce the policy at runtime, and it does not prove
properties of the policy with a solver. Some engines, VAK's Cedar mode
among them, run property checks separately; this skill only teaches you to
write the policy well by hand and test it.
